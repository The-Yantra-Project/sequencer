import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequencer/src/app.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/environment.dart';
import 'package:sequencer/src/ui/slots_page.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'fakes.dart';
import 'sqlite_setup.dart';

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  final clock = DateTime.utc(2026, 12, 21, 6);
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
    Size size = const Size(800, 1000),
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
      await env.settings.save(Settings.defaults(), now: clock);
      await controller.load();
    });
    await t.pumpWidget(SequencerApp(controller: controller));
    await settle(t);
  }

  Future<void> openSettings(WidgetTester t) async {
    await t.tap(find.text('Settings').last);
    await settle(t);
  }

  Future<void> openTile(WidgetTester t, String title) async {
    await openSettings(t);
    await t.dragUntilVisible(
      find.text(title),
      find.byType(ListView).first,
      const Offset(0, -150),
    );
    await t.tap(find.text(title));
    await settle(t);
  }

  Future<Settings> stored(WidgetTester t) async =>
      (await t.runAsync(() => env.settings.load()))!.settings;

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> type(WidgetTester t, String label, String text) async {
    await t.enterText(field(label), text);
    await t.pump();
  }

  Future<void> saveSheet(WidgetTester t, String button) async {
    await t.ensureVisible(find.text(button));
    await t.pump();
    await t.tap(find.text(button));
    await settle(t);
  }

  tearDown(() async => env.db.close());

  testWidgets('settings lists the three editors with a summary of each', (
    t,
  ) async {
    await start(t);
    await openSettings(t);
    await t.dragUntilVisible(
      find.text('Kinds of work'),
      find.byType(ListView).first,
      const Offset(0, -150),
    );
    expect(find.text('YOUR WEEK'), findsOneWidget);
    expect(find.text('2 slots: Sleep, Office hours'), findsOneWidget);
    expect(find.text('1 place · travel times: OpenStreetMap'), findsOneWidget);
    expect(find.text('4 contexts matched to a kind of work'), findsOneWidget);
  });

  group('time slots', () {
    testWidgets(
      'the current slots are listed in plain words, with a picture of the week',
      (t) async {
        await start(t);
        await openTile(t, 'Time slots');
        expect(find.text('Sleep'), findsOneWidget);
        expect(
          find.text(
            '23:00–07:00 (next day) · Every day · Nothing goes here, never broken',
          ),
          findsOneWidget,
        );
        expect(find.text('Office hours'), findsOneWidget);
        expect(
          find.text(
            '09:00–17:00 · Mon–Fri · Only @work @admin, broken only if nothing else fits',
          ),
          findsOneWidget,
        );
        expect(find.byType(SlotsPreview), findsOneWidget);
      },
    );

    testWidgets(
      'a slot can be added, changed and deleted, and each change is saved',
      (t) async {
        await start(t);
        await openTile(t, 'Time slots');
        await t.tap(find.text('Add slot'));
        await settle(t);
        expect(find.text('New slot'), findsOneWidget);
        expect(
          find
              .widgetWithText(FilledButton, 'Save slot')
              .evaluate()
              .single
              .widget,
          isA<FilledButton>().having((b) => b.onPressed, 'onPressed', isNull),
          reason: 'a name is needed first',
        );
        await type(t, 'Name', 'Lunch');
        await saveSheet(t, 'Save slot');
        expect(find.text('Lunch'), findsOneWidget);
        expect(
          find.text(
            '12:00–13:00 · Every day · Nothing goes here, broken only if nothing else fits',
          ),
          findsOneWidget,
        );
        expect((await stored(t)).slots.map((x) => x.name), [
          'Sleep',
          'Office hours',
          'Lunch',
        ]);

        await t.tap(find.text('Lunch'));
        await settle(t);
        expect(find.text('Edit slot'), findsOneWidget);
        await type(t, 'End', '13:30');
        await saveSheet(t, 'Save slot');
        expect(
          find.text(
            '12:00–13:30 · Every day · Nothing goes here, broken only if nothing else fits',
          ),
          findsOneWidget,
        );
        expect((await stored(t)).slots.last.endMin, 13 * 60 + 30);

        await t.tap(find.byTooltip('Delete Lunch'));
        await settle(t);
        expect(find.text('Lunch'), findsNothing);
        expect((await stored(t)).slots.map((x) => x.name), [
          'Sleep',
          'Office hours',
        ]);
      },
    );

    testWidgets(
      'mistakes are explained and nothing is saved until they are fixed',
      (t) async {
        await start(t);
        await openTile(t, 'Time slots');
        await t.tap(find.text('Add slot'));
        await settle(t);
        bool canSave() =>
            (find
                        .widgetWithText(FilledButton, 'Save slot')
                        .evaluate()
                        .single
                        .widget
                    as FilledButton)
                .onPressed !=
            null;
        expect(find.text('Give the slot a name.'), findsOneWidget);
        await type(t, 'Name', 'X');
        expect(canSave(), isTrue);
        await type(t, 'Start', '25:00');
        expect(find.textContaining('Write times as HH:MM'), findsOneWidget);
        expect(canSave(), isFalse);
        await type(t, 'Start', '09:00');
        await type(t, 'End', '09:00');
        expect(
          find.textContaining('start and end must differ'),
          findsOneWidget,
        );
        await type(t, 'End', '07:00');
        expect(find.text('Ends the next day.'), findsOneWidget);
        expect(canSave(), isTrue);
        for (final d in ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']) {
          await t.tap(find.widgetWithText(FilterChip, d));
        }
        await t.pump();
        expect(find.text('Pick at least one day.'), findsOneWidget);
        await t.tap(find.text('Weekdays'));
        await t.pump();
        expect(canSave(), isTrue);
        await t.tap(find.text('Only some'));
        await t.pump();
        expect(
          find.textContaining('Name at least one context'),
          findsOneWidget,
        );
        await type(t, 'Contexts allowed', '@Work, deep');
        expect(canSave(), isTrue);
        await saveSheet(t, 'Save slot');
        final slot = (await stored(t)).slots.last;
        expect(
          (slot.name, slot.startMin, slot.endMin, slot.rule),
          ('X', 540, 420, SlotRule.context),
        );
        expect(slot.contexts, ['work', 'deep']);
        expect(slot.days, {1, 2, 3, 4, 5});
        expect(
          find.text(
            '09:00–07:00 (next day) · Mon–Fri · Only @work @deep, broken only if nothing else fits',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('a slot that is never broken can be chosen', (t) async {
      await start(t);
      await openTile(t, 'Time slots');
      await t.tap(find.text('Add slot'));
      await settle(t);
      await type(t, 'Name', 'Gym');
      await t.tap(find.text('Never break it'));
      await t.pump();
      await saveSheet(t, 'Save slot');
      expect((await stored(t)).slots.last.severity, Severity.hard);
      expect(
        find.textContaining('Nothing goes here, never broken'),
        findsNWidgets(2),
      );
    });

    testWidgets('cancelling changes nothing', (t) async {
      await start(t);
      await openTile(t, 'Time slots');
      await t.tap(find.text('Add slot'));
      await settle(t);
      await type(t, 'Name', 'Nope');
      await t.tap(find.text('Cancel'));
      await settle(t);
      expect(find.text('Nope'), findsNothing);
      expect((await stored(t)).slots.length, 2);
    });

    testWidgets('the default slots can be brought back', (t) async {
      await start(t);
      await openTile(t, 'Time slots');
      await t.tap(find.byTooltip('Delete Sleep'));
      await t.pump();
      await settle(t);
      expect(find.text('Sleep'), findsNothing);
      await t.dragUntilVisible(
        find.text('Reset to the default slots'),
        find.byType(ListView).first,
        const Offset(0, -150),
      );
      await t.tap(find.text('Reset to the default slots'));
      await settle(t);
      expect(find.text('Sleep'), findsOneWidget);
    });

    testWidgets('with no slots the page says tasks may go any time', (t) async {
      await start(t);
      await t.runAsync(() async {
        await env.settings.save(
          Settings.defaults().copyWith(slots: const []),
          now: clock,
        );
        await controller.load();
      });
      await openTile(t, 'Time slots');
      expect(
        find.text('No slots. Tasks may go at any time of day.'),
        findsOneWidget,
      );
    });

    testWidgets(
      'a blocked hour added here keeps tasks out of it when planning',
      (t) async {
        await start(t);
        await openTile(t, 'Time slots');
        await t.tap(find.text('Add slot'));
        await settle(t);
        await type(t, 'Name', 'Mornings off');
        await type(t, 'Start', '07:00');
        await type(t, 'End', '10:00');
        await t.tap(find.text('Never break it'));
        await t.pump();
        await saveSheet(t, 'Save slot');

        await t.runAsync(() async {
          await env.tasks.add('Write notes dur:1h id:n', now: clock);
          await controller.load();
          final s = await controller.startPreview();
          await s.apply();
        });
        final block = (await t.runAsync(() => env.placements.onCalendar()))!
            .single;
        expect(
          block.startAt.toUtc().hour,
          greaterThanOrEqualTo(10),
          reason: 'not inside the hours that were blocked',
        );
      },
    );

    testWidgets('without that slot the same task goes in the first free hour', (
      t,
    ) async {
      await start(t);
      await t.runAsync(() async {
        await env.tasks.add('Write notes dur:1h id:n', now: clock);
        await controller.load();
        final s = await controller.startPreview();
        await s.apply();
      });
      final block = (await t.runAsync(() => env.placements.onCalendar()))!
          .single;
      expect(block.startAt.toUtc().hour, 7);
    });
  });

  group('places and travel', () {
    testWidgets('lists the places, the first being the default', (t) async {
      await start(t);
      await openTile(t, 'Places and travel');
      expect(find.text('Home · default'), findsOneWidget);
      expect(find.textContaining('No address yet'), findsOneWidget);
      expect(
        find.textContaining(
          'Addresses are looked up and trips timed with OpenStreetMap',
        ),
        findsOneWidget,
      );
    });

    testWidgets(
      'a place can be added with contexts, and the places table follows',
      (t) async {
        await start(t);
        await openTile(t, 'Places and travel');
        await t.tap(find.text('Add place'));
        await settle(t);
        await type(t, 'Name', 'Office');
        await type(t, 'Address', '2 Work Rd');
        await type(t, 'Tasks with these contexts go here', 'work, @Admin');
        await saveSheet(t, 'Save place');
        expect(find.text('Office'), findsOneWidget);
        expect(
          find.text('2 Work Rd · not found on the map yet · for @work @admin'),
          findsOneWidget,
        );
        final s = await stored(t);
        expect(s.places.map((p) => p.name), ['Home', 'Office']);
        expect(s.places.last.contexts, ['work', 'admin']);
        final row = await t.runAsync(
          () => PlacesRepository(env.db).byName('Office'),
        );
        expect(row!.contexts, ['admin', 'work']);
        expect(
          s.mappingConfig(const LocalDate(2026, 12, 21)).placeOfContext['work'],
          1,
        );
      },
    );

    testWidgets('a name that is taken is refused, whatever its case', (
      t,
    ) async {
      await start(t);
      await openTile(t, 'Places and travel');
      await t.tap(find.text('Add place'));
      await settle(t);
      await type(t, 'Name', 'home');
      expect(
        find.text('You already have a place called home.'),
        findsOneWidget,
      );
      expect(
        (find
                    .widgetWithText(FilledButton, 'Save place')
                    .evaluate()
                    .single
                    .widget
                as FilledButton)
            .onPressed,
        isNull,
      );
    });

    testWidgets(
      'a place can be made the default, and deleted unless it is the only one',
      (t) async {
        await start(t);
        await openTile(t, 'Places and travel');
        await t.tap(find.byTooltip('More for Home'));
        await settle(t);
        expect(find.text('Delete').evaluate().length, 1);
        final onlyDelete = t.widget<PopupMenuItem<String>>(
          find.widgetWithText(PopupMenuItem<String>, 'Delete'),
        );
        expect(onlyDelete.enabled, isFalse, reason: 'the last place stays');
        await t.tapAt(const Offset(5, 5));
        await settle(t);

        await t.runAsync(() async {
          await env.settings.save(
            Settings.defaults().copyWith(
              places: const [
                PlaceSetting(name: 'Home'),
                PlaceSetting(name: 'Office', address: '2 Work Rd'),
              ],
            ),
            now: clock,
          );
          await controller.load();
        });
        await t.pump();
        await t.tap(find.byTooltip('More for Office'));
        await settle(t);
        await t.tap(find.text('Make default'));
        await settle(t);
        expect((await stored(t)).places.map((p) => p.name), ['Office', 'Home']);
        expect(find.text('Office · default'), findsOneWidget);

        await t.tap(find.byTooltip('More for Home'));
        await settle(t);
        await t.tap(find.text('Delete'));
        await settle(t);
        expect((await stored(t)).places.map((p) => p.name), ['Office']);
        expect(
          await t.runAsync(() => PlacesRepository(env.db).byName('Home')),
          isNull,
        );
      },
    );

    testWidgets('travel choices are saved, and a bad value is not', (t) async {
      await start(t);
      await openTile(t, 'Places and travel');
      await t.tap(find.text('OpenStreetMap'));
      await settle(t);
      expect((await stored(t)).travelProvider, TravelProvider.osm);
      expect(find.text('Routing server (OSRM or Valhalla)'), findsOneWidget);

      await t.enterText(
        field('Routing server (OSRM or Valhalla)'),
        'ftp://nope',
      );
      await t.pump();
      expect(find.text('Start with http:// or https://'), findsOneWidget);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t);
      expect((await stored(t)).osmRoutingUrl, '');
      await t.enterText(
        field('Routing server (OSRM or Valhalla)'),
        'https://router.example.org',
      );
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t);
      expect((await stored(t)).osmRoutingUrl, 'https://router.example.org');

      await t.dragUntilVisible(
        field('Ask me before planning a trip longer than (minutes)'),
        find.byType(ListView).first,
        const Offset(0, -100),
      );
      await t.enterText(
        field('Ask me before planning a trip longer than (minutes)'),
        '5',
      );
      await t.pump();
      expect(find.text('Enter a whole number from 15 to 600.'), findsOneWidget);
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t);
      expect((await stored(t)).askOverMin, 90);
      await t.enterText(
        field('Ask me before planning a trip longer than (minutes)'),
        '45',
      );
      await t.testTextInput.receiveAction(TextInputAction.done);
      await settle(t);
      expect((await stored(t)).askOverMin, 45);
    });

    testWidgets('the usual way of travelling can be changed', (t) async {
      await start(t);
      await openTile(t, 'Places and travel');
      await t.dragUntilVisible(
        find.text('How I usually travel'),
        find.byType(ListView).first,
        const Offset(0, -100),
      );
      expect(
        (await stored(t)).defaultTravelMode,
        0,
        reason: 'drive is the default',
      );
      await t.tap(find.text('Drive').last);
      await settle(t);
      await t.tap(find.text('Walk').last);
      await settle(t);
      expect((await stored(t)).defaultTravelMode, 2);
    });
  });

  group('kinds of work', () {
    testWidgets('contexts can be matched to a kind, added and removed', (
      t,
    ) async {
      await start(t);
      await openTile(t, 'Kinds of work');
      expect(find.text('@deep'), findsOneWidget);
      expect(
        find.text(
          'Deep work: Needs long, quiet stretches. Best placed in your best hours.',
        ),
        findsOneWidget,
      );

      await type(t, 'Context', '@Writing');
      await t.tap(find.text('Add'));
      await settle(t);
      expect((await stored(t)).contextKinds['writing'], 'deep');
      expect(
        (await stored(t))
            .mappingConfig(const LocalDate(2026, 12, 21))
            .kindOfContext['writing'],
        0,
      );
      expect(find.widgetWithText(ListTile, '@writing'), findsOneWidget);

      await type(t, 'Context', 'writing');
      expect(find.text('@writing is already listed.'), findsOneWidget);

      await t.tap(find.byTooltip('Remove @writing'));
      await settle(t);
      expect((await stored(t)).contextKinds.containsKey('writing'), isFalse);
    });

    testWidgets('a kind can be changed for a context', (t) async {
      await start(t);
      await openTile(t, 'Kinds of work');
      await t.tap(find.byType(DropdownButton<String>).first);
      await settle(t);
      await t.tap(find.text('Health').last);
      await settle(t);
      expect((await stored(t)).contextKinds.values, contains('health'));
    });
  });

  group('small screens', () {
    for (final size in [const Size(320, 568), const Size(360, 740)]) {
      for (final page in ['Time slots', 'Places and travel', 'Kinds of work']) {
        testWidgets('$page fits on a ${size.width.toInt()} px phone', (
          t,
        ) async {
          await start(t, size: size);
          await openTile(t, page);
          expect(t.takeException(), isNull);
          if (page == 'Time slots') {
            await t.tap(find.text('Add slot'));
            await settle(t);
            expect(t.takeException(), isNull, reason: 'slot editor');
          }
          if (page == 'Places and travel') {
            await t.tap(find.text('Add place'));
            await settle(t);
            expect(t.takeException(), isNull, reason: 'place editor');
          }
        });
      }
    }

    testWidgets('large text does not break the editors', (t) async {
      t.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      await start(t, size: const Size(360, 740));
      await openTile(t, 'Time slots');
      expect(t.takeException(), isNull);
      await t.tap(find.text('Add slot'));
      await settle(t);
      expect(t.takeException(), isNull);
    });
  });
}
