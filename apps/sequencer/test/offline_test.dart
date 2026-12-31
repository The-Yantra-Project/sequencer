// Runs the app's real network code with the network cut off. It is skipped
// unless OFFLINE_TEST=1, and it refuses to run if the network is reachable,
// so it can never call a real service. Run it with:
//   OFFLINE_TEST=1 unshare -rn flutter test test/offline_test.dart
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer/src/calendar_connection.dart';
import 'package:sequencer/src/secrets.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'sqlite_setup.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final on = Platform.environment['OFFLINE_TEST'] == '1';
  final skip = on
      ? null
      : 'run with OFFLINE_TEST=1 inside a network namespace (unshare -rn)';

  final clock = DateTime.utc(2026, 12, 23, 6);
  const home = PlaceSetting(
    name: 'Home',
    address: '1 Home St',
    contexts: ['home'],
  );
  const office = PlaceSetting(
    name: 'Office',
    address: '2 Work Rd',
    contexts: ['work'],
  );
  late AppEnvironment env;
  var opened = false;
  late AppController c;
  late MemorySecretStore secrets;

  setUpAll(() async {
    if (!on) return;
    HttpOverrides.global = null;
    try {
      final s = await Socket.connect(
        '1.1.1.1',
        443,
        timeout: const Duration(seconds: 3),
      );
      s.destroy();
      fail(
        'The network is reachable. Refusing to run, so no real service is called.',
      );
    } on SocketException {
      // Cut off, as intended.
    }
  });

  Future<void> start({
    TravelProvider provider = TravelProvider.osm,
    CalendarConnection? connection,
    int mode = 0,
    bool keepSecrets = false,
  }) async {
    if (!keepSecrets) secrets = MemorySecretStore();
    opened = true;
    env = AppEnvironment(
      db: SequencerDatabase(
        NativeDatabase.memory(setup: SequencerDatabase.configure),
      ),
      zone: const FixedOffsetZone(Duration.zero),
      clock: () => clock,
      secrets: secrets,
      connection: connection,
    );
    c = AppController(env);
    await env.settings.save(
      Settings.defaults().copyWith(
        places: const [home, office],
        travelProvider: provider,
        defaultTravelMode: mode,
      ),
      now: clock,
    );
    await c.load();
  }

  Future<List<PlacementRow>> allPlacements() => env.placements.between(
    DateTime.utc(2026, 1, 1),
    DateTime.utc(2028, 1, 1),
  );

  tearDown(() async {
    if (opened) await env.db.close();
    opened = false;
  });

  Future<GoogleConnection> signedInConnection({bool expired = false}) async {
    final store = MemorySecretStore();
    secrets = store;
    await store.write('google_client_id', 'cid.apps.googleusercontent.com');
    await SecretTokenStore(store).write(
      TokenSet(
        accessToken: 'AT-SECRET',
        refreshToken: 'RT-SECRET',
        // The real clock decides expiry inside the token code, so use real time.
        expiresAt: DateTime.now().toUtc().add(
          expired ? const Duration(hours: -2) : const Duration(hours: 1),
        ),
        email: 'me@example.com',
      ),
    );
    return GoogleConnection(store);
  }

  test('the test really is offline', () async {
    await expectLater(
      Socket.connect('1.1.1.1', 443, timeout: const Duration(seconds: 3)),
      throwsA(isA<SocketException>()),
    );
  }, skip: skip);

  group('tasks, settings and planning need no network', () {
    test('adding, listing, completing and deleting tasks', () async {
      await start(provider: TravelProvider.off);
      final a = await c.addTask('(A) Report @work dur:2h');
      await c.addTask('Gym loc:home dur:1h');
      expect(c.queue.length, 2);
      await c.completeTask(a.id);
      expect(c.queue.length, 1);
      await c.deleteTask((await env.tasks.open()).single.id);
      expect(c.queue, isEmpty);
    }, skip: skip);

    test('settings can be saved and imported', () async {
      await start(provider: TravelProvider.off);
      final r = await c.importToml(
        settingsToToml(
          Settings.defaults().copyWith(
            places: const [home, office],
            bufferMin: 10,
          ),
        ),
      );
      expect(r.warnings, isEmpty);
      await c.saveSettings(c.settings.copyWith(mode: SchedulerMode.algorithm));
      expect(c.settings.mode, SchedulerMode.algorithm);
    }, skip: skip);

    test(
      'travel off: a preview is made, applied, and the plan is stored',
      () async {
        await start(provider: TravelProvider.off);
        await c.addTask('(A) Report @work dur:2h');
        await c.addTask('Gym loc:home dur:1h');
        final s = await c.startPreview();
        expect(s.changes, isNotEmpty);
        await s.apply();
        await c.load();
        expect(await allPlacements(), isNotEmpty);
        expect(c.queue, isEmpty);
      },
      skip: skip,
    );
  });

  group('travel times without the network', () {
    for (final provider in [TravelProvider.osm, TravelProvider.google]) {
      test(
        '${provider.name}: the failure is explained, scheduling goes on with estimates, and the plan can be applied',
        () async {
          await start(provider: provider);
          if (provider == TravelProvider.google) {
            await c.saveGoogleKey('AIzaSECRETKEY');
          }
          await c.addTask('(A) Report @work dur:2h');
          await c.addTask('Gym loc:home dur:1h');
          final started = DateTime.now();
          final s = await c.startPreview();
          final took = DateTime.now().difference(started);
          expect(
            c.travelMessage,
            allOf(contains('Could not'), contains('estimates')),
          );
          expect(c.travelMessage, isNot(contains('AIzaSECRETKEY')));
          expect(
            took,
            lessThan(const Duration(seconds: 20)),
            reason: 'it must not hang',
          );
          expect(s.changes, isNotEmpty);
          await s.apply();
          expect(await allPlacements(), isNotEmpty);
          // ignore: avoid_print
          print(
            '${provider.name}: ${c.travelMessage}  (${took.inMilliseconds} ms)',
          );
        },
        skip: skip,
      );
    }

    test(
      'fresh times fetched earlier are used offline, with no error',
      () async {
        await start();
        final places = PlacesRepository(env.db);
        final h = (await places.byName('Home'))!.id,
            o = (await places.byName('Office'))!.id;
        await places.setCoordinates('Home', 51.5, -0.12);
        await places.setCoordinates('Office', 51.6, -0.13);
        final recent = clock.subtract(const Duration(days: 2));
        for (final p in [(h, o), (o, h)]) {
          await env.travel.putCache(
            TravelRepository.cacheKey(p.$1, p.$2, 0, TravelRepository.bucket),
            'osm',
            47,
            now: recent,
          );
        }
        await c.addTask('(A) Report @work dur:2h');
        await c.addTask('Gym loc:home dur:1h');
        await c.startPreview();
        expect(
          c.travelMessage,
          anyOf(isNull, contains('up to date')),
          reason: c.travelMessage,
        );
      },
      skip: skip,
    );

    test('times older than a week are asked for again, and offline that is reported, not hidden', () async {
      await start();
      final places = PlacesRepository(env.db);
      final h = (await places.byName('Home'))!.id,
          o = (await places.byName('Office'))!.id;
      await places.setCoordinates('Home', 51.5, -0.12);
      await places.setCoordinates('Office', 51.6, -0.13);
      final old = clock.subtract(const Duration(days: 20));
      for (final p in [(h, o), (o, h)]) {
        await env.travel.putCache(
          TravelRepository.cacheKey(p.$1, p.$2, 0, TravelRepository.bucket),
          'osm',
          47,
          now: old,
        );
      }
      await c.addTask('(A) Report @work dur:2h');
      await c.addTask('Gym loc:home dur:1h');
      final s = await c.startPreview();
      expect(c.travelMessage, contains('Could not'));
      expect(s.changes, isNotEmpty);
    }, skip: skip);
  });

  group('Google Calendar without the network', () {
    test('a sync fails with a plain message, keeps the sign-in, and loses no local data', () async {
      final conn = await signedInConnection();
      await start(
        provider: TravelProvider.off,
        connection: conn,
        keepSecrets: true,
      );
      await c.addTask('(A) Report @work dur:2h');
      final s = await c.startPreview();
      await s.apply();
      final placed = (await allPlacements()).length;
      expect(placed, greaterThan(0));

      await c.syncNow();
      expect(
        c.syncError,
        allOf(contains('Could not reach Google'), isNot(contains('SECRET'))),
      );
      expect(c.syncing, isFalse);
      expect(
        c.connection.signedIn,
        isTrue,
        reason: 'a network failure is not a sign-out',
      );
      expect((await allPlacements()).length, placed);
      expect(await SecretTokenStore(secrets).read(), isNotNull);
    }, skip: skip);

    test('an expired token cannot be refreshed offline, and the sign-in is kept for later', () async {
      final conn = await signedInConnection(expired: true);
      await start(
        provider: TravelProvider.off,
        connection: conn,
        keepSecrets: true,
      );
      await c.syncNow();
      expect(c.syncError, contains('Could not reach Google'));
      final t = await SecretTokenStore(secrets).read();
      expect(
        t,
        isNotNull,
        reason: 'the refresh token must survive a failed refresh',
      );
      expect(t!.refreshToken, 'RT-SECRET');
    }, skip: skip);

    test(
      'signing in offline reports it and leaves nothing half done',
      () async {
        final store = MemorySecretStore();
        secrets = store;
        final conn = GoogleConnection(
          store,
          signInRunner: (tokens, {cancel}) => tokens.exchange(
            code: 'code',
            verifier: 'v',
            redirectUri: 'http://127.0.0.1:1/',
          ),
        );
        await start(
          provider: TravelProvider.off,
          connection: conn,
          keepSecrets: true,
        );
        await c.saveClient('cid.apps.googleusercontent.com', 'secret');
        await c.signIn();
        expect(c.syncError, contains('Could not reach Google'));
        expect(c.signingIn, isFalse);
        expect(c.connection.signedIn, isFalse);
        expect(await SecretTokenStore(store).read(), isNull);
      },
      skip: skip,
    );

    test('signing out offline works and forgets the sign-in here', () async {
      final conn = await signedInConnection();
      await start(
        provider: TravelProvider.off,
        connection: conn,
        keepSecrets: true,
      );
      await c.signOut();
      expect(c.connection.signedIn, isFalse);
      expect(await SecretTokenStore(secrets).read(), isNull);
    }, skip: skip);

    test('the calendar list fails with a plain message', () async {
      final conn = await signedInConnection();
      await start(
        provider: TravelProvider.off,
        connection: conn,
        keepSecrets: true,
      );
      await c.loadCalendars();
      expect(c.syncError, contains('Could not reach Google'));
    }, skip: skip);
  });
}
