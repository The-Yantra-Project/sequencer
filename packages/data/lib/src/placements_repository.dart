/// Storing the time blocks given to tasks.
library;

import 'package:drift/drift.dart';

import 'database.dart';
import 'tables.dart';

/// A block to store.
class PlacementInput {
  const PlacementInput({
    required this.taskId,
    required this.chunkIdx,
    required this.chunkCount,
    required this.startAt,
    required this.endAt,
    required this.slots,
    this.state = PlacementState.scheduled,
    this.pinned = false,
    this.eventId,
  });

  final String taskId;
  final int chunkIdx;
  final int chunkCount;
  final DateTime startAt;
  final DateTime endAt;
  final int slots;
  final PlacementState state;
  final bool pinned;
  final String? eventId;
}

class PlacementsRepository {
  PlacementsRepository(this._db);

  final SequencerDatabase _db;

  /// Replaces every block of the tasks in [replacing] with [inputs], all or
  /// nothing. Pass a task in [replacing] with no inputs to clear it.
  Future<void> apply(
    Iterable<PlacementInput> inputs, {
    required Iterable<String> replacing,
  }) {
    final ids = replacing.toSet();
    return _db.transaction(() async {
      await (_db.delete(_db.placements)..where((p) => p.taskId.isIn(ids))).go();
      for (final i in inputs) {
        await _db
            .into(_db.placements)
            .insert(
              PlacementsCompanion.insert(
                taskId: i.taskId,
                chunkIdx: i.chunkIdx,
                chunkCount: i.chunkCount,
                startAt: i.startAt.toUtc(),
                endAt: i.endAt.toUtc(),
                slots: i.slots,
                state: i.state,
                pinned: Value(i.pinned),
                eventId: Value(i.eventId),
              ),
            );
      }
    });
  }

  Future<List<PlacementRow>> forTask(String taskId) =>
      (_db.select(_db.placements)
            ..where((p) => p.taskId.equals(taskId))
            ..orderBy([(p) => OrderingTerm.asc(p.chunkIdx)]))
          .get();

  /// Every block of the given tasks, in task and chunk order.
  Future<List<PlacementRow>> forTasks(Iterable<String> taskIds) =>
      (_db.select(_db.placements)
            ..where((p) => p.taskId.isIn(taskIds.toSet()))
            ..orderBy([
              (p) => OrderingTerm.asc(p.taskId),
              (p) => OrderingTerm.asc(p.chunkIdx),
            ]))
          .get();

  /// Blocks that overlap [from, to), earliest first.
  Future<List<PlacementRow>> between(DateTime from, DateTime to) =>
      (_db.select(_db.placements)
            ..where(
              (p) =>
                  p.startAt.isSmallerThanValue(to.toUtc()) &
                  p.endAt.isBiggerThanValue(from.toUtc()),
            )
            ..orderBy([
              (p) => OrderingTerm.asc(p.startAt),
              (p) => OrderingTerm.asc(p.id),
            ]))
          .get();

  /// Marks scheduled blocks that ended before [now] on open tasks as missed,
  /// and returns the ids of those tasks.
  Future<List<String>> markMissed(DateTime now) async {
    final late =
        _db.select(_db.placements).join([
          innerJoin(_db.tasks, _db.tasks.id.equalsExp(_db.placements.taskId)),
        ])..where(
          _db.placements.state.equalsValue(PlacementState.scheduled) &
              _db.placements.endAt.isSmallerThanValue(now.toUtc()) &
              _db.tasks.status.equalsValue(TaskStatus.open),
        );
    final rows = await late.get();
    final ids = rows.map((r) => r.read(_db.placements.id)!).toList();
    final tasks =
        rows.map((r) => r.read(_db.placements.taskId)!).toSet().toList()
          ..sort();
    if (ids.isEmpty) return [];
    await (_db.update(_db.placements)..where((p) => p.id.isIn(ids))).write(
      PlacementsCompanion(state: Value(PlacementState.missed)),
    );
    return tasks;
  }

  /// The block written as the given calendar event, if any.
  Future<PlacementRow?> byEventId(String eventId) => (_db.select(
    _db.placements,
  )..where((p) => p.eventId.equals(eventId))).getSingleOrNull();

  /// Every block that is scheduled or proposed, or finished and still on the
  /// calendar, in time order.
  Future<List<PlacementRow>> onCalendar() =>
      (_db.select(_db.placements)
            ..where(
              (p) => p.state.isIn([
                PlacementState.scheduled.name,
                PlacementState.proposed.name,
                PlacementState.done.name,
              ]),
            )
            ..orderBy([
              (p) => OrderingTerm.asc(p.startAt),
              (p) => OrderingTerm.asc(p.id),
            ]))
          .get();

  /// Sets where a block sits, and pins it when the user moved it.
  Future<void> setTimes(
    int id,
    DateTime start,
    DateTime end,
    int slots, {
    bool? pinned,
  }) => (_db.update(_db.placements)..where((p) => p.id.equals(id))).write(
    PlacementsCompanion(
      startAt: Value(start.toUtc()),
      endAt: Value(end.toUtc()),
      slots: Value(slots),
      pinned: pinned == null ? const Value.absent() : Value(pinned),
    ),
  );

  Future<void> deleteById(int id) =>
      (_db.delete(_db.placements)..where((p) => p.id.equals(id))).go();

  Future<void> setEventId(int placementId, String? eventId) =>
      (_db.update(_db.placements)..where((p) => p.id.equals(placementId)))
          .write(PlacementsCompanion(eventId: Value(eventId)));

  Future<void> setPinned(int placementId, bool pinned) =>
      (_db.update(_db.placements)..where((p) => p.id.equals(placementId)))
          .write(PlacementsCompanion(pinned: Value(pinned)));
}
