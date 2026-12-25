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
  late SettingsRepository settingsRepo;
  late ScorerRepository scorerRepo;
  late UserMovesRepository moves;
  late PlanningService service;
  late LearningService learning;
  late FeedbackService feedback;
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
    ],
  );

  FeedbackService makeFeedback(FeedbackPolicy policy) =>
      FeedbackService(db, service, learning, policy: policy, random: Random(4));

  Future<PreviewSession> preview() =>
      PreviewSession.start(service, learning, feedback: feedback, now: now);

  Future<List<DecisionRow>> decisionsOf(String mode) async =>
      (await db.select(db.decisions).get())
          .where((d) => d.mode == mode)
          .toList();

  /// What the sync does when a block is dragged to a new time.
  Future<void> userMovesBlock(
    String taskId,
    DateTime to, {
    String source = 'edit',
  }) async {
    final p = (await placements.forTask(taskId)).single;
    final end = to.add(p.endAt.difference(p.startAt));
    await placements.setTimes(p.id, to, end, p.slots, pinned: true);
    await moves.add(
      taskId: taskId,
      chunkIdx: 0,
      fromStart: p.startAt,
      toStart: to,
      toEnd: end,
      slots: p.slots,
      source: source,
      now: now,
    );
  }

  setUp(() async {
    db = SequencerDatabase(
      NativeDatabase.memory(setup: SequencerDatabase.configure),
    );
    tasks = TasksRepository(db, random: Random(1));
    placements = PlacementsRepository(db);
    settingsRepo = SettingsRepository(db);
    scorerRepo = ScorerRepository(db);
    moves = UserMovesRepository(db);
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
    feedback = makeFeedback(
      const FeedbackPolicy(probability: 1, minGap: Duration.zero),
    );
    await settingsRepo.save(base(), now: now);
  });

  tearDown(() => db.close());

  group('learning from times the user chose', () {
    test(
      'a block dragged elsewhere teaches the scorer, with the new time first',
      () async {
        await tasks.add('(A) Report dur:1h id:rep', now: now);
        await service.apply(await service.plan(now: now));
        await userMovesBlock('rep', at(23, 15));

        final r = await feedback.learnFromEdits(now: now);
        expect((r.logged, r.learned), (1, 1));
        final d = (await decisionsOf('edit')).single;
        expect(d.accepted, isTrue);
        expect(d.taskId, 'rep');
        expect(await moves.pending(), isEmpty);

        final rows = DecisionsRepository.candidates(d);
        expect(rows.length, 24);
        final learned = LinearScorer.fromJson(
          (await scorerRepo.loadWeights())!,
        );
        expect(
          learned.probs(rows)[0],
          greaterThan(LinearScorer.fromJson(shipped).probs(rows)[0]),
        );
        expect(await scorerRepo.decisionsSeen(), 1);

        expect(
          (await feedback.learnFromEdits(now: now)).logged,
          0,
          reason: 'each move is learned from once',
        );
      },
    );

    test('the candidates are what the task could have had, including the slot it left', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await service.apply(await service.plan(now: now));
      final original = (await placements.forTask('rep')).single;
      await userMovesBlock('rep', at(23, 15));
      final input = await service.buildInput(now: now);
      final c = editCandidates(
        input,
        taskId: 'rep',
        chunkIdx: 0,
        chosenSlot: input.grid.slotOf(at(23, 15)),
        slots: 3,
      )!;
      expect(c.starts[c.chosen], input.grid.slotOf(at(23, 15)));
      expect(
        c.starts,
        contains(input.grid.slotOf(original.startAt)),
        reason: 'the app had put it there',
      );
      expect(c.rows.length, c.starts.length);
      expect(c.starts.length, greaterThan(50));
    });

    test(
      'a time the rules would not have offered is still learned from',
      () async {
        await tasks.add('Report dur:1h id:rep', now: now);
        await service.apply(await service.plan(now: now));
        await userMovesBlock('rep', at(22, 3));
        final r = await feedback.learnFromEdits(now: now);
        expect(r.learned, 1);
      },
    );

    test('an event written as a task teaches too, labelled as such', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await service.apply(await service.plan(now: now));
      await userMovesBlock('rep', at(24, 10), source: 'adopt');
      await feedback.learnFromEdits(now: now);
      expect((await decisionsOf('adopt')).length, 1);
    });

    test('moves of finished or deleted tasks are skipped', () async {
      await tasks.add('Done dur:1h id:done', now: now);
      await tasks.add('Gone dur:1h id:gone', now: now);
      await service.apply(await service.plan(now: now));
      await userMovesBlock('done', at(23, 9));
      await userMovesBlock('gone', at(23, 12));
      await tasks.complete('done', now);
      await tasks.delete('gone');
      final r = await feedback.learnFromEdits(now: now);
      expect(r.logged, 0);
      expect(await moves.pending(), isEmpty);
      expect(await scorerRepo.loadWeights(), isNull);
    });

    test(
      'with learning off the move is logged but the scorer is untouched',
      () async {
        await settingsRepo.save(base().copyWith(learn: false), now: now);
        await tasks.add('Report dur:1h id:rep', now: now);
        await service.apply(await service.plan(now: now));
        await userMovesBlock('rep', at(23, 15));
        final r = await feedback.learnFromEdits(now: now);
        expect((r.logged, r.learned), (1, 0));
        expect(await scorerRepo.loadWeights(), isNull);
      },
    );

    test('edits never count towards the acceptance rate', () async {
      await tasks.add('Report dur:1h id:rep', now: now);
      await service.apply(await service.plan(now: now));
      await userMovesBlock('rep', at(23, 15));
      await feedback.learnFromEdits(now: now);
      expect((await DecisionsRepository(db).acceptRate(10)).total, 0);
    });

    test('a bigger step than accepting a proposal', () async {
      expect(const FeedbackPolicy().editRate, greaterThan(0.05));
      expect(const FeedbackPolicy().answerRate, greaterThan(0.05));
    });
  });

  group('asking after a rejection', () {
    Future<void> addTasks() async {
      await tasks.add('(A) One dur:1h id:one', now: now);
      await tasks.add('(B) Two dur:1h id:two', now: now);
    }

    test('sometimes, with other times to choose from', () async {
      await addTasks();
      final s = await preview();
      s.setTicked('two', false);
      final r = await s.apply();
      final p = r.prompt!;
      expect(p.taskId, 'two');
      expect(p.taskText, 'Two');
      expect(p.options.length, inInclusiveRange(2, 3));
      final all = [p.rejected, ...p.options.map((o) => o.chunk)];
      for (var i = 0; i < all.length; i++) {
        for (var j = i + 1; j < all.length; j++) {
          expect(
            all[i].start.difference(all[j].start).abs(),
            greaterThanOrEqualTo(const Duration(hours: 3)),
          );
        }
      }
      for (final o in p.options) {
        expect(o.rowIndex, inInclusiveRange(0, p.rows.length - 1));
        expect(o.chunk.slots, p.rejected.slots);
      }
      expect(
        await FeedbackAsksRepository(db)
            .countSince(now.subtract(const Duration(days: 1))),
        1,
      );
    });

    test('never when everything was accepted', () async {
      await addTasks();
      expect((await (await preview()).apply()).prompt, isNull);
    });

    test('discarding is a rejection too', () async {
      await addTasks();
      expect((await (await preview()).discard()).prompt, isNotNull);
    });

    test('not when it is off, not in algorithm mode, not by chance', () async {
      await addTasks();
      await settingsRepo.save(base().copyWith(askFeedback: false), now: now);
      expect((await (await preview()).discard()).prompt, isNull);
      await settingsRepo.save(
        base().copyWith(mode: SchedulerMode.algorithm),
        now: now,
      );
      expect((await (await preview()).discard()).prompt, isNull);
      await settingsRepo.save(base(), now: now);
      feedback = makeFeedback(
        const FeedbackPolicy(probability: 0, minGap: Duration.zero),
      );
      expect((await (await preview()).discard()).prompt, isNull);
      expect(await FeedbackAsksRepository(db).latest(), isNull);
    });

    test('at most the weekly limit, and not twice in a row too soon', () async {
      await settingsRepo.save(
        base().copyWith(maxQuestionsPerWeek: 2, switchBackOnRejection: false),
        now: now,
      );
      await addTasks();
      expect((await (await preview()).discard()).prompt, isNotNull);
      expect((await (await preview()).discard()).prompt, isNotNull);
      expect(
        (await (await preview()).discard()).prompt,
        isNull,
        reason: 'two already this week',
      );

      final later = at(29, 6);
      final s = await PreviewSession.start(
        service,
        learning,
        feedback: feedback,
        now: later,
      );
      expect((await s.discard()).prompt, isNotNull, reason: 'a new week');

      feedback = makeFeedback(
        const FeedbackPolicy(probability: 1, minGap: Duration(hours: 12)),
      );
      await settingsRepo.save(
        base().copyWith(maxQuestionsPerWeek: 10, switchBackOnRejection: false),
        now: now,
      );
      expect(
        (await (await PreviewSession.start(
          service,
          learning,
          feedback: feedback,
          now: later.add(const Duration(hours: 1)),
        )).discard()).prompt,
        isNull,
      );
      expect(
        (await (await PreviewSession.start(
          service,
          learning,
          feedback: feedback,
          now: later.add(const Duration(hours: 13)),
        )).discard()).prompt,
        isNotNull,
      );
    });

    test('a limit of zero never asks', () async {
      await settingsRepo.save(
        base().copyWith(maxQuestionsPerWeek: 0),
        now: now,
      );
      await addTasks();
      expect((await (await preview()).discard()).prompt, isNull);
    });

    test('picking an offered time teaches the scorer', () async {
      await addTasks();
      final s = await preview();
      s.setTicked('two', false);
      final p = (await s.apply()).prompt!;
      final picked = p.options.first;
      expect(await feedback.answer(p, picked, now: now), isTrue);

      final d = (await decisionsOf('feedback')).single;
      expect(d.accepted, isTrue);
      expect(d.taskId, 'two');
      final rows = DecisionsRepository.candidates(d);
      expect(rows.first, p.rows[picked.rowIndex]);
      final learned = LinearScorer.fromJson((await scorerRepo.loadWeights())!);
      expect(
        learned.probs(rows)[0],
        greaterThan(LinearScorer.fromJson(shipped).probs(rows)[0]),
      );
      final ask = (await db.select(db.feedbackAsks).get()).single;
      expect((ask.picked, ask.answeredAt != null), (true, true));
    });

    test('declining the question costs nothing', () async {
      await addTasks();
      final p = (await (await preview()).discard()).prompt!;
      expect(await feedback.answer(p, null, now: now), isFalse);
      expect(await decisionsOf('feedback'), isEmpty);
      expect(await scorerRepo.loadWeights(), isNull);
      expect((await db.select(db.feedbackAsks).get()).single.picked, isFalse);
    });

    test('feedback answers do not count towards the acceptance rate', () async {
      await addTasks();
      final p = (await (await preview()).discard()).prompt!;
      await feedback.answer(p, p.options.first, now: now);
      final rate = await DecisionsRepository(db).acceptRate(10);
      expect(
        rate.accepted,
        0,
        reason: 'only the discarded model choices are counted',
      );
      expect(rate.total, 2);
    });
  });
}
