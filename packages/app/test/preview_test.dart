import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:sequencer_app/sequencer_app.dart';
import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';
import 'package:test/test.dart';

import 'sqlite_setup.dart';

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
  late DecisionsRepository decisions;
  late ScorerRepository scorerRepo;
  late PlanningService service;
  late LearningService learning;
  final now = at(21, 6);

  final n = featureNames.length;
  final shipped = LinearScorer(
    weights: List.filled(n, 0.0),
    mean: List.filled(n, 0.0),
    std: List.filled(n, 1.0),
  ).toJson();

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

  Future<PreviewSession> preview() =>
      PreviewSession.start(service, learning, now: now);

  Future<List<DecisionRow>> allDecisions() => db.select(db.decisions).get();

  setUp(() async {
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    tasks = TasksRepository(db, random: Random(1));
    placements = PlacementsRepository(db);
    events = EventsRepository(db);
    settingsRepo = SettingsRepository(db);
    decisions = DecisionsRepository(db);
    scorerRepo = ScorerRepository(db);
    service = PlanningService(
      db,
      zone: const FixedOffsetZone(Duration.zero),
      shippedWeightsJson: shipped,
      random: Random(2),
    );
    learning = LearningService(
      db,
      shippedWeightsJson: shipped,
      random: Random(3),
    );
    await settingsRepo.save(base(), now: now);
  });

  tearDown(() => db.close());

  group('ticking and unticking', () {
    test('every change starts ticked, and the model made the plan', () async {
      await tasks.add('(A) One dur:1h id:one', now: now);
      await tasks.add('(B) Two dur:1h id:two', now: now);
      final s = await preview();
      expect(s.plan.chooser, ChooserUsed.model);
      expect(s.changes.map((c) => c.taskId).toSet(), {'one', 'two'});
      expect(s.changes.every((c) => s.isTicked(c.taskId)), isTrue);
      expect(s.needsRevision, isFalse);
      expect(s.plan.proposal.choices.keys.toSet(), {'one', 'two'});
    });

    test(
      'an unticked new task stays in the queue, and the rest is applied',
      () async {
        await tasks.add('(A) One dur:1h id:one', now: now);
        await tasks.add('(B) Two dur:1h id:two', now: now);
        final s = await preview();
        s.setTicked('two', false);
        expect(s.needsRevision, isTrue);
        await s.revise();
        expect(s.changes.map((c) => c.taskId), ['one']);
        final r = await s.apply();
        expect(r.applied.placed, 1);
        expect(await placements.forTask('two'), isEmpty);
        expect((await tasks.queue()).map((t) => t.id), ['two']);
      },
    );

    test('apply plans again by itself when the ticks changed', () async {
      await tasks.add('One dur:1h id:one', now: now);
      await tasks.add('Two dur:1h id:two', now: now);
      final s = await preview();
      s.setTicked('one', false);
      final r = await s.apply();
      expect(r.applied.placed, 1);
      expect(await placements.forTask('one'), isEmpty);
    });

    test('ticking a change back restores the original plan', () async {
      await tasks.add('One dur:1h id:one', now: now);
      await tasks.add('Two dur:1h id:two', now: now);
      final s = await preview();
      final first = s.changes.map((c) => '${c.taskId}${c.after}').toList();
      s.setTicked('two', false);
      await s.revise();
      expect(s.changes, hasLength(1));
      s.setTicked('two', true);
      await s.revise();
      expect(s.changes.map((c) => '${c.taskId}${c.after}').toList(), first);
    });

    test(
      'declining the task that displaced another leaves the other where it was',
      () async {
        for (var i = 0; i < 15; i++) {
          await tasks.add(
            '(C) Low $i dur:50m due:2026-12-21 id:low$i',
            now: now,
          );
        }
        await service.apply(await service.plan(now: now));
        await tasks.add(
          '(A) Urgent dur:100m due:2026-12-21 id:urgent',
          now: now,
        );
        final s = await preview();
        expect(s.changes.any((c) => c.taskId == 'urgent'), isTrue);
        expect(s.changes.where((c) => c.kind == ChangeKind.moved), isNotEmpty);
        s.setTicked('urgent', false);
        await s.revise();
        expect(s.changes, isEmpty, reason: 'nothing is displaced any more');
      },
    );

    test('declining a move keeps the task where it is', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await service.apply(await service.plan(now: now));
      final old = (await placements.forTask('rep')).single;
      await events.upsertAll([
        EventInput(
          id: 'm',
          calendarId: 'c',
          startAt: old.startAt,
          endAt: old.endAt,
          title: 'Clash',
        ),
      ], now: now);
      final s = await preview();
      expect(s.changes.single.kind, ChangeKind.moved);
      s.setTicked('rep', false);
      await s.revise();
      expect(s.changes, isEmpty);
      final r = await s.apply();
      expect(r.applied.moved, 0);
      expect(
        (await placements.forTask('rep')).single.startAt
            .isAtSameMomentAs(old.startAt),
        isTrue,
      );
    });

    test('a finished preview cannot be used again', () async {
      await tasks.add('One dur:1h id:one', now: now);
      final s = await preview();
      await s.apply();
      await expectLater(s.apply(), throwsStateError);
      expect(() => s.setTicked('one', false), throwsStateError);
      await expectLater(s.discard(), throwsStateError);
    });
  });

  group('feedback and learning', () {
    test(
      'accepting logs the choices as accepted and teaches the scorer',
      () async {
        await tasks.add('(A) One dur:1h id:one', now: now);
        final s = await preview();
        final event = s.original.proposal.choices['one']!.single;
        final r = await s.apply();
        expect(
          (
            r.learned.logged,
            r.learned.accepted,
            r.learned.rejected,
            r.learned.learned,
          ),
          (1, 1, 0, 1),
        );

        final rows = await allDecisions();
        expect(rows.single.accepted, isTrue);
        expect(rows.single.mode, 'model');
        expect(rows.single.taskId, 'one');
        expect(rows.single.proposalId, s.original.proposalId);
        final logged = DecisionsRepository.candidates(rows.single);
        expect(
          logged.first,
          event.rows[event.chosen],
          reason: 'the slot taken comes first',
        );
        expect(logged.length, lessThanOrEqualTo(24));

        final stored = LinearScorer.fromJson((await scorerRepo.loadWeights())!);
        expect(await scorerRepo.decisionsSeen(), 1);
        final before = LinearScorer.fromJson(shipped).probs(logged)[0];
        final after = stored.probs(logged)[0];
        expect(
          after,
          greaterThan(before),
          reason: 'the accepted slot became more likely',
        );
      },
    );

    test(
      'learning can be switched off, and decisions are still logged',
      () async {
        await settingsRepo.save(base().copyWith(learn: false), now: now);
        await tasks.add('One dur:1h id:one', now: now);
        final r = await (await preview()).apply();
        expect(r.learned.logged, 1);
        expect(r.learned.learned, 0);
        expect(await scorerRepo.loadWeights(), isNull);
      },
    );

    test(
      'unticked tasks are logged as rejected and do not teach the scorer',
      () async {
        await tasks.add('(A) One dur:1h id:one', now: now);
        await tasks.add('(B) Two dur:1h id:two', now: now);
        final s = await preview();
        s.setTicked('two', false);
        final r = await s.apply();
        expect(
          (r.learned.accepted, r.learned.rejected, r.learned.learned),
          (1, 1, 1),
        );
        final byTask = {
          for (final d in await allDecisions()) d.taskId: d.accepted,
        };
        expect(byTask, {'one': true, 'two': false});
        expect(await scorerRepo.decisionsSeen(), 1);
      },
    );

    test('a choice that changed only because of someone elses untick is not counted', () async {
      for (var i = 0; i < 15; i++) {
        await tasks.add('(C) Low $i dur:50m due:2026-12-21 id:low$i', now: now);
      }
      await service.apply(await service.plan(now: now));
      await tasks.add('(A) Urgent dur:100m due:2026-12-21 id:urgent', now: now);
      final s = await preview();
      final moved = s.changes
          .where((c) => c.kind == ChangeKind.moved)
          .map((c) => c.taskId)
          .toSet();
      expect(moved, isNotEmpty);
      s.setTicked('urgent', false);
      await s.apply();
      final byTask = {
        for (final d in await allDecisions()) d.taskId: d.accepted,
      };
      expect(byTask['urgent'], isFalse);
      for (final id in moved) {
        expect(
          byTask.containsKey(id),
          isFalse,
          reason: '$id was only displaced by the declined task',
        );
      }
    });

    test('discarding rejects everything and writes nothing', () async {
      await tasks.add('One dur:1h id:one', now: now);
      await tasks.add('Two dur:1h id:two', now: now);
      final r = (await (await preview()).discard()).learned;
      expect((r.logged, r.accepted, r.rejected, r.learned), (2, 0, 2, 0));
      expect((await allDecisions()).every((d) => !d.accepted), isTrue);
      expect(await placements.onCalendar(), isEmpty);
      expect(await scorerRepo.loadWeights(), isNull);
    });

    test(
      'rejecting most previews switches the next plan back to the algorithm',
      () async {
        await tasks.add('One dur:1h id:one', now: now);
        for (var i = 0; i < 10; i++) {
          await (await preview()).discard();
        }
        expect(
          (await service.plan(now: now)).chooser,
          ChooserUsed.algorithmAfterRejections,
        );
        for (var i = 0; i < 4; i++) {
          final s = await preview();
          expect(s.plan.chooser, ChooserUsed.algorithmAfterRejections);
          await s.discard();
        }
        await settingsRepo.save(
          base().copyWith(switchBackOnRejection: false),
          now: now,
        );
        expect((await service.plan(now: now)).chooser, ChooserUsed.model);
      },
    );

    test('accepting enough previews keeps the model in use', () async {
      for (var i = 0; i < 12; i++) {
        await tasks.add('Task $i dur:25m id:t$i', now: now);
        await (await preview()).apply();
      }
      expect((await decisions.acceptRate(10)).rate, 1.0);
      expect((await service.plan(now: now)).chooser, ChooserUsed.model);
    });

    test('the algorithm is logged as such and teaches nothing', () async {
      await settingsRepo.save(
        base().copyWith(mode: SchedulerMode.algorithm),
        now: now,
      );
      await tasks.add('One dur:1h id:one', now: now);
      final r = await (await preview()).apply();
      expect(r.learned.learned, 0);
      expect((await allDecisions()).single.mode, 'algorithm');
      expect(await scorerRepo.loadWeights(), isNull);
      expect(
        (await decisions.acceptRate(10)).total,
        0,
        reason: 'the gate counts model decisions only',
      );
    });

    test(
      'a split task is logged per chunk but counts once for the gate',
      () async {
        await tasks.add('Huge dur:20h id:huge', now: now);
        final s = await preview();
        expect(s.plan.proposal.choices['huge']!.length, greaterThan(1));
        await s.apply();
        final rows = await allDecisions();
        expect(rows.length, greaterThan(1));
        expect((await decisions.acceptRate(10)).total, 1);
      },
    );

    test('learning stays near the shipped weights', () async {
      for (var i = 0; i < 40; i++) {
        await tasks.add('Task $i dur:25m id:t$i', now: now);
        await (await preview()).apply();
      }
      final learned = LinearScorer.fromJson((await scorerRepo.loadWeights())!);
      final start = LinearScorer.fromJson(shipped);
      var far = 0.0;
      for (var j = 0; j < n; j++) {
        far = max(far, (learned.weights[j] - start.weights[j]).abs());
      }
      expect(far, greaterThan(0));
      expect(far, lessThan(5));
      expect(jsonDecode(learned.toJson())['features'], featureNames);
    });
  });

  group('long trips', () {
    test(
      'a preview waiting on a long trip cannot be applied until it is answered',
      () async {
        final places = PlacesRepository(db);
        final office = (await places.byName('Office'))!.id;
        final gym = (await places.byName('Gym'))!.id;
        for (final p in [(office, gym), (gym, office)]) {
          await TravelRepository(db).putCache(
            TravelRepository.cacheKey(p.$1, p.$2, 0, travelBucket),
            'osm',
            190,
            now: now,
          );
        }
        await tasks.add(
          '(A) Report @work dur:2h due:2026-12-21 id:rep',
          now: now,
        );
        await tasks.add(
          '(B) Gym @health loc:gym dur:1h due:2026-12-21 id:gym',
          now: now,
        );
        final s = await preview();
        expect(s.plan.blocked, isTrue);
        await expectLater(s.apply(), throwsA(isA<PlanBlockedException>()));
        expect(await placements.onCalendar(), isEmpty);

        for (final key in s.plan.pendingTravel.toList()) {
          await s.answerTravel(key, TravelPolicy.fixed, fixedMinutes: 45);
        }
        expect(s.plan.blocked, isFalse);
        final r = await s.apply();
        expect(r.applied.placed, 2);
        expect(
          r.applied.travelAdded,
          2,
          reason: 'from home to the first item, and between the two',
        );
      },
    );
  });
}
