import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequencer/src/app.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'fakes.dart';
import 'sqlite_setup.dart';

DateTime at(int month, int day, int hour, [int minute = 0]) =>
    DateTime.utc(month < 6 ? 2027 : 2026, month, day, hour, minute);

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final clock = at(12, 21, 6);
  late AppEnvironment env;
  late AppController controller;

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
    Settings? settings,
    Size size = const Size(360, 740),
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      env = AppEnvironment(
        db: SequencerDatabase(
          NativeDatabase.memory(setup: SequencerDatabase.configure),
        ),
        zone: const FixedOffsetZone(Duration.zero),
        clock: () => clock,
        connection: FakeConnection(),
      );
      controller = AppController(env);
      await env.settings.save(
        settings ??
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
      await env.events.upsertAll([
        EventInput(
          id: 'a',
          calendarId: 'c',
          startAt: at(12, 21, 9),
          endAt: at(12, 21, 9, 30),
          title: 'Standup',
          location: 'Office',
        ),
        EventInput(
          id: 'b',
          calendarId: 'c',
          startAt: at(12, 29, 11),
          endAt: at(12, 29, 12),
          title: 'Dentist',
        ),
        EventInput(
          id: 'c',
          calendarId: 'c',
          startAt: at(12, 10, 9),
          endAt: at(12, 10, 10),
          title: 'Old meeting',
        ),
        EventInput(
          id: 'd',
          calendarId: 'c',
          startAt: at(1, 5, 14),
          endAt: at(1, 5, 15),
          title: 'January call',
        ),
        EventInput(
          id: 'e',
          calendarId: 'c',
          startAt: at(3, 5, 14),
          endAt: at(3, 5, 15),
          title: 'March call',
        ),
      ], now: clock);
      await env.tasks.add('Report dur:2h id:rep', now: clock);
      await env.placements.apply(
        [
          PlacementInput(
            taskId: 'rep',
            chunkIdx: 0,
            chunkCount: 1,
            startAt: at(12, 23, 10),
            endAt: at(12, 23, 11, 30),
            slots: 3,
          ),
        ],
        replacing: ['rep'],
      );
      await controller.load();
    });
    await t.pumpWidget(SequencerApp(controller: controller));
    await settle(t);
  }

  tearDown(() async => env.db.close());

  double top(WidgetTester t, Finder f) => t.getTopLeft(f).dy;

  group('agenda', () {
    testWidgets(
      'lists the days that have something, across weeks, and skips the empty ones',
      (t) async {
        await start(t);
        expect(find.text('December 2026'), findsOneWidget);
        expect(find.byTooltip('Jump to date'), findsOneWidget);
        expect(find.text('Mon 21 Dec · today'), findsOneWidget);
        for (final title in ['Standup', 'Report', 'Dentist']) {
          expect(
            find.text(title, skipOffstage: false),
            findsOneWidget,
            reason: title,
          );
        }
        expect(
          find.text('Thu 24 Dec', skipOffstage: false),
          findsNothing,
          reason: 'nothing on that day',
        );
        expect(find.text('Tue 29 Dec', skipOffstage: false), findsOneWidget);
        expect(
          find.text('Old meeting', skipOffstage: false),
          findsNothing,
          reason: 'before the first day loaded',
        );
        expect(
          find.text('March call', skipOffstage: false),
          findsNothing,
          reason: 'beyond the last day loaded',
        );
      },
    );

    testWidgets('starts at today, with a week of the past above it', (t) async {
      await start(t);
      final y = top(t, find.text('Mon 21 Dec · today'));
      expect(
        y,
        inInclusiveRange(100, 330),
        reason: 'near the top, with the header above it',
      );
    });

    testWidgets('can reach further back and further ahead', (t) async {
      await start(t);
      await t.ensureVisible(find.textContaining('Show earlier than'));
      await t.pump();
      await t.tap(find.textContaining('Show earlier than'));
      await settle(t);
      expect(find.text('Old meeting', skipOffstage: false), findsOneWidget);
      await t.ensureVisible(
        find.textContaining('Show later than', skipOffstage: false),
      );
      await t.pump();
      await t.tap(find.textContaining('Show later than', skipOffstage: false));
      await settle(t);
      expect(find.text('March call', skipOffstage: false), findsOneWidget);
    });

    testWidgets('each item says when, what and what kind', (t) async {
      await start(t);
      expect(find.text('09:00–09:30'), findsOneWidget);
      expect(find.textContaining('Calendar event · Office'), findsOneWidget);
      expect(find.textContaining('Planned'), findsOneWidget);
    });

    testWidgets('an empty calendar says what to do', (t) async {
      await start(t);
      await t.runAsync(() async {
        await env.events.delete('a', 'c');
        await env.events.delete('b', 'c');
        await env.events.delete('c', 'c');
        await env.events.delete('d', 'c');
        await env.tasks.delete('rep');
        await controller.load();
      });
      await t.pump();
      await settle(t);
      expect(find.textContaining('Nothing planned yet'), findsOneWidget);
    });
  });

  group('jumping to a date', () {
    testWidgets(
      'the calendar button opens a month with dots on days that have something',
      (t) async {
        await start(t);
        await t.tap(find.byTooltip('Jump to date'));
        await settle(t);
        expect(find.text('Jump to date'), findsOneWidget);
        expect(find.text('Go to Mon 21 Dec'), findsOneWidget);
        final withItems = t
            .widgetList<Semantics>(find.byType(Semantics))
            .where((s) => s.properties.label?.contains('has items') ?? false)
            .map((s) => s.properties.label!)
            .toList();
        expect(
          withItems.any((l) => l.startsWith('Monday 21 December')),
          isTrue,
        );
        expect(
          withItems.any((l) => l.startsWith('Wednesday 23 December')),
          isTrue,
        );
        expect(
          withItems.any((l) => l.startsWith('Tuesday 29 December')),
          isTrue,
        );
        expect(
          withItems.any((l) => l.startsWith('Thursday 24 December')),
          isFalse,
        );
        expect(withItems.any((l) => l.contains('today')), isTrue);
      },
    );

    testWidgets('choosing a day scrolls the agenda to it', (t) async {
      await start(t);
      await t.tap(find.byTooltip('Jump to date'));
      await settle(t);
      await t.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('29'),
        ),
      );
      await t.pump();
      expect(find.text('Go to Tue 29 Dec'), findsOneWidget);
      await t.tap(find.text('Go to Tue 29 Dec'));
      await settle(t);
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        top(t, find.text('Tue 29 Dec')),
        inInclusiveRange(100, 330),
        reason: 'scrolled to the top of the list',
      );
    });

    testWidgets('other months can be reached, and their days are loaded', (
      t,
    ) async {
      await start(t);
      await t.tap(find.byTooltip('Jump to date'));
      await settle(t);
      await t.tap(find.byTooltip('Next month'));
      await settle(t);
      expect(find.text('January 2027'), findsOneWidget);
      await t.tap(
        find.descendant(of: find.byType(AlertDialog), matching: find.text('5')),
      );
      await t.pump();
      await t.tap(find.text('Go to Tue 5 Jan'));
      await settle(t);
      expect(find.text('January call'), findsOneWidget);
      expect(find.text('January 2027'), findsOneWidget);
    });

    testWidgets(
      'Today in the dialog returns to today, and Cancel changes nothing',
      (t) async {
        await start(t);
        await t.tap(find.byTooltip('Jump to date'));
        await settle(t);
        await t.tap(find.byTooltip('Next month'));
        await settle(t);
        await t.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('Today'),
          ),
        );
        await settle(t);
        expect(find.text('December 2026'), findsWidgets);
        expect(find.text('Go to Mon 21 Dec'), findsOneWidget);
        await t.tap(find.text('Cancel'));
        await settle(t);
        expect(find.byType(AlertDialog), findsNothing);
        expect(controller.agendaFocus, controller.today);
      },
    );

    testWidgets('weeks starting on Sunday show Sunday first', (t) async {
      await start(
        t,
        settings: Settings.defaults().copyWith(
          weekStart: 'sunday',
          places: const [
            PlaceSetting(
              name: 'Home',
              address: '1 Home St',
              contexts: ['home'],
            ),
          ],
        ),
      );
      await t.tap(find.byTooltip('Jump to date'));
      await settle(t);
      final initials = [
        for (final w in t.widgetList<Text>(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(Text),
          ),
        ))
          w.data ?? '',
      ].where((x) => x.length == 1 && 'SMTWF'.contains(x)).take(7).toList();
      expect(initials, ['S', 'M', 'T', 'W', 'T', 'F', 'S']);
    });
  });

  group('the week on a phone', () {
    Future<void> openWeek(WidgetTester t) async {
      await t.tap(
        find.descendant(
          of: find.byType(SegmentedButton<PhoneView>),
          matching: find.text('Week'),
        ),
      );
      await settle(t);
    }

    testWidgets('shows seven days with today picked and what is in it', (
      t,
    ) async {
      await start(t);
      await openWeek(t);
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('Monday 21 December · 1 item'), findsOneWidget);
      expect(find.text('Standup'), findsOneWidget);
      expect(find.text('Report'), findsNothing, reason: 'that is on Wednesday');
      for (final n in ['21', '22', '23', '24', '25', '26', '27']) {
        expect(find.text(n), findsWidgets, reason: n);
      }
    });

    testWidgets(
      'tapping a day shows its items, and Open in agenda goes there',
      (t) async {
        await start(t);
        await openWeek(t);
        await t.tap(find.text('23'));
        await settle(t);
        expect(find.text('Wednesday 23 December · 1 item'), findsOneWidget);
        expect(find.text('Report'), findsOneWidget);
        await t.tap(find.text('Open in agenda'));
        await settle(t);
        expect(controller.phoneView, PhoneView.agenda);
        expect(top(t, find.text('Wed 23 Dec')), inInclusiveRange(100, 330));
      },
    );

    testWidgets('a day with nothing says so', (t) async {
      await start(t);
      await openWeek(t);
      await t.tap(find.text('25'));
      await settle(t);
      expect(find.text('Nothing on this day.'), findsOneWidget);
    });

    testWidgets(
      'the week can be changed and the calendar button jumps to any week',
      (t) async {
        await start(t);
        await openWeek(t);
        await t.tap(find.byTooltip('Next week'));
        await settle(t);
        expect(
          find.text('Dentist'),
          findsNothing,
          reason: 'the first day picked is Monday 28',
        );
        await t.tap(find.text('29'));
        await settle(t);
        expect(find.text('Dentist'), findsOneWidget);
        await t.tap(find.byTooltip('Jump to date'));
        await settle(t);
        await t.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text('22'),
          ),
        );
        await t.pump();
        await t.tap(find.textContaining('Go to'));
        await settle(t);
        expect(controller.weekStart, const LocalDate(2026, 12, 21));
        expect(controller.selectedDay, const LocalDate(2026, 12, 22));
        await t.tap(find.text('Today'));
        await settle(t);
        expect(find.text('Monday 21 December · 1 item'), findsOneWidget);
      },
    );
  });

  group('small screens', () {
    for (final entry in {
      'a small phone': const Size(320, 568),
      'a phone': const Size(360, 740),
      'a tablet in portrait': const Size(760, 1000),
    }.entries) {
      testWidgets('both views fit on ${entry.key}', (t) async {
        await start(t, size: entry.value);
        expect(t.takeException(), isNull);
        await t.tap(
          find.descendant(
            of: find.byType(SegmentedButton<PhoneView>),
            matching: find.text('Week'),
          ),
        );
        await settle(t);
        expect(t.takeException(), isNull);
        await t.tap(find.byTooltip('Jump to date'));
        await settle(t);
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('large text does not break the layout', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await start(t, size: const Size(360, 740));
      expect(t.takeException(), isNull);
      await t.tap(
        find.descendant(
          of: find.byType(SegmentedButton<PhoneView>),
          matching: find.text('Week'),
        ),
      );
      await settle(t);
      expect(t.takeException(), isNull);
    });
  });
}
