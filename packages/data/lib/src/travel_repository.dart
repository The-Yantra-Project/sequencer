/// Storing travel rules, fetched times and travel blocks.
library;

import 'package:drift/drift.dart';

import 'database.dart';
import 'tables.dart';

/// A travel block to store.
class TravelBlockInput {
  const TravelBlockInput({
    required this.fromKey,
    required this.toKey,
    required this.startAt,
    required this.endAt,
    required this.mode,
    required this.minutes,
    required this.source,
    this.eventId,
  });

  final String fromKey;
  final String toKey;
  final DateTime startAt;
  final DateTime endAt;
  final int mode;
  final int minutes;
  final TravelSourceKind source;
  final String? eventId;
}

class TravelRepository {
  TravelRepository(this._db);

  final SequencerDatabase _db;

  /// The bucket used until times depend on the time of day.
  static const String bucket = 'any';

  /// The cache key for one trip. [bucket] groups departure times, for example
  /// `weekday-am`.
  static String cacheKey(int from, int to, int mode, String bucket) =>
      '$from>$to|$mode|$bucket';

  Future<List<TravelRuleRow>> rules() => _db.select(_db.travelRules).get();

  Future<void> setRule(
    int from,
    int to,
    int mode,
    TravelPolicyKind policy, {
    int fixedMinutes = 0,
  }) => _db
      .into(_db.travelRules)
      .insertOnConflictUpdate(
        TravelRulesCompanion.insert(
          fromPlace: from,
          toPlace: to,
          mode: mode,
          policy: policy,
          fixedMinutes: Value(fixedMinutes),
        ),
      );

  Future<void> clearRule(int from, int to, int mode) =>
      (_db.delete(_db.travelRules)..where(
            (r) =>
                r.fromPlace.equals(from) &
                r.toPlace.equals(to) &
                r.mode.equals(mode),
          ))
          .go();

  /// A fetched time younger than [maxAge], or null.
  Future<TravelCacheRow?> cached(
    String key, {
    required Duration maxAge,
    required DateTime now,
  }) =>
      (_db.select(_db.travelCache)..where(
            (c) =>
                c.key.equals(key) &
                c.fetchedAt.isBiggerOrEqualValue(now.toUtc().subtract(maxAge)),
          ))
          .getSingleOrNull();

  /// Every fetched time younger than [maxAge], by key.
  Future<Map<String, TravelCacheRow>> fresh({
    required Duration maxAge,
    required DateTime now,
  }) async {
    final rows =
        await (_db.select(_db.travelCache)..where(
              (c) => c.fetchedAt.isBiggerOrEqualValue(
                now.toUtc().subtract(maxAge),
              ),
            ))
            .get();
    return {for (final r in rows) r.key: r};
  }

  Future<void> putCache(
    String key,
    String provider,
    int minutes, {
    int? meters,
    required DateTime now,
  }) => _db
      .into(_db.travelCache)
      .insertOnConflictUpdate(
        TravelCacheCompanion.insert(
          key: key,
          provider: provider,
          minutes: minutes,
          meters: Value(meters),
          fetchedAt: now.toUtc(),
        ),
      );

  Future<TravelBlockRow?> blockByEventId(String eventId) => (_db.select(
    _db.travelBlocks,
  )..where((b) => b.eventId.equals(eventId))).getSingleOrNull();

  Future<void> setBlockEventId(int id, String? eventId) =>
      (_db.update(_db.travelBlocks)..where((b) => b.id.equals(id))).write(
        TravelBlocksCompanion(eventId: Value(eventId)),
      );

  Future<void> deleteBlock(int id) =>
      (_db.delete(_db.travelBlocks)..where((b) => b.id.equals(id))).go();

  Future<int> clearCache() => _db.delete(_db.travelCache).go();

  /// Forgets every fetched time to or from a place, as when it has moved.
  Future<int> clearCacheForPlace(int placeId) => (_db.delete(
    _db.travelCache,
  )..where((c) => c.key.like('$placeId>%') | c.key.like('%>$placeId|%'))).go();

  Future<List<TravelBlockRow>> blocks({(DateTime, DateTime)? within}) =>
      (_db.select(_db.travelBlocks)
            ..where(
              (b) => within == null
                  ? const Constant(true)
                  : b.startAt.isBiggerOrEqualValue(within.$1.toUtc()) &
                        b.startAt.isSmallerThanValue(within.$2.toUtc()),
            )
            ..orderBy([(b) => OrderingTerm.asc(b.startAt)]))
          .get();

  /// Replaces the stored blocks with [inputs], keeping the calendar event id
  /// of a block that is unchanged. With [within] only blocks that start in
  /// that range are replaced, so planning one week leaves other weeks alone.
  Future<void> replaceBlocks(
    Iterable<TravelBlockInput> inputs, {
    (DateTime, DateTime)? within,
  }) => _db.transaction(() async {
    final scope = within == null
        ? _db.select(_db.travelBlocks)
        : (_db.select(_db.travelBlocks)..where(
            (b) =>
                b.startAt.isBiggerOrEqualValue(within.$1.toUtc()) &
                b.startAt.isSmallerThanValue(within.$2.toUtc()),
          ));
    final old = {
      for (final b in await scope.get()) '${b.fromKey}>${b.toKey}': b,
    };
    if (within == null) {
      await _db.delete(_db.travelBlocks).go();
    } else {
      await (_db.delete(_db.travelBlocks)..where(
            (b) =>
                b.startAt.isBiggerOrEqualValue(within.$1.toUtc()) &
                b.startAt.isSmallerThanValue(within.$2.toUtc()),
          ))
          .go();
    }
    for (final i in inputs) {
      final before = old['${i.fromKey}>${i.toKey}'];
      final same =
          before != null &&
          before.startAt.isAtSameMomentAs(i.startAt) &&
          before.endAt.isAtSameMomentAs(i.endAt) &&
          before.minutes == i.minutes;
      await _db
          .into(_db.travelBlocks)
          .insert(
            TravelBlocksCompanion.insert(
              fromKey: i.fromKey,
              toKey: i.toKey,
              startAt: i.startAt.toUtc(),
              endAt: i.endAt.toUtc(),
              mode: i.mode,
              minutes: i.minutes,
              source: i.source,
              eventId: Value(i.eventId ?? (same ? before.eventId : null)),
            ),
          );
    }
  });
}
