import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:test/test.dart';

import 'sqlite_setup.dart';

final monday = DateTime.utc(2026, 12, 21);
DateTime at(int day, int hour, [int minute = 0]) =>
    DateTime.utc(2026, 12, day, hour, minute);

void main() {
  useSystemSqlite();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late SequencerDatabase db;
  late TasksRepository tasks;
  late PlacementsRepository placements;
  late EventsRepository events;
  late SettingsRepository settingsRepo;
  late TravelRepository travel;
  late PlanningService service;
  final before = at(21, 6);

  Settings base() => Settings.defaults().copyWith(
    places: const [
      PlaceSetting(name: 'Home', address: '1 Home St', contexts: ['home']),
      PlaceSetting(
        name: 'Office',
        address: '2 Work Rd',
        contexts: ['work', 'admin'],
      ),
      PlaceSetting(name: 'Gym', address: '3 Gym Ln', contexts: ['health']),
    ],
  );

  Future<void> useSettings(Settings s) => settingsRepo.save(s, now: before);

  setUp(() async {
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    tasks = TasksRepository(db, random: Random(1));
    placements = PlacementsRepository(db);
    events = EventsRepository(db);
    settingsRepo = SettingsRepository(db);
    travel = TravelRepository(db);
    service = PlanningService(
      db,
      zone: const FixedOffsetZone(Duration.zero),
      random: Random(2),
    );
    await useSettings(base());
  });

  tearDown(() => db.close());

  group('planning the week', () {
    test('an empty database gives an empty plan', () async {
      final p = await service.plan(now: before);
      expect(p.changes, isEmpty);
      expect(p.blocked, isFalse);
      expect(p.grid.start, const LocalDate(2026, 12, 21));
    });

    test(
      'tasks are placed, applied, and a second plan changes nothing',
      () async {
        await tasks.add('(A) Report @work dur:2h id:rep', now: before);
        await tasks.add('(B) Gym @health dur:1h loc:gym id:gym', now: before);
        final p = await service.plan(now: before);
        expect(p.effective.map((c) => c.taskId).toSet(), {'rep', 'gym'});
        expect(p.problems, isEmpty);
        final report = await service.apply(p);
        expect((report.placed, report.split, report.moved), (2, 0, 0));

        final rep = (await placements.forTask('rep')).single;
        final gym = (await placements.forTask('gym')).single;
        expect(rep.endAt.difference(rep.startAt), const Duration(minutes: 150));
        expect(rep.state, PlacementState.scheduled);
        for (final r in [rep, gym]) {
          expect(r.startAt.hour, greaterThanOrEqualTo(7));
          expect(r.endAt.isAfter(at(21, 23)) && r.startAt.day == 21, isFalse);
        }
        expect(
          rep.endAt.isAfter(gym.startAt) && rep.startAt.isBefore(gym.endAt),
          isFalse,
          reason: 'no overlap',
        );

        final again = await service.plan(now: before);
        expect(again.effective, isEmpty);
        expect((await service.apply(again)).changedAnything, isFalse);
      },
    );

    test(
      'protected events are avoided, owned and all-day events are not',
      () async {
        await events.upsertAll([
          EventInput(
            id: 'm',
            calendarId: 'c',
            startAt: at(21, 7),
            endAt: at(21, 9),
            title: 'Standup',
            location: 'Office',
          ),
          EventInput(
            id: 'bday',
            calendarId: 'c',
            startAt: at(21, 0),
            endAt: at(22, 0),
            title: 'Birthday',
          ),
          EventInput(
            id: 'own',
            calendarId: 'c',
            startAt: at(21, 9),
            endAt: at(21, 12),
            title: 'Ours',
            ownership: Ownership.owned,
          ),
        ], now: before);
        await tasks.add('Report @work dur:1h id:rep', now: before);
        final p = await service.plan(now: before);
        expect(p.changes.single.after.single.start, at(21, 9));
      },
    );

    test('a missed task is placed again after now', () async {
      await tasks.add('Call dur:25m id:call', now: before);
      await placements.apply(
        [
          PlacementInput(
            taskId: 'call',
            chunkIdx: 0,
            chunkCount: 1,
            startAt: at(21, 7),
            endAt: at(21, 7, 30),
            slots: 1,
          ),
        ],
        replacing: ['call'],
      );
      final now = at(22, 8);
      final p = await service.plan(now: now);
      final c = p.changes.single;
      expect(c.reason, 'Missed; placed again');
      expect(c.after.single.start, at(22, 8));
      await service.apply(p);
      final rows = await placements.forTask('call');
      expect(rows.length, 1);
      expect(rows.single.state, PlacementState.scheduled);
    });

    test(
      'a chunk that has started is never moved, even for a more important task',
      () async {
        await tasks.add('(C) Deep dur:2h id:deep', now: before);
        await placements.apply(
          [
            PlacementInput(
              taskId: 'deep',
              chunkIdx: 0,
              chunkCount: 1,
              startAt: at(21, 8),
              endAt: at(21, 10, 30),
              slots: 5,
            ),
          ],
          replacing: ['deep'],
        );
        await events.upsertAll([
          EventInput(
            id: 'm',
            calendarId: 'c',
            startAt: at(21, 10, 30),
            endAt: at(21, 23),
            title: 'Workshop',
          ),
        ], now: before);
        await tasks.add(
          '(A) Urgent dur:2h due:2026-12-21 id:urgent',
          now: before,
        );
        final p = await service.plan(now: at(21, 9));
        expect(
          p.changes.firstWhere((c) => c.taskId == 'deep').kind,
          ChangeKind.unchanged,
        );
        final urgent = p.changes.firstWhere((c) => c.taskId == 'urgent');
        expect(urgent.after.every((c) => c.start.day > 21), isTrue);
        expect(p.warnings.map((w) => w.kind), contains(WarningKind.late));
      },
    );

    test('kept tasks stay put and excluded tasks are left out', () async {
      await tasks.add('(C) Old dur:1h id:old', now: before);
      final first = await service.plan(now: before);
      await service.apply(first);
      final oldStart = (await placements.forTask('old')).single.startAt;

      await events.upsertAll([
        EventInput(
          id: 'm',
          calendarId: 'c',
          startAt: oldStart,
          endAt: oldStart.add(const Duration(hours: 1)),
          title: 'New meeting',
        ),
      ], now: before);
      final moves = await service.plan(now: before);
      expect(
        moves.changes.single.kind,
        isNot(ChangeKind.unchanged),
        reason: 'a protected event takes its slot',
      );
      final unconflicted = await service.plan(now: before, excluded: {'old'});
      expect(unconflicted.changes, isEmpty);
      final kept = await service.plan(now: before, kept: {'old'});
      expect(kept.changes.single.kind, ChangeKind.unchanged);
      expect(
        kept.changes.single.after.single.start.isAtSameMomentAs(oldStart),
        isTrue,
      );
    });
  });

  group('travel', () {
    Future<(int, int)> officeAndGym() async {
      final places = PlacesRepository(db);
      return (
        (await places.byName('Office'))!.id,
        (await places.byName('Gym'))!.id,
      );
    }

    test(
      'an unanswered long trip blocks applying until the user decides',
      () async {
        final (office, gym) = await officeAndGym();
        final now = before;
        for (final pair in [(office, gym), (gym, office)]) {
          await travel.putCache(
            TravelRepository.cacheKey(pair.$1, pair.$2, 0, travelBucket),
            'osm',
            190,
            now: now,
          );
        }
        await tasks.add(
          '(A) Report @work dur:2h due:2026-12-21 id:rep',
          now: before,
        );
        await tasks.add(
          '(B) Gym @health loc:gym dur:1h due:2026-12-21 id:gym',
          now: before,
        );
        final blocked = await service.plan(now: now);
        expect(blocked.blocked, isTrue);
        expect(blocked.pendingTravel.length, 2);
        await expectLater(
          service.apply(blocked),
          throwsA(isA<PlanBlockedException>()),
        );
        expect(
          await placements.forTask('rep'),
          isEmpty,
          reason: 'nothing was written',
        );

        await travel.setRule(
          office,
          gym,
          0,
          TravelPolicyKind.fixed,
          fixedMinutes: 60,
        );
        await travel.setRule(
          gym,
          office,
          0,
          TravelPolicyKind.fixed,
          fixedMinutes: 60,
        );
        final plan = await service.plan(now: now);
        expect(plan.blocked, isFalse);
        final report = await service.apply(plan);
        expect(
          report.travelAdded,
          2,
          reason: 'from home to the report, and from the report to the gym',
        );
        final rep = (await placements.forTask('rep')).single;
        final g = (await placements.forTask('gym')).single;
        final between = (await travel.blocks())
            .where((b) => b.fromKey == 'rep')
            .single;
        expect(between.minutes, 60);
        expect(between.source, TravelSourceKind.fixed);
        expect(between.toKey, 'gym');
        expect(between.endAt.isAtSameMomentAs(g.startAt), isTrue);
        expect(
          between.startAt.isBefore(rep.endAt),
          isFalse,
          reason: 'the trip starts after the report ends',
        );

        final again = await service.plan(now: now);
        expect(again.travelChanges.added, isEmpty);
        expect(again.travelChanges.removed, isEmpty);
        expect(again.travelChanges.unchanged, hasLength(2));
      },
    );

    test('a trip with a none rule reserves nothing', () async {
      final (office, gym) = await officeAndGym();
      for (final pair in [(office, gym), (gym, office)]) {
        await travel.putCache(
          TravelRepository.cacheKey(pair.$1, pair.$2, 0, travelBucket),
          'osm',
          190,
          now: before,
        );
        await travel.setRule(pair.$1, pair.$2, 0, TravelPolicyKind.none);
      }
      await tasks.add(
        '(A) Report @work dur:2h due:2026-12-21 id:rep',
        now: before,
      );
      await tasks.add(
        '(B) Gym @health loc:gym dur:1h due:2026-12-21 id:gym',
        now: before,
      );
      final p = await service.plan(now: before);
      expect(p.blocked, isFalse);
      expect(
        p.travel.where((t) => t.fromKey == 'rep' || t.fromKey == 'gym'),
        isEmpty,
      );
    });

    test('an event with an unknown location needs no travel', () async {
      await events.upsertAll([
        EventInput(
          id: 'e',
          calendarId: 'c',
          startAt: at(21, 9),
          endAt: at(21, 10),
          title: 'Call',
          location: 'Zoom',
        ),
      ], now: before);
      await tasks.add('Gym @health dur:25m due:2026-12-21 id:gym', now: before);
      final p = await service.plan(now: before);
      expect(
        p.travel.where(
          (t) => t.fromKey.startsWith('event@') || t.toKey.startsWith('event@'),
        ),
        isEmpty,
      );
    });
  });

  group('choosing the scheduler', () {
    String zeroWeights() {
      final n = featureNames.length;
      return LinearScorer(
        weights: List.filled(n, 0.0),
        mean: List.filled(n, 0.0),
        std: List.filled(n, 1.0),
      ).toJson();
    }

    test('algorithm mode, or no weights, uses the earliest slot', () async {
      expect((await service.plan(now: before)).chooser, ChooserUsed.algorithm);
      await useSettings(base().copyWith(mode: SchedulerMode.algorithm));
      final s = PlanningService(
        db,
        zone: const FixedOffsetZone(Duration.zero),
        shippedWeightsJson: zeroWeights(),
      );
      expect((await s.plan(now: before)).chooser, ChooserUsed.algorithm);
    });

    test(
      'decision model mode uses shipped weights, then the learned ones',
      () async {
        final s = PlanningService(
          db,
          zone: const FixedOffsetZone(Duration.zero),
          shippedWeightsJson: zeroWeights(),
        );
        expect((await s.plan(now: before)).chooser, ChooserUsed.model);
        await ScorerRepository(db)
            .saveWeights('not json', decisionsSeen: 1, now: before);
        expect(
          (await s.plan(now: before)).chooser,
          ChooserUsed.algorithm,
          reason: 'unreadable weights fall back safely',
        );
        await ScorerRepository(db)
            .saveWeights(zeroWeights(), decisionsSeen: 5, now: before);
        expect((await s.plan(now: before)).chooser, ChooserUsed.model);
      },
    );

    test('rejecting most proposals switches back to the algorithm', () async {
      final s = PlanningService(
        db,
        zone: const FixedOffsetZone(Duration.zero),
        shippedWeightsJson: zeroWeights(),
      );
      final d = DecisionsRepository(db);
      for (var i = 0; i < 10; i++) {
        await d.log(
          proposalId: 'p$i',
          candidates: [
            [1.0],
          ],
          accepted: i < 3,
          mode: 'model',
          now: before.add(Duration(minutes: i)),
        );
      }
      expect(
        (await s.plan(now: before)).chooser,
        ChooserUsed.algorithmAfterRejections,
      );
      for (var i = 10; i < 20; i++) {
        await d.log(
          proposalId: 'p$i',
          candidates: [
            [1.0],
          ],
          accepted: true,
          mode: 'model',
          now: before.add(Duration(minutes: i)),
        );
      }
      expect((await s.plan(now: before)).chooser, ChooserUsed.model);
      await useSettings(base().copyWith(switchBackOnRejection: false));
      for (var i = 20; i < 40; i++) {
        await d.log(
          proposalId: 'p$i',
          candidates: [
            [1.0],
          ],
          accepted: false,
          mode: 'model',
          now: before.add(Duration(minutes: i)),
        );
      }
      expect(
        (await s.plan(now: before)).chooser,
        ChooserUsed.model,
        reason: 'the switch is off',
      );
    });
  });

  group('what is left out, and why', () {
    test('tasks without a duration, done tasks and other weeks', () async {
      await tasks.add('No duration id:nodur', now: before);
      await tasks.add('x 2026-12-20 Done dur:1h id:done', now: before);
      await tasks.add('Next week dur:1h id:next', now: before);
      await placements.apply(
        [
          PlacementInput(
            taskId: 'next',
            chunkIdx: 0,
            chunkCount: 1,
            startAt: at(29, 9),
            endAt: at(29, 10),
            slots: 2,
          ),
        ],
        replacing: ['next'],
      );
      await tasks.add('Odd place loc:"12 Elm St" dur:25m id:odd', now: before);
      final p = await service.plan(now: before);
      expect(
        p.problems.firstWhere((x) => x.taskId == 'nodur').blocking,
        isTrue,
      );
      expect(p.problems.firstWhere((x) => x.taskId == 'odd').blocking, isFalse);
      expect(p.outsideWeek, ['next']);
      expect(p.changes.map((c) => c.taskId), ['odd']);
    });

    test('a longer duration replaces the old placement', () async {
      await tasks.add('Write dur:1h id:w', now: before);
      await service.apply(await service.plan(now: before));
      await tasks.update('w', 'Write dur:3h');
      final p = await service.plan(now: before);
      expect(p.changes.single.kind, ChangeKind.placed);
      await service.apply(p);
      final rows = await placements.forTask('w');
      expect(rows.fold<int>(0, (a, r) => a + r.slots), 8);
    });
  });

  group('time', () {
    test('the week starts on the day the settings name', () async {
      final now = at(23, 12);
      final s = base();
      expect(service.weekStartFor(now, s), const LocalDate(2026, 12, 21));
      expect(
        service.weekStartFor(now, s.copyWith(weekStart: 'sunday')),
        const LocalDate(2026, 12, 20),
      );
      expect(
        service.weekStartFor(now, s.copyWith(weekStart: 'saturday')),
        const LocalDate(2026, 12, 19),
      );
      expect(
        service.weekStartFor(at(20, 12), s.copyWith(weekStart: 'sunday')),
        const LocalDate(2026, 12, 20),
      );
    });

    test('wall-clock times follow the time zone', () async {
      final india = PlanningService(
        db,
        zone: const FixedOffsetZone(Duration(hours: 5, minutes: 30)),
      );
      await tasks.add('Call dur:25m id:call', now: before);
      final p = await india.plan(now: DateTime.utc(2026, 12, 20, 18, 30));
      expect(
        p.changes.single.after.single.start,
        DateTime.utc(2026, 12, 21, 1, 30),
      );
      expect(p.grid.start, const LocalDate(2026, 12, 21));
    });

    test('grid conversions agree in both directions for every slot', () {
      for (final zone in [
        const FixedOffsetZone(Duration(hours: -8)),
        const FixedOffsetZone(Duration(hours: 5, minutes: 30)),
        const DeviceZone(),
      ]) {
        final g = WeekGrid(const LocalDate(2026, 12, 21), zone);
        for (var s = 0; s < nSlots; s++) {
          expect(g.slotOf(g.slotStart(s)), s, reason: '$zone slot $s');
          expect(g.ceilSlotOf(g.slotStart(s)), s);
          expect(
            g.ceilSlotOf(g.slotStart(s).add(const Duration(minutes: 1))),
            s + 1,
          );
        }
        expect(g.endUtc.difference(g.startUtc), const Duration(days: 7));
      }
    });
  });

  group('applying', () {
    test('a moved task keeps its calendar event id', () async {
      await tasks.add('Report dur:1h id:rep', now: before);
      await service.apply(await service.plan(now: before));
      final first = (await placements.forTask('rep')).single;
      await placements.setEventId(first.id, 'evt-1');
      await events.upsertAll([
        EventInput(
          id: 'm',
          calendarId: 'c',
          startAt: first.startAt,
          endAt: first.endAt,
          title: 'Clash',
        ),
      ], now: before);
      final p = await service.plan(now: before);
      expect(p.changes.single.kind, ChangeKind.moved);
      final r = await service.apply(p);
      expect(r.moved, 1);
      final now = (await placements.forTask('rep')).single;
      expect(now.eventId, 'evt-1');
      expect(now.startAt.isAtSameMomentAs(first.startAt), isFalse);
    });

    test('a task that cannot fit this week loses its placement and returns to the queue', () async {
      await tasks.add('Huge dur:200h id:huge', now: before);
      final p = await service.plan(now: before);
      expect(p.changes.single.kind, ChangeKind.pushed);
      await service.apply(p);
      expect((await tasks.queue()).map((t) => t.id), ['huge']);
    });
  });

  test('random busy weeks never break the hard rules', () async {
    final rng = Random(5);
    for (var round = 0; round < 6; round++) {
      final d = SequencerDatabase(
        NativeDatabase.memory(setup: SequencerDatabase.configure),
      );
      final repo = TasksRepository(d, random: Random(round));
      final s = PlanningService(
        d,
        zone: const FixedOffsetZone(Duration.zero),
        random: Random(round),
      );
      await SettingsRepository(d).save(base(), now: before);
      final ev = EventsRepository(d);
      await ev.upsertAll([
        for (var day = 21; day <= 25; day++)
          for (var k = 0; k < 1 + rng.nextInt(3); k++)
            EventInput(
              id: 'e$day$k',
              calendarId: 'c',
              startAt: at(day, 9 + rng.nextInt(7), rng.nextBool() ? 0 : 30),
              endAt: at(day, 17, 0),
              title: 'M$day$k',
              location: rng.nextBool() ? 'Office' : null,
            ),
      ], now: before);
      for (var i = 0; i < 18; i++) {
        final ctx = ['@work', '@health', '@deep', ''][rng.nextInt(4)];
        await repo.add(
          '(${'ABC'[rng.nextInt(3)]}) Task $i $ctx dur:${[25, 50, 90, 150][rng.nextInt(4)]}m id:t$i',
          now: before,
        );
      }
      final plan = await s.plan(now: before);
      await s.apply(plan);
      final rules = SlotRules(compileSlots(base().slots));
      final rows = await PlacementsRepository(d)
          .between(monday, monday.add(const Duration(days: 7)));
      for (final r in rows) {
        final slot = plan.grid.slotOf(r.startAt);
        for (var c = slot; c < slot + r.slots; c++) {
          expect(
            rules.cell(c).isHardBlocked,
            isFalse,
            reason: 'round $round ${r.taskId}',
          );
        }
        expect(r.startAt.isBefore(before), isFalse);
      }
      for (var i = 0; i < rows.length; i++) {
        for (var j = i + 1; j < rows.length; j++) {
          final overlap =
              rows[i].startAt.isBefore(rows[j].endAt) &&
              rows[j].startAt.isBefore(rows[i].endAt);
          expect(
            overlap,
            isFalse,
            reason: 'round $round ${rows[i].taskId} and ${rows[j].taskId}',
          );
        }
      }
      for (final e in await ev.between(
        monday,
        monday.add(const Duration(days: 7)),
      )) {
        for (final r in rows) {
          expect(
            r.startAt.isBefore(e.endAt) && e.startAt.isBefore(r.endAt),
            isFalse,
            reason: 'round $round ${r.taskId} overlaps ${e.id}',
          );
        }
      }
      await d.close();
    }
  });
}
