import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequencer/src/app.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer/src/ui/week_page.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'fakes.dart';
import 'sqlite_setup.dart';

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final clock = DateTime.utc(2026, 12, 21, 6);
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
    Size size = const Size(800, 1000),
    bool signedIn = false,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    connection = FakeConnection(signedIn: signedIn);
    await t.runAsync(() async {
      env = AppEnvironment(
        connection: connection,
        db: SequencerDatabase(
          NativeDatabase.memory(setup: SequencerDatabase.configure),
        ),
        zone: const FixedOffsetZone(Duration.zero),
        shippedWeights: weights,
        clock: () => clock,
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
    });
    await t.pumpWidget(SequencerApp(controller: controller));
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

  tearDown(() async => env.db.close());

  testWidgets('typing a task shows how it was understood', (t) async {
    await start(t);
    await openAdd(t);
    await t.enterText(
      find.byType(TextField).first,
      '(A) Report @deep dur:2h due:2026-12-30 loc:office by:transit',
    );
    await t.pump();
    for (final label in [
      '(A)',
      '@deep',
      '2 h',
      'due 2026-12-30',
      'at office',
      'by transit',
    ]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    expect(find.textContaining('No duration yet'), findsNothing);
  });

  testWidgets(
    'a line without a duration says what is missing, and a bad value is reported',
    (t) async {
      await start(t);
      await openAdd(t);
      await t.enterText(find.byType(TextField).first, 'Buy milk dur:soon');
      await t.pump();
      expect(find.textContaining('No duration yet'), findsOneWidget);
      expect(find.textContaining('expected a duration'), findsOneWidget);
    },
  );

  testWidgets(
    'tasks are added, scheduled from the preview and shown on the week',
    (t) async {
      await start(t);
      expect(find.textContaining('Nothing planned yet'), findsOneWidget);
      await addTask(t, '(A) Report dur:2h');
      await addTask(t, '(B) Gym dur:1h');
      expect(find.text('Schedule 2 tasks'), findsOneWidget);

      await t.tap(find.text('Schedule 2 tasks'));
      await settle(t);
      expect(find.text('Review the plan'), findsOneWidget);
      expect(find.byType(CheckboxListTile), findsNWidgets(2));
      expect(find.text('Apply 2 changes'), findsOneWidget);

      await t.tap(find.text('Apply 2 changes'));
      await settle(t);
      expect(find.text('Applied 2 changes'), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Gym'), findsOneWidget);
      expect(
        find.textContaining('Schedule'),
        findsNothing,
        reason: 'the queue is empty again',
      );
      expect(await t.runAsync(() => env.tasks.queue()), isEmpty);
    },
  );

  testWidgets('unticking a change keeps that task in the queue', (t) async {
    await start(t);
    await addTask(t, '(A) Report dur:2h');
    await addTask(t, '(B) Gym dur:1h');
    await t.tap(find.text('Schedule 2 tasks'));
    await settle(t);
    await t.tap(find.widgetWithText(CheckboxListTile, 'Gym'));
    await settle(t);
    expect(find.text('Apply 1 change'), findsOneWidget);
    await t.tap(find.text('Apply 1 change'));
    await settle(t);
    expect(find.text('Report'), findsOneWidget);
    expect(find.text('Gym'), findsNothing);
    final queue = await t.runAsync(() => env.tasks.queue());
    expect(queue!.map((x) => x.todo.text), ['Gym']);
    expect(find.text('Schedule 1 task'), findsOneWidget);
  });

  testWidgets(
    'leaving the preview with Not now writes nothing and logs a rejection',
    (t) async {
      await start(t);
      await addTask(t, 'Report dur:1h');
      await t.tap(find.text('Schedule 1 task'));
      await settle(t);
      await t.tap(find.text('Not now'));
      await settle(t);
      expect(find.text('Review the plan'), findsNothing);
      expect(await t.runAsync(() => env.placements.onCalendar()), isEmpty);
      final rate = await t.runAsync(
        () => DecisionsRepository(env.db).acceptRate(10),
      );
      expect((rate!.accepted, rate.total), (0, 1));
    },
  );

  testWidgets(
    'the queue page lists waiting tasks with what is wrong with them',
    (t) async {
      await start(t);
      await addTask(t, 'No duration yet');
      await t.tap(find.text('Queue').last);
      await settle(t);
      expect(find.text('Waiting to be scheduled · 1'), findsOneWidget);
      expect(find.textContaining('no dur: tag'), findsOneWidget);
      await t.tap(find.byTooltip('Delete'));
      await settle(t);
      expect(find.textContaining('Nothing is waiting'), findsOneWidget);
    },
  );

  testWidgets(
    'a wide screen shows the week as a grid, and it holds the same blocks',
    (t) async {
      await start(t, size: const Size(1400, 900));
      await addTask(t, 'Report dur:1h');
      await t.tap(find.text('Schedule 1 task'));
      await settle(t);
      await t.tap(find.text('Apply 1 change'));
      await settle(t);
      expect(find.byType(WeekGridView), findsOneWidget);
      expect(find.text('Report'), findsOneWidget);
      expect(find.text('Mon 21 Dec'), findsOneWidget);
      expect(tester(t), isNull);
    },
  );

  testWidgets('the week can be changed', (t) async {
    await start(t);
    await t.tap(
      find.descendant(
        of: find.byType(SegmentedButton<PhoneView>),
        matching: find.text('Week'),
      ),
    );
    await settle(t);
    await t.tap(find.byTooltip('Next week'));
    await settle(t);
    expect(controller.weekStart, const LocalDate(2026, 12, 28));
    await t.tap(find.text('Today'));
    await settle(t);
    expect(controller.weekStart, const LocalDate(2026, 12, 21));
  });

  group('settings', () {
    Future<void> openSettings(WidgetTester t) async {
      await t.tap(find.text('Settings').last);
      await settle(t);
    }

    testWidgets('the scheduler can be changed', (t) async {
      await start(t);
      await openSettings(t);
      await t.tap(find.text('Algorithm'));
      await settle(t);
      expect(controller.settings.mode, SchedulerMode.algorithm);
      expect(
        (await t.runAsync(() => env.settings.load()))!.settings.mode,
        SchedulerMode.algorithm,
      );
    });

    testWidgets(
      'after many rejections the page says so and the model can be tried again',
      (t) async {
        await start(t);
        await t.runAsync(() async {
          final d = DecisionsRepository(env.db);
          for (var i = 0; i < 10; i++) {
            await d.log(
              proposalId: 'p$i',
              taskId: 't$i',
              candidates: [
                [1.0],
              ],
              accepted: false,
              mode: 'model',
              now: clock.add(Duration(minutes: i)),
            );
          }
          await controller.load();
        });
        await t.pump();
        await openSettings(t);
        expect(find.text('Switched to the algorithm for now'), findsOneWidget);
        expect(
          find.textContaining('You rejected 10 of your last 10'),
          findsOneWidget,
        );
        await t.tap(find.text('Try the model again'));
        await settle(t);
        expect(find.text('Switched to the algorithm for now'), findsNothing);
      },
    );

    testWidgets(
      'settings written as TOML are saved, and a mistake changes nothing',
      (t) async {
        await start(t);
        await openSettings(t);
        await t.dragUntilVisible(
          find.text('All settings (TOML)'),
          find.byType(ListView).first,
          const Offset(0, -200),
        );
        await t.tap(find.text('All settings (TOML)'));
        await settle(t);
        await t.dragUntilVisible(
          find.widgetWithText(TextField, 'Settings (TOML)'),
          find.byType(ListView).first,
          const Offset(0, -200),
        );
        await t.enterText(
          find.widgetWithText(TextField, 'Settings (TOML)'),
          'this = = not toml',
        );
        await t.ensureVisible(find.text('Save settings'));
        await t.pump();
        await t.tap(find.text('Save settings'));
        await settle(t);
        await t.dragUntilVisible(
          find.textContaining('not valid TOML'),
          find.byType(ListView).first,
          const Offset(0, -150),
        );
        expect(find.textContaining('not valid TOML'), findsOneWidget);
        expect(controller.settings.askOverMin, 90);

        await t.enterText(
          find.widgetWithText(TextField, 'Settings (TOML)'),
          '[travel]\nask_over_min = 45\nmystery = 1\n',
        );
        await t.ensureVisible(find.text('Save settings'));
        await t.pump();
        await t.tap(find.text('Save settings'));
        await settle(t);
        expect(controller.settings.askOverMin, 45);
        await t.dragUntilVisible(
          find.textContaining('unknown setting'),
          find.byType(ListView).first,
          const Offset(0, -150),
        );
        expect(find.textContaining('unknown setting'), findsOneWidget);
      },
    );
  });
}

Object? tester(WidgetTester t) => t.takeException();
