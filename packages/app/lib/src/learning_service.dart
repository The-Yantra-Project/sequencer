/// Recording what the user accepts and rejects, and teaching the scorer.
library;

import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

enum ChoiceOutcome { accepted, rejected }

/// What recording an outcome did.
class LearnReport {
  const LearnReport({
    required this.logged,
    required this.accepted,
    required this.rejected,
    required this.learned,
  });

  final int logged;
  final int accepted;
  final int rejected;

  /// Gradient steps applied to the scorer.
  final int learned;
}

/// Logs the scorer's choices as decisions and learns from the accepted ones.
///
/// An accepted choice says the slot taken was right, so the scorer takes one
/// small step towards it. A rejected choice says only that it was wrong. It
/// does not say what would have been right, so it is logged for the
/// acceptance rate that can switch the app back to the algorithm, and the
/// scorer is not changed by it.
class LearningService {
  LearningService(
    SequencerDatabase db, {
    this.shippedWeightsJson,
    this.candidatesPerDecision = 24,
    Random? random,
  }) : _random = random ?? Random.secure(),
       _decisions = DecisionsRepository(db),
       _scorer = ScorerRepository(db);

  final DecisionsRepository _decisions;
  final ScorerRepository _scorer;
  final Random _random;

  /// The scorer weights that ship with the app. Learning stays near them.
  final String? shippedWeightsJson;

  /// How many candidates are kept per logged decision: the one taken and a
  /// random sample of the others.
  final int candidatesPerDecision;

  List<List<double>> _pack(ChoiceEvent e) {
    final others = [
      for (var i = 0; i < e.rows.length; i++)
        if (i != e.chosen) i,
    ]..shuffle(_random);
    return [
      e.rows[e.chosen],
      for (final i in others.take(candidatesPerDecision - 1)) e.rows[i],
    ];
  }

  /// Logs every choice of the tasks in [outcomes] and, for the model, learns
  /// from the accepted ones when [learn] is true. [mode] is `model` or
  /// `algorithm`.
  Future<LearnReport> record({
    required String proposalId,
    required String mode,
    required Map<String, List<ChoiceEvent>> choices,
    required Map<String, ChoiceOutcome> outcomes,
    required bool learn,
    required DateTime now,
  }) async {
    var logged = 0, accepted = 0, rejected = 0;
    final toLearn = <List<List<double>>>[];
    for (final o in outcomes.entries) {
      for (final e in choices[o.key] ?? const <ChoiceEvent>[]) {
        final packed = _pack(e);
        final ok = o.value == ChoiceOutcome.accepted;
        await _decisions.log(
          proposalId: proposalId,
          taskId: o.key,
          candidates: packed,
          accepted: ok,
          mode: mode,
          now: now,
        );
        logged++;
        ok ? accepted++ : rejected++;
        if (ok && mode == 'model' && learn) toLearn.add(packed);
      }
    }
    final learned = await _learnFrom(toLearn, now);
    return LearnReport(
      logged: logged,
      accepted: accepted,
      rejected: rejected,
      learned: learned,
    );
  }

  /// The scorer as it stands: the user's learned weights, or the shipped
  /// ones. Null when the app has none.
  Future<LinearScorer?> currentScorer() async {
    final json = await _scorer.loadWeights() ?? shippedWeightsJson;
    if (json == null) return null;
    try {
      return LinearScorer.fromJson(json);
    } on FormatException {
      return null;
    }
  }

  /// Logs a time the user chose and, when [learn] is on, teaches the scorer.
  ///
  /// [rows] are the feature rows of every candidate and [chosen] the one the
  /// user took. This is stronger than accepting a proposal, because the user
  /// picked the time rather than letting it pass, so the step is larger. Every
  /// other candidate, including the time the app had offered, is pushed down.
  /// [mode] says where it came from, for example `edit` or `feedback`. These
  /// never count towards the acceptance rate that switches the model off.
  Future<bool> recordPreference({
    required String proposalId,
    required String? taskId,
    required String mode,
    required List<List<double>> rows,
    required int chosen,
    required bool learn,
    required DateTime now,
    double rate = 0.1,
  }) async {
    final others = [
      for (var i = 0; i < rows.length; i++)
        if (i != chosen) i,
    ]..shuffle(_random);
    final packed = [
      rows[chosen],
      for (final i in others.take(candidatesPerDecision - 1)) rows[i],
    ];
    await _decisions.log(
      proposalId: proposalId,
      taskId: taskId,
      candidates: packed,
      accepted: true,
      mode: mode,
      now: now,
    );
    if (!learn) return false;
    return await _learnFrom([packed], now, rate: rate) > 0;
  }

  Future<int> _learnFrom(
    List<List<List<double>>> examples,
    DateTime now, {
    double rate = 0.05,
  }) async {
    if (examples.isEmpty) return 0;
    final stored = await _scorer.loadWeights();
    final json = stored ?? shippedWeightsJson;
    if (json == null) return 0;
    final LinearScorer scorer;
    try {
      scorer = LinearScorer.fromJson(json);
    } on FormatException {
      return 0;
    }
    final prior = shippedWeightsJson == null
        ? null
        : LinearScorer.fromJson(shippedWeightsJson!).weights;
    for (final rows in examples) {
      scorer.learn(rows, 0, prior: prior, lr: rate);
    }
    await _scorer.saveWeights(
      scorer.toJson(),
      decisionsSeen: await _scorer.decisionsSeen() + examples.length,
      now: now,
    );
    return examples.length;
  }
}
