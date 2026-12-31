/// Learning from times the user chose, and asking about rejections.
library;

import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'learning_service.dart';
import 'plan_types.dart';
import 'planner.dart';
import 'planning_service.dart';

/// How often and how the app asks which time the user would have preferred.
class FeedbackPolicy {
  const FeedbackPolicy({
    this.probability = 0.5,
    this.minGap = const Duration(hours: 12),
    this.alternatives = 3,
    this.separationSlots = 6,
    this.editRate = 0.1,
    this.answerRate = 0.1,
  });

  /// The chance of asking, once a rejection is eligible.
  final double probability;

  /// The least time between two questions.
  final Duration minGap;

  /// How many other times to offer.
  final int alternatives;

  /// Offered times are at least this many slots apart from each other and
  /// from the rejected one, so the choice is between different things.
  final int separationSlots;

  /// The learning step for a time the user dragged to by hand.
  final double editRate;

  /// The learning step for a time the user picked when asked.
  final double answerRate;
}

/// One alternative offered in a question.
class FeedbackOption {
  const FeedbackOption(this.chunk, this.rowIndex);

  final PlannedChunk chunk;

  /// Index of this alternative's row in [FeedbackPrompt.rows].
  final int rowIndex;
}

/// A question to put to the user after they rejected a choice.
class FeedbackPrompt {
  const FeedbackPrompt({
    required this.askId,
    required this.proposalId,
    required this.taskId,
    required this.taskText,
    required this.rejected,
    required this.options,
    required this.rows,
  });

  final int askId;
  final String proposalId;
  final String taskId;
  final String taskText;

  /// The time the user turned down.
  final PlannedChunk rejected;
  final List<FeedbackOption> options;
  final List<List<double>> rows;
}

/// Turns the user's own choices into learning, and asks for them sometimes.
class FeedbackService {
  FeedbackService(
    SequencerDatabase db,
    this._planning,
    this._learning, {
    this.policy = const FeedbackPolicy(),
    Random? random,
  }) : _random = random ?? Random.secure(),
       _moves = UserMovesRepository(db),
       _asks = FeedbackAsksRepository(db),
       _tasks = TasksRepository(db);

  final PlanningService _planning;
  final LearningService _learning;
  final FeedbackPolicy policy;
  final Random _random;
  final UserMovesRepository _moves;
  final FeedbackAsksRepository _asks;
  final TasksRepository _tasks;

  /// Learns from every time the user chose by hand that has not been used
  /// yet: blocks dragged to a new time in the calendar, and events written as
  /// tasks. Each is shown to the scorer among everything the task could have
  /// had that week, with the time the user took first.
  Future<LearnReport> learnFromEdits({required DateTime now}) async {
    final settings = (await _planning.loadSettings()).settings;
    final inputs = <LocalDate, PlanInput>{};
    var logged = 0, learned = 0;
    for (final m in await _moves.pending()) {
      final task = await _tasks.get(m.taskId);
      if (task == null || task.row.status != TaskStatus.open) {
        await _moves.markLearned(m.id, now);
        continue;
      }
      final week = _planning.weekStartFor(m.toStart, settings);
      final input = inputs[week] ??= await _planning.buildInput(
        now: now,
        weekStart: week,
      );
      final found = editCandidates(
        input,
        taskId: m.taskId,
        chunkIdx: m.chunkIdx,
        chosenSlot: input.grid.slotOf(m.toStart),
        slots: m.slots,
      );
      if (found != null) {
        final did = await _learning.recordPreference(
          proposalId: 'move${m.id}',
          taskId: m.taskId,
          mode: m.source,
          rows: found.rows,
          chosen: found.chosen,
          learn: settings.learn,
          now: now,
          rate: policy.editRate,
        );
        logged++;
        if (did) learned++;
      }
      await _moves.markLearned(m.id, now);
    }
    return LearnReport(
      logged: logged,
      accepted: logged,
      rejected: 0,
      learned: learned,
    );
  }

  /// Maybe asks which time the user would have preferred.
  ///
  /// Only after a rejection, only when the app is using the model, only if
  /// the settings allow it, at most [Settings.maxQuestionsPerWeek] a week
  /// and not twice within [FeedbackPolicy.minGap], and then only by chance.
  /// The question is about the choice the model was least sure of.
  Future<FeedbackPrompt?> maybeAsk({
    required PlanResult plan,
    required Iterable<String> rejectedTaskIds,
    required DateTime now,
  }) async {
    final settings = (await _planning.loadSettings()).settings;
    if (!settings.askFeedback || settings.maxQuestionsPerWeek == 0) return null;
    if (plan.chooser == ChooserUsed.algorithm) return null;
    if (await _asks.countSince(now.subtract(const Duration(days: 7))) >=
        settings.maxQuestionsPerWeek) {
      return null;
    }
    final last = await _asks.latest();
    if (last != null && now.difference(last.askedAt) < policy.minGap) {
      return null;
    }

    ChoiceEvent? pick;
    for (final id in rejectedTaskIds) {
      for (final e in plan.proposal.choices[id] ?? const <ChoiceEvent>[]) {
        if (e.rows.length < 3) continue;
        if (pick == null || (e.confidence ?? 1.0) < (pick.confidence ?? 1.0)) {
          pick = e;
        }
      }
    }
    if (pick == null || _random.nextDouble() >= policy.probability) return null;

    final scorer = await _learning.currentScorer();
    final scores = scorer == null
        ? [for (var i = 0; i < pick.rows.length; i++) -i.toDouble()]
        : scorer.probs(pick.rows);
    final rejectedSlot = pick.starts[pick.chosen];
    final order = [
      for (var i = 0; i < pick.rows.length; i++)
        if (i != pick.chosen) i,
    ]..sort((a, b) => scores[b].compareTo(scores[a]));
    final chosen = <int>[];
    for (final i in order) {
      final slot = pick.starts[i];
      final apart =
          (rejectedSlot - slot).abs() >= policy.separationSlots &&
          chosen.every(
            (j) => (pick!.starts[j] - slot).abs() >= policy.separationSlots,
          );
      if (apart) chosen.add(i);
      if (chosen.length == policy.alternatives) break;
    }
    if (chosen.length < 2) return null;

    final task = await _tasks.get(pick.itemId);
    final grid = plan.grid;
    PlannedChunk at(int slot) => PlannedChunk(
      grid.slotStart(slot),
      grid.slotStart(slot + pick!.chunk.slots),
      pick.chunk.slots,
    );
    return FeedbackPrompt(
      askId: await _asks.add(pick.itemId, now),
      proposalId: plan.proposalId,
      taskId: pick.itemId,
      taskText: task?.todo.text ?? pick.itemId,
      rejected: at(rejectedSlot),
      options: [for (final i in chosen) FeedbackOption(at(pick.starts[i]), i)],
      rows: pick.rows,
    );
  }

  /// Records the answer. Picking an offered time teaches the scorer that it
  /// was better than the one rejected and than every other candidate.
  /// Declining, with null, teaches nothing and costs nothing.
  Future<bool> answer(
    FeedbackPrompt prompt,
    FeedbackOption? picked, {
    required DateTime now,
  }) async {
    if (picked == null) {
      await _asks.answer(prompt.askId, picked: false, now: now);
      return false;
    }
    final settings = (await _planning.loadSettings()).settings;
    final learned = await _learning.recordPreference(
      proposalId: prompt.proposalId,
      taskId: prompt.taskId,
      mode: 'feedback',
      rows: prompt.rows,
      chosen: picked.rowIndex,
      learn: settings.learn,
      now: now,
      rate: policy.answerRate,
    );
    await _asks.answer(prompt.askId, picked: true, now: now);
    return learned;
  }
}
