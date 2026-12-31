import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:sequencer/src/app.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';

import 'fakes.dart';
import 'sqlite_setup.dart';

DateTime at(int day, int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, day, hour, minute);

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  var clock = at(21, 6);
  final n = featureNames.length;
  final weights = LinearScorer(
    weights: List.filled(n, 0.0),
    mean: List.filled(n, 0.0),
    std: List.filled(n, 1.0),
  ).toJson();

  late AppEnvironment env;
  late AppController controller;
  late FakeConnection connection;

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
    bool signedIn = false,
    bool hasClient = true,
    void Function(FakeConnection)? prepare,
  }) async {
    t.view.physicalSize = const Size(800, 1000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    connection = FakeConnection(signedIn: signedIn, hasClient: hasClient);
    prepare?.call(connection);
    await t.runAsync(() async {
      env = AppEnvironment(
        db: SequencerDatabase(
          NativeDatabase.memory(setup: SequencerDatabase.configure),
        ),
        zone: const FixedOffsetZone(Duration.zero),
        shippedWeights: weights,
        clock: () => clock,
        connection: connection,
      );
      controller = AppController(env);
      await env.settings.save(
        Settings.defaults().copyWith(
          places: const [
            PlaceSetting(
              name: 'Home',
              address: '1 Home St',
              contexts: ['home'],
            ),
          ],
        ),
        now: clock,
      );
      await controller.load();
      if (controller.connection.signedIn) await controller.syncNow();
    });
    await t.pumpWidget(SequencerApp(controller: controller));
    await settle(t);
  }

  // Signing in through the screen starts the sync timer in the test's fake
  // clock, so a test that does it turns the timer off before it ends.
  Future<void> stopSyncTimer(WidgetTester t) async {
    unawaited(
      controller.saveSettings(controller.settings.copyWith(syncIntervalMin: 0)),
    );
    await settle(t);
  }

  Future<void> openSettings(WidgetTester t) async {
    await t.tap(find.text('Settings').last);
    await settle(t);
    await t.dragUntilVisible(
      find.text('Google Calendar'),
      find.byType(ListView).first,
      const Offset(0, -250),
    );
    await t.drag(find.byType(ListView).first, const Offset(0, -400));
    await settle(t);
  }

  Future<void> openAdd(WidgetTester t) async {
    if (find.byType(TextField).evaluate().isEmpty) {
      await t.tap(find.widgetWithText(OutlinedButton, 'Add task'));
      await settle(t);
    }
  }

  Future<void> addTask(WidgetTester t, String line) async {
    await openAdd(t);
    await t.enterText(find.byType(TextField).first, line);
    await t.pump();
    await t.tap(find.widgetWithText(FilledButton, 'Add'));
    await settle(t);
  }

  setUp(() => clock = at(21, 6));
  tearDown(() async => env.db.close());

  group('signing in', () {
    testWidgets('on Android there is no secret to enter', (t) async {
      await start(t, hasClient: false);
      await openSettings(t);
      expect(find.textContaining('type Android'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Client secret'), findsNothing);
    });

    testWidgets(
      'without a client the steps are shown, and filling them in signs in and syncs',
      (t) async {
        await start(
          t,
          hasClient: false,
          prepare: (c) {
            c.calendar.addRemote(
              'primary',
              start: at(22, 9),
              end: at(22, 10),
              title: 'Team review',
            );
          },
        );
        debugDefaultTargetPlatformOverride = TargetPlatform.linux;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        await openSettings(t);
        expect(find.text('Google Calendar'), findsOneWidget);
        expect(find.textContaining('Desktop app'), findsOneWidget);
        expect(find.text('Not signed in'), findsOneWidget);

        await t.enterText(
          find.widgetWithText(TextField, 'Client ID'),
          '  123.apps.googleusercontent.com ',
        );
        await t.enterText(
          find.widgetWithText(TextField, 'Client secret'),
          'shh',
        );
        await t.tap(find.text('Save and sign in'));
        await settle(t);

        expect(
          (connection.savedId, connection.savedSecret, connection.signIns),
          ('123.apps.googleusercontent.com', 'shh', 1),
        );
        expect(find.text('Signed in as me@example.com'), findsOneWidget);
        expect(find.textContaining('Synced'), findsOneWidget);
        expect(find.textContaining('1 events read'), findsOneWidget);

        await t.tap(find.text('Week').last);
        await settle(t);
        expect(find.text('Team review'), findsOneWidget);
        await stopSyncTimer(t);
      },
    );

    testWidgets('with a saved client there is just a sign-in button', (
      t,
    ) async {
      await start(t, hasClient: true);
      await openSettings(t);
      expect(find.widgetWithText(TextField, 'Client ID'), findsNothing);
      await t.tap(find.text('Sign in with Google'));
      await settle(t);
      expect(find.text('Signed in as me@example.com'), findsOneWidget);
      await stopSyncTimer(t);
    });

    testWidgets('the wait can be cancelled and leaves no error behind', (
      t,
    ) async {
      final gate = Completer<void>();
      await start(t, prepare: (c) => c.signInGate = gate.future);
      await openSettings(t);
      await t.tap(find.text('Sign in with Google'));
      await t.pump();
      expect(find.text('Waiting for you in your browser…'), findsOneWidget);
      await t.tap(find.text('Cancel'));
      await settle(t);
      expect(find.text('Waiting for you in your browser…'), findsNothing);
      expect(find.text('Sign in with Google'), findsOneWidget);
      expect(controller.syncError, isNull);
      expect(controller.connection.signedIn, isFalse);
    });

    testWidgets('a refusal from Google is explained', (t) async {
      await start(
        t,
        prepare: (c) =>
            c.signInError = const OAuthException('Access was not given.'),
      );
      await openSettings(t);
      await t.tap(find.text('Sign in with Google'));
      await settle(t);
      expect(find.text('Access was not given.'), findsOneWidget);
      expect(find.text('Not signed in'), findsOneWidget);
    });

    testWidgets('the sync button in the bar leads to sign-in when signed out', (
      t,
    ) async {
      await start(t);
      await t.tap(find.byTooltip('Sign in to sync your calendar'));
      await settle(t);
      expect(find.text('Google Calendar'), findsOneWidget);
    });

    testWidgets('signing out returns to the signed-out state', (t) async {
      await start(t, signedIn: true);
      await openSettings(t);
      await t.tap(find.text('Sign out'));
      await settle(t);
      expect(connection.signOuts, 1);
      expect(find.text('Not signed in'), findsOneWidget);
      expect(find.text('Sign in with Google'), findsOneWidget);
    });

    testWidgets('the calendar to write to can be chosen', (t) async {
      await start(t, signedIn: true);
      await openSettings(t);
      await t.tap(find.text('Choose which calendar to write to'));
      await settle(t);
      await t.tap(find.byType(DropdownButton<String>));
      await settle(t);
      await t.tap(find.text('Work').last);
      await settle(t);
      expect(controller.settings.calendarWrite, 'work@example.com');
    });
  });

  group('syncing', () {
    testWidgets('Sync now brings in what changed on the calendar', (t) async {
      await start(t, signedIn: true);
      expect(find.text('Synced 06:00'), findsOneWidget);
      connection.calendar.addRemote(
        'primary',
        start: at(22, 9),
        end: at(22, 10),
        title: 'Added in Google',
      );
      await t.tap(find.byTooltip('Sync now'));
      await settle(t);
      expect(find.text('Added in Google'), findsOneWidget);
    });

    testWidgets('applying a plan writes it to the calendar', (t) async {
      await start(t, signedIn: true);
      await addTask(t, 'Write report dur:1h');
      await t.tap(find.text('Schedule 1 task'));
      await settle(t);
      await t.tap(find.text('Apply 1 change'));
      await settle(t);
      final remote = connection.calendar.live('primary');
      expect(remote.map((e) => e.title), ['Write report']);
      expect(remote.single.privateProps['seq'], '1');
    });

    testWidgets(
      'when Google cannot be reached the problem is shown and nothing breaks',
      (t) async {
        await start(
          t,
          signedIn: true,
          prepare: (c) => c.gatewayError = http.ClientException('no route'),
        );
        expect(find.text('Sync problem'), findsOneWidget);
        await openSettings(t);
        expect(find.textContaining('Could not reach Google'), findsOneWidget);
        connection.gatewayError = null;
        await t.tap(find.text('Sync now'));
        await settle(t);
        expect(find.textContaining('Could not reach Google'), findsNothing);
        expect(find.textContaining('Synced'), findsOneWidget);
      },
    );

    testWidgets(
      'a sign-in Google no longer accepts asks the user to sign in again',
      (t) async {
        await start(t, signedIn: true);
        connection.gatewayError = const SignedOut(
          'Google no longer accepts this sign-in. Sign in again.',
        );
        await t.tap(find.byTooltip('Sync now'));
        await settle(t);
        await openSettings(t);
        expect(find.textContaining('Sign in again'), findsOneWidget);
      },
    );

    testWidgets('a meeting added on top of a planned task offers a review', (
      t,
    ) async {
      await start(t, signedIn: true);
      await addTask(t, 'Write report dur:1h');
      await t.tap(find.text('Schedule 1 task'));
      await settle(t);
      await t.tap(find.text('Apply 1 change'));
      await settle(t);
      expect(find.textContaining('Your calendar changed'), findsNothing);

      final placed = (await t.runAsync(() => env.placements.onCalendar()))!
          .single;
      connection.calendar.addRemote(
        'primary',
        start: placed.startAt,
        end: placed.endAt,
        title: 'New meeting',
      );
      await t.tap(find.byTooltip('Sync now'));
      await settle(t);
      expect(
        find.text('Your calendar changed. 1 planned task would have to move.'),
        findsOneWidget,
      );

      await t.tap(find.text('Review'));
      await settle(t);
      expect(find.text('Review the plan'), findsOneWidget);
      expect(find.text('Moved'), findsOneWidget);
    });

    testWidgets('a block dragged to a new time in Google is kept there', (
      t,
    ) async {
      await start(t, signedIn: true);
      await addTask(t, 'Write report dur:1h');
      await t.tap(find.text('Schedule 1 task'));
      await settle(t);
      await t.tap(find.text('Apply 1 change'));
      await settle(t);
      final placed = (await t.runAsync(() => env.placements.onCalendar()))!
          .single;
      connection.calendar.editRemote(
        placed.eventId!,
        start: at(23, 15),
        end: at(23, 15).add(placed.endAt.difference(placed.startAt)),
      );
      await t.tap(find.byTooltip('Sync now'));
      await settle(t);
      final moved = (await t.runAsync(() => env.placements.onCalendar()))!
          .single;
      expect(moved.startAt.isAtSameMomentAs(at(23, 15)), isTrue);
      expect(moved.pinned, isTrue);
      expect(
        find.textContaining('moved by you'),
        findsNothing,
        reason: 'not on this screen',
      );
      await openSettings(t);
      expect(find.textContaining('1 moved by you'), findsOneWidget);
      expect(
        find.textContaining('learned from 1 of your choices'),
        findsOneWidget,
      );
    });
  });

  group('syncing without being asked', () {
    // The timer is made in the zone that saves the settings, so this runs in
    // the test's fake clock and not inside runAsync.
    Future<void> setInterval(WidgetTester t, int minutes) async {
      unawaited(
        controller.saveSettings(
          controller.settings.copyWith(syncIntervalMin: minutes),
        ),
      );
      await settle(t);
    }

    testWidgets('a signed in app syncs on its own every interval while open', (
      t,
    ) async {
      await start(t, signedIn: true);
      await setInterval(t, 0);
      await setInterval(t, 15);
      expect(controller.lastSyncSummary, contains('0 events read'));
      connection.calendar.addRemote(
        'primary',
        start: at(22, 9),
        end: at(22, 10),
        title: 'Team review',
      );

      await t.pump(const Duration(minutes: 14));
      await settle(t);
      expect(
        controller.lastSyncSummary,
        contains('0 events read'),
        reason: 'not due yet',
      );

      await t.pump(const Duration(minutes: 2));
      await settle(t);
      expect(controller.lastSyncSummary, contains('1 events read'));
      await setInterval(t, 0); // no timer left running
    });

    testWidgets('choosing only when I ask stops it', (t) async {
      await start(t, signedIn: true);
      await setInterval(t, 0);
      connection.calendar.addRemote(
        'primary',
        start: at(22, 9),
        end: at(22, 10),
        title: 'Team review',
      );
      await t.pump(const Duration(hours: 2));
      await settle(t);
      expect(controller.lastSyncSummary, contains('0 events read'));
    });

    testWidgets('changing the interval takes effect without a restart', (
      t,
    ) async {
      await start(t, signedIn: true);
      await setInterval(t, 60);
      connection.calendar.addRemote(
        'primary',
        start: at(22, 9),
        end: at(22, 10),
        title: 'Team review',
      );
      await t.pump(const Duration(minutes: 30));
      await settle(t);
      expect(controller.lastSyncSummary, contains('0 events read'));
      await t.pump(const Duration(minutes: 31));
      await settle(t);
      expect(controller.lastSyncSummary, contains('1 events read'));
      await setInterval(t, 0); // no timer left running
    });

    testWidgets(
      'coming back to the app syncs when one is due, and not when it is not',
      (t) async {
        await start(t, signedIn: true);
        await setInterval(t, 30);
        connection.calendar.addRemote(
          'primary',
          start: at(22, 9),
          end: at(22, 10),
          title: 'Team review',
        );

        clock = at(21, 6, 5);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await settle(t);
        expect(
          controller.lastSyncSummary,
          contains('0 events read'),
          reason: 'synced five minutes ago',
        );

        clock = at(21, 7);
        t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await settle(t);
        expect(controller.lastSyncSummary, contains('1 events read'));
        await setInterval(t, 0); // no timer left running
      },
    );

    testWidgets('the settings page offers the choices and saves one', (
      t,
    ) async {
      await start(t, signedIn: true);
      await openSettings(t);
      await t.dragUntilVisible(
        find.text('Sync while the app is open'),
        find.byType(ListView).first,
        const Offset(0, -150),
      );
      expect(find.text('15 min'), findsOneWidget);
      await t.tap(find.text('30 min'));
      await settle(t);
      expect(controller.settings.syncIntervalMin, 30);
      expect(find.textContaining('A closed app does not sync'), findsOneWidget);
      await setInterval(t, 0); // no timer left running
    });
  });
}
