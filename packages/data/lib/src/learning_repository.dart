/// Storing scorer decisions, learned weights and sync tokens.
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import 'database.dart';

/// Accepted and total counts over a window of recent decisions.
class AcceptRate {
  const AcceptRate(this.accepted, this.total);

  final int accepted;
  final int total;

  double? get rate => total == 0 ? null : accepted / total;
}

class DecisionsRepository {
  DecisionsRepository(this._db);

  final SequencerDatabase _db;

  /// Records one choice. [candidates] are the feature rows with the slot the
  /// user ended up with first.
  Future<int> log({
    required String proposalId,
    String? taskId,
    required List<List<double>> candidates,
    required bool accepted,
    required String mode,
    required DateTime now,
  }) => _db
      .into(_db.decisions)
      .insert(
        DecisionsCompanion.insert(
          proposalId: proposalId,
          taskId: Value(taskId),
          candidatesJson: jsonEncode(candidates),
          accepted: accepted,
          mode: mode,
          createdAt: now.toUtc(),
        ),
      );

  /// The latest decisions, newest first.
  Future<List<DecisionRow>> recent(int limit) =>
      (_db.select(_db.decisions)
            ..orderBy([
              (d) => OrderingTerm.desc(d.createdAt),
              (d) => OrderingTerm.desc(d.id),
            ])
            ..limit(limit))
          .get();

  static List<List<double>> candidates(DecisionRow row) =>
      (jsonDecode(row.candidatesJson) as List)
          .map((r) => (r as List).map((e) => (e as num).toDouble()).toList())
          .toList();

  /// How many of the last [window] model decisions were accepted. A task that
  /// was split into several chunks in one proposal counts once. With [since]
  /// only decisions from that moment on are counted.
  Future<AcceptRate> acceptRate(int window, {DateTime? since}) async {
    if (window <= 0) return const AcceptRate(0, 0);
    final rows =
        await (_db.select(_db.decisions)
              ..where(
                (d) => since == null
                    ? d.mode.equals('model')
                    : d.mode.equals('model') &
                          d.createdAt.isBiggerThanValue(since.toUtc()),
              )
              ..orderBy([
                (d) => OrderingTerm.desc(d.createdAt),
                (d) => OrderingTerm.desc(d.id),
              ])
              ..limit(window * 40))
            .get();
    final groups = <String, bool>{};
    for (final r in rows) {
      groups.putIfAbsent('${r.proposalId}|${r.taskId}', () => r.accepted);
      if (groups.length >= window) break;
    }
    return AcceptRate(groups.values.where((a) => a).length, groups.length);
  }

  /// When the latest model decision was made, or null if there is none.
  Future<DateTime?> latestModelDecision() async =>
      (await (_db.select(_db.decisions)
                ..where((d) => d.mode.equals('model'))
                ..orderBy([(d) => OrderingTerm.desc(d.createdAt)])
                ..limit(1))
              .getSingleOrNull())
          ?.createdAt;

  Future<int> count() async => (await _db.select(_db.decisions).get()).length;
}

class ScorerRepository {
  ScorerRepository(this._db);

  final SequencerDatabase _db;

  /// The learned weights as the scorer's JSON, or null before any learning.
  Future<String?> loadWeights() async => (await (_db.select(
    _db.scorerStates,
  )..where((s) => s.id.equals(1))).getSingleOrNull())?.weightsJson;

  Future<int> decisionsSeen() async =>
      (await (_db.select(
        _db.scorerStates,
      )..where((s) => s.id.equals(1))).getSingleOrNull())?.decisionsSeen ??
      0;

  Future<void> saveWeights(
    String weightsJson, {
    required int decisionsSeen,
    required DateTime now,
  }) => _db
      .into(_db.scorerStates)
      .insertOnConflictUpdate(
        ScorerStatesCompanion.insert(
          id: const Value(1),
          weightsJson: weightsJson,
          decisionsSeen: Value(decisionsSeen),
          updatedAt: now.toUtc(),
        ),
      );

  /// Returns the scorer to its shipped weights.
  Future<void> reset() => _db.delete(_db.scorerStates).go();
}

class SyncStateRepository {
  SyncStateRepository(this._db);

  final SequencerDatabase _db;

  Future<SyncStateRow?> get(String calendarId) => (_db.select(
    _db.syncStates,
  )..where((s) => s.calendarId.equals(calendarId))).getSingleOrNull();

  Future<void> save(
    String calendarId, {
    String? syncToken,
    required DateTime now,
  }) => _db
      .into(_db.syncStates)
      .insertOnConflictUpdate(
        SyncStatesCompanion.insert(
          calendarId: calendarId,
          syncToken: Value(syncToken),
          lastSyncAt: Value(now.toUtc()),
        ),
      );

  /// Forgets the token so the next sync reads everything again.
  Future<void> clearToken(String calendarId) =>
      (_db.update(_db.syncStates)
            ..where((s) => s.calendarId.equals(calendarId)))
          .write(const SyncStatesCompanion(syncToken: Value(null)));
}

/// Times the user chose by hand, waiting to be learned from.
class UserMovesRepository {
  UserMovesRepository(this._db);

  final SequencerDatabase _db;

  Future<int> add({
    required String taskId,
    required int chunkIdx,
    DateTime? fromStart,
    required DateTime toStart,
    required DateTime toEnd,
    required int slots,
    required String source,
    required DateTime now,
  }) => _db
      .into(_db.userMoves)
      .insert(
        UserMovesCompanion.insert(
          taskId: taskId,
          chunkIdx: chunkIdx,
          fromStart: Value(fromStart?.toUtc()),
          toStart: toStart.toUtc(),
          toEnd: toEnd.toUtc(),
          slots: slots,
          source: source,
          createdAt: now.toUtc(),
        ),
      );

  /// Moves not yet learned from, oldest first.
  Future<List<UserMoveRow>> pending() =>
      (_db.select(_db.userMoves)
            ..where((m) => m.learnedAt.isNull())
            ..orderBy([
              (m) => OrderingTerm.asc(m.createdAt),
              (m) => OrderingTerm.asc(m.id),
            ]))
          .get();

  Future<void> markLearned(int id, DateTime now) =>
      (_db.update(_db.userMoves)..where((m) => m.id.equals(id))).write(
        UserMovesCompanion(learnedAt: Value(now.toUtc())),
      );

  Future<int> count() async => (await _db.select(_db.userMoves).get()).length;
}

/// The questions asked, so they stay occasional.
class FeedbackAsksRepository {
  FeedbackAsksRepository(this._db);

  final SequencerDatabase _db;

  Future<int> add(String taskId, DateTime now) => _db
      .into(_db.feedbackAsks)
      .insert(
        FeedbackAsksCompanion.insert(taskId: taskId, askedAt: now.toUtc()),
      );

  Future<void> answer(int id, {required bool picked, required DateTime now}) =>
      (_db.update(_db.feedbackAsks)..where((a) => a.id.equals(id))).write(
        FeedbackAsksCompanion(
          answeredAt: Value(now.toUtc()),
          picked: Value(picked),
        ),
      );

  /// How many questions were asked since [since].
  Future<int> countSince(DateTime since) async => (await (_db.select(
    _db.feedbackAsks,
  )..where((a) => a.askedAt.isBiggerOrEqualValue(since.toUtc()))).get()).length;

  Future<FeedbackAskRow?> latest() =>
      (_db.select(_db.feedbackAsks)
            ..orderBy([
              (a) => OrderingTerm.desc(a.askedAt),
              (a) => OrderingTerm.desc(a.id),
            ])
            ..limit(1))
          .getSingleOrNull();
}

/// Small facts about this device that are not settings.
class AppStateRepository {
  AppStateRepository(this._db);

  final SequencerDatabase _db;

  Future<String?> get(String key) async => (await (_db.select(
    _db.appState,
  )..where((s) => s.key.equals(key))).getSingleOrNull())?.value;

  Future<void> set(String key, String value) => _db
      .into(_db.appState)
      .insertOnConflictUpdate(AppStateCompanion.insert(key: key, value: value));

  Future<DateTime?> getTime(String key) async {
    final v = await get(key);
    return v == null ? null : DateTime.tryParse(v)?.toUtc();
  }

  Future<void> setTime(String key, DateTime t) =>
      set(key, t.toUtc().toIso8601String());

  Future<void> remove(String key) =>
      (_db.delete(_db.appState)..where((s) => s.key.equals(key))).go();
}
