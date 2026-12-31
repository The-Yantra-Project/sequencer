/// The reshuffle preview: tick or untick changes, plan again, apply.
library;

import 'package:sequencer_core/sequencer_core.dart';

import 'feedback_service.dart';
import 'learning_service.dart';
import 'plan_types.dart';
import 'planning_service.dart';

/// One preview of a proposed plan.
///
/// The user can untick a change. Unticking is not a patch on the proposal,
/// because the changes depend on each other: a task moved to make room for
/// another cannot stay moved if the other is declined. Instead the plan is
/// made again with the declined task left where it was (a task that already
/// had a time is kept there, a queued task stays queued). The result is
/// always one consistent plan.
///
/// What the user ticked and unticked is also feedback. When the plan is
/// applied, the choices of the first proposal that survive are logged as
/// accepted, those the user unticked as rejected, and the accepted ones
/// teach the scorer. Choices that only changed because of someone else's
/// untick are not counted either way.
class PreviewSession {
  PreviewSession._(
    this._service,
    this._learning,
    this._feedback,
    this.now,
    this._weekStart,
    this.original,
  ) : _current = original;

  final PlanningService _service;
  final LearningService _learning;
  final FeedbackService? _feedback;
  final DateTime now;
  final LocalDate _weekStart;

  /// The first proposal, whose choices are what gets recorded.
  final PlanResult original;
  PlanResult _current;
  final Set<String> _unticked = {};
  bool _dirty = false;
  bool _closed = false;

  /// Starts a preview of the week that contains [now].
  static Future<PreviewSession> start(
    PlanningService service,
    LearningService learning, {
    FeedbackService? feedback,
    required DateTime now,
    LocalDate? weekStart,
  }) async {
    final plan = await service.plan(now: now, weekStart: weekStart);
    return PreviewSession._(
      service,
      learning,
      feedback,
      now,
      plan.grid.start,
      plan,
    );
  }

  void _check() {
    if (_closed) throw StateError('This preview is finished');
  }

  /// The plan as it stands. After [setTicked] it is out of date until
  /// [revise] runs.
  PlanResult get plan => _current;

  /// True when the ticks changed since the plan was made.
  bool get needsRevision => _dirty;

  /// The changes to show, in the order planned.
  List<PlannedChange> get changes => _current.effective.toList();

  bool isTicked(String taskId) => !_unticked.contains(taskId);

  /// Ticks or unticks a change.
  void setTicked(String taskId, bool ticked) {
    _check();
    final changed = ticked ? _unticked.remove(taskId) : _unticked.add(taskId);
    if (changed) _dirty = true;
  }

  /// Plans again with the unticked tasks left alone.
  Future<PlanResult> revise() async {
    _check();
    final kept = <String>{};
    final excluded = <String>{};
    for (final id in _unticked) {
      final first = original.changes.where((c) => c.taskId == id).firstOrNull;
      (first != null && first.before.isNotEmpty ? kept : excluded).add(id);
    }
    _current = await _service.plan(
      now: now,
      weekStart: _weekStart,
      kept: kept,
      excluded: excluded,
    );
    _dirty = false;
    return _current;
  }

  /// Answers a long trip the plan was waiting on, and plans again.
  Future<PlanResult> answerTravel(
    TravelKey key,
    TravelPolicy policy, {
    int fixedMinutes = 0,
  }) async {
    _check();
    await _service.answerTravel(key, policy, fixedMinutes: fixedMinutes);
    return revise();
  }

  String get _mode =>
      original.chooser == ChooserUsed.model ? 'model' : 'algorithm';

  Map<String, ChoiceOutcome> _outcomes() {
    final out = <String, ChoiceOutcome>{};
    for (final id in original.proposal.choices.keys) {
      if (_unticked.contains(id)) {
        out[id] = ChoiceOutcome.rejected;
        continue;
      }
      final before = original.changes.firstWhere((c) => c.taskId == id).after;
      final now = _current.changes
          .where((c) => c.taskId == id)
          .firstOrNull
          ?.after;
      if (now != null && _sameChunks(before, now)) {
        out[id] = ChoiceOutcome.accepted;
      }
    }
    return out;
  }

  static bool _sameChunks(List<PlannedChunk> a, List<PlannedChunk> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Applies the ticked changes and records the feedback, together or not
  /// at all. Plans again first if the ticks changed. Throws
  /// [PlanBlockedException] while a long trip is unanswered.
  ///
  /// The result may carry a question for the user: after a rejection the app
  /// sometimes asks which time they would have preferred. Show it and pass
  /// the answer to [FeedbackService.answer], or ignore it.
  Future<({ApplyReport applied, LearnReport learned, FeedbackPrompt? prompt})>
  apply() async {
    _check();
    if (_dirty) await revise();
    if (_current.blocked) throw PlanBlockedException(_current.pendingTravel);
    final settings = (await _service.loadSettings()).settings;
    final outcomes = _outcomes();
    final result = await _service.atomically(() async {
      final applied = await _service.apply(_current);
      final learned = await _learning.record(
        proposalId: original.proposalId,
        mode: _mode,
        choices: original.proposal.choices,
        outcomes: outcomes,
        learn: settings.learn,
        now: now,
      );
      return (applied: applied, learned: learned);
    });
    _closed = true;
    final prompt = await _feedback?.maybeAsk(
      plan: original,
      rejectedTaskIds: [
        for (final o in outcomes.entries)
          if (o.value == ChoiceOutcome.rejected) o.key,
      ],
      now: now,
    );
    return (applied: result.applied, learned: result.learned, prompt: prompt);
  }

  /// Throws the proposal away. Every choice in it counts as rejected, and
  /// nothing is written to the plan.
  Future<({LearnReport learned, FeedbackPrompt? prompt})> discard() async {
    _check();
    final report = await _learning.record(
      proposalId: original.proposalId,
      mode: _mode,
      choices: original.proposal.choices,
      outcomes: {
        for (final id in original.proposal.choices.keys)
          id: ChoiceOutcome.rejected,
      },
      learn: false,
      now: now,
    );
    _closed = true;
    final prompt = await _feedback?.maybeAsk(
      plan: original,
      rejectedTaskIds: original.proposal.choices.keys,
      now: now,
    );
    return (learned: report, prompt: prompt);
  }
}
