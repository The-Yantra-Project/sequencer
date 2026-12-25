import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequencer/src/app.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer/src/secrets.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'fakes.dart';
import 'sqlite_setup.dart';

class FakeMap implements MapService {
  final Map<String, GeoPoint> known = {
    '1 Home St': const GeoPoint(53.8, -1.55),
    '2 Work Rd': const GeoPoint(53.79, -1.54),
  };
  final List<int> matrices = [];
  TravelProviderException? fail;

  @override
  String get name => 'fake';

  @override
  bool supports(int mode) => mode != 1;

  @override
  Future<GeoPoint?> geocode(String address) async {
    if (fail != null) throw fail!;
    return known[address];
  }

  @override
  Future<List<List<TravelEstimate?>>> matrix(
    List<GeoPoint> points,
    int mode,
  ) async {
    if (fail != null) throw fail!;
    matrices.add(mode);
    return [
      for (var i = 0; i < points.length; i++)
        [
          for (var j = 0; j < points.length; j++)
            TravelEstimate(seconds: i == j ? 0 : 1500, meters: 5000),
        ],
    ];
  }
}

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final clock = DateTime.utc(2026, 12, 21, 6);
  late AppEnvironment env;
  late AppController controller;
  late FakeMap map;
  late MemorySecretStore secrets;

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

  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await t.pump(const Duration(milliseconds: 50));
    }
    await t.pump(const Duration(seconds: 1));
  }

  Future<void> start(
    WidgetTester t, {
    TravelProvider provider = TravelProvider.osm,
    List<PlaceSetting> places = const [home, office],
    int mode = 0,
    bool realMapService = false,
  }) async {
    t.view.physicalSize = const Size(800, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    map = FakeMap();
    secrets = MemorySecretStore();
    await t.runAsync(() async {
      env = AppEnvironment(
        db: SequencerDatabase(
          NativeDatabase.memory(setup: SequencerDatabase.configure),
        ),
        zone: const FixedOffsetZone(Duration.zero),
        clock: () => clock,
        connection: FakeConnection(),
        secrets: secrets,
        mapFor: realMapService
            ? null
            : (s) => s.travelProvider == TravelProvider.osm ? map : null,
      );
      controller = AppController(env);
      await env.settings.save(
        Settings.defaults().copyWith(
          places: places,
          travelProvider: provider,
          defaultTravelMode: mode,
        ),
        now: clock,
      );
      await controller.load();
    });
    await t.pumpWidget(SequencerApp(controller: controller));
    await settle(t);
  }

  Future<void> openPlaces(WidgetTester t) async {
    await t.tap(find.text('Settings').last);
    await settle(t);
    await t.dragUntilVisible(
      find.text('Places and travel'),
      find.byType(ListView).first,
      const Offset(0, -150),
    );
    await t.tap(find.text('Places and travel'));
    await settle(t);
  }

  Future<void> update(WidgetTester t) async {
    await t.dragUntilVisible(
      find.text('Update travel times now'),
      find.byType(ListView).first,
      const Offset(0, -100),
    );
    await t.tap(find.text('Update travel times now'));
    await settle(t);
  }

  tearDown(() async => env.db.close());

  testWidgets(
    'places start unlocated, and updating finds them and the trips between them',
    (t) async {
      await start(t);
      await openPlaces(t);
      expect(find.textContaining('not found on the map yet'), findsNWidgets(2));
      await update(t);
      expect(find.textContaining('Updated 2 trips.'), findsOneWidget);
      expect(find.textContaining('cannot plan'), findsNothing);
      await t.dragUntilVisible(
        find.text('Home · default'),
        find.byType(ListView).first,
        const Offset(0, 200),
      );
      expect(find.textContaining('not found on the map yet'), findsNothing);
      expect(find.textContaining('found on the map'), findsNWidgets(2));
      expect(map.matrices, [
        0,
      ], reason: 'driving is asked for once, public transport never');
      expect(
        (await t.runAsync(() => env.places.byName('Office')))!.row.lat,
        53.79,
      );
    },
  );

  testWidgets(
    'when public transport is the usual way, the page says those trips stay estimates',
    (t) async {
      await start(t, mode: 1);
      await openPlaces(t);
      await update(t);
      expect(
        find.textContaining(
          'OpenStreetMap cannot plan transit trips, so those stay estimates.',
        ),
        findsOneWidget,
      );
      expect(map.matrices, isEmpty);
    },
  );

  testWidgets(
    'a place with no address, and an address the map does not know, are named',
    (t) async {
      await start(
        t,
        places: const [
          home,
          PlaceSetting(name: 'Cabin'),
          PlaceSetting(name: 'Mystery', address: 'Nowhere 1'),
        ],
      );
      await openPlaces(t);
      await update(t);
      expect(
        find.textContaining('The map does not know the address of Mystery.'),
        findsOneWidget,
      );
      expect(find.textContaining('Cabin has no address yet.'), findsOneWidget);
    },
  );

  testWidgets(
    'when the map cannot be reached the reason is shown and estimates are kept',
    (t) async {
      await start(t);
      map.fail = const TravelProviderException(
        'Could not reach the address search server.',
      );
      await openPlaces(t);
      await update(t);
      expect(
        find.textContaining('Could not reach the address search server.'),
        findsOneWidget,
      );
      expect(
        find.textContaining('Trips use estimates until it works.'),
        findsOneWidget,
      );
      expect(
        find.text('Update travel times now'),
        findsOneWidget,
        reason: 'it can be tried again',
      );
    },
  );

  testWidgets('Off says that estimates are used, and offers no update button', (
    t,
  ) async {
    await start(t);
    await openPlaces(t);
    await t.tap(find.text('Off'));
    await settle(t);
    expect(
      find.textContaining(
        'With travel times off, trips between places use rough estimates.',
      ),
      findsOneWidget,
    );
    expect(find.text('Update travel times now'), findsNothing);
  });

  group('Google Maps', () {
    testWidgets(
      'with no key the page asks for one, and updating says that estimates are used',
      (t) async {
        await start(t, provider: TravelProvider.google, realMapService: true);
        await openPlaces(t);
        expect(
          find.textContaining(
            'trips timed with Google Maps, including public transport',
          ),
          findsOneWidget,
        );
        expect(find.text('Google Maps key'), findsOneWidget);
        expect(
          find.text('No key yet, so trips use estimates.'),
          findsOneWidget,
        );
        expect(find.text('Remove key'), findsNothing);
        await update(t);
        expect(
          find.textContaining('Add your Google Maps key on the Places page'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'a key is kept in the secret store, never shown again, and can be removed',
      (t) async {
        await start(t, provider: TravelProvider.google, realMapService: true);
        await openPlaces(t);
        await t.enterText(
          find.widgetWithText(TextField, 'Google Maps key'),
          '  AIzaSECRET  ',
        );
        await t.tap(find.text('Save key'));
        await settle(t);
        expect(secrets.values[AppEnvironment.googleKeyName], 'AIzaSECRET');
        expect(find.textContaining('AIzaSECRET'), findsNothing);
        expect(find.text('Remove key'), findsOneWidget);
        expect(find.textContaining('a key is saved'), findsOneWidget);
        final stored = await t.runAsync(() => env.settings.load());
        expect(
          settingsToToml(stored!.settings),
          isNot(contains('AIza')),
          reason: 'the key is not part of the settings document',
        );
        await t.tap(find.text('Remove key'));
        await settle(t);
        expect(secrets.values, isEmpty);
        expect(
          find.text('No key yet, so trips use estimates.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('a keyring that cannot be written is explained, not a crash', (
      t,
    ) async {
      await start(t, provider: TravelProvider.google, realMapService: true);
      await t.runAsync(() async {
        env = AppEnvironment(
          db: env.db,
          zone: const FixedOffsetZone(Duration.zero),
          clock: () => clock,
          connection: FakeConnection(),
          secrets: _LockedKeyring(),
        );
        controller = AppController(env);
        await controller.load();
      });
      await t.pumpWidget(SequencerApp(controller: controller));
      await settle(t);
      await openPlaces(t);
      await t.enterText(
        find.widgetWithText(TextField, 'Google Maps key'),
        'AIzaX',
      );
      await t.tap(find.text('Save key'));
      await settle(t);
      expect(find.textContaining('could not be saved'), findsOneWidget);
      expect(find.text('Remove key'), findsNothing);
    });

    testWidgets('a blank key is ignored', (t) async {
      await start(t, provider: TravelProvider.google, realMapService: true);
      await openPlaces(t);
      await t.tap(find.text('Save key'));
      await settle(t);
      expect(secrets.values, isEmpty);
    });

    testWidgets('the service follows the provider and the key', (t) async {
      await start(t, provider: TravelProvider.google, realMapService: true);
      final real = env;
      Future<MapService?> pick(TravelProvider p) async {
        MapService? found;
        await t.runAsync(
          () async => found = await real.mapService(
            Settings.defaults().copyWith(travelProvider: p),
          ),
        );
        return found;
      }

      expect(await pick(TravelProvider.google), isNull, reason: 'no key yet');
      secrets.values[AppEnvironment.googleKeyName] = 'k';
      expect((await pick(TravelProvider.google))!.name, 'google');
      expect((await pick(TravelProvider.osm))!.name, 'osm');
      expect(await pick(TravelProvider.off), isNull);
    });
  });

  testWidgets(
    'scheduling brings travel times up to date first, and the review says where each came from',
    (t) async {
      await start(t);
      await t.runAsync(() async {
        await env.tasks.add(
          '(A) Report @work by:drive dur:1h due:2026-12-21 id:rep',
          now: clock,
        );
        await env.tasks.add(
          '(B) Cook @home by:drive dur:1h due:2026-12-21 id:cook',
          now: clock,
        );
        await controller.load();
      });
      await t.pump();
      await settle(t);
      await t.tap(find.text('Schedule 2 tasks'));
      await settle(t);
      expect(map.matrices, [0], reason: 'asked for before planning');
      expect(
        find.text('Travel: 2 added, 0 removed.'),
        findsOneWidget,
        reason: 'from home to the first item, and between the two',
      );
      expect(
        find.textContaining('25 min by drive, from the map'),
        findsNWidgets(2),
      );
      await t.tap(find.text('Not now'));
      await settle(t);

      await t.tap(find.text('Schedule 2 tasks'));
      await settle(t);
      expect(map.matrices, [
        0,
      ], reason: 'the times are still fresh, so the map is not asked again');
    },
  );

  testWidgets('without a map service the same trip is shown as estimated', (
    t,
  ) async {
    await start(t, provider: TravelProvider.off);
    await t.runAsync(() async {
      await env.tasks.add(
        '(A) Report @work by:drive dur:1h due:2026-12-21 id:rep',
        now: clock,
      );
      await env.tasks.add(
        '(B) Cook @home by:drive dur:1h due:2026-12-21 id:cook',
        now: clock,
      );
      await controller.load();
    });
    await t.pump();
    await settle(t);
    await t.tap(find.text('Schedule 2 tasks'));
    await settle(t);
    expect(find.textContaining('min by drive, estimated'), findsNWidgets(2));
  });

  testWidgets('a map service that fails does not stop scheduling', (t) async {
    await start(t);
    map.fail = const TravelProviderException(
      'The routing server asked us to slow down.',
    );
    await t.runAsync(() async {
      await env.tasks.add('Report @work by:drive dur:1h id:rep', now: clock);
      await controller.load();
    });
    await t.pump();
    await settle(t);
    await t.tap(find.text('Schedule 1 task'));
    await settle(t);
    expect(find.text('Review the plan'), findsOneWidget);
    expect(controller.travelMessage, contains('slow down'));
  });
}

class _LockedKeyring implements SecretStore {
  @override
  Future<String?> read(String key) async => throw StateError('locked');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('locked');

  @override
  Future<void> delete(String key) async => throw StateError('locked');
}
