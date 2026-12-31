/// Storing todo.txt tasks.
library;

import 'dart:math';

import 'package:drift/drift.dart';
import 'package:sequencer_core/sequencer_core.dart';

import 'database.dart';
import 'tables.dart';

/// A stored task with its parsed line.
class StoredTask {
  const StoredTask(this.row, this.todo);

  final TaskRow row;
  final TodoTask todo;

  String get id => row.id;
}

/// Reads and writes tasks. The todo.txt line is the source of truth.
class TasksRepository {
  TasksRepository(this._db, {Random? random})
    : _random = random ?? Random.secure();

  final SequencerDatabase _db;
  final Random _random;

  String _newId() {
    const chars = '0123456789abcdefghijklmnopqrstuvwxyz';
    return List.generate(8, (_) => chars[_random.nextInt(chars.length)]).join();
  }

  TasksCompanion _companion(
    String id,
    TodoTask todo,
    DateTime createdAt, {
    TaskStatus? status,
    DateTime? completedAt,
  }) {
    final w = todo.window;
    return TasksCompanion(
      id: Value(id),
      line: Value(todo.toLine()),
      status: Value(status ?? (todo.done ? TaskStatus.done : TaskStatus.open)),
      priority: Value(todo.priority),
      due: Value(todo.due?.toString()),
      durationMin: Value(todo.durationMinutes),
      winStartMin: Value(w?.$1),
      winEndMin: Value(w?.$2),
      place: Value(todo.place),
      travelMode: Value(todo.mode),
      splittable: Value(todo.split),
      owned: Value(todo.owned),
      createdAt: Value(createdAt),
      completedAt: Value(completedAt),
    );
  }

  Future<void> _writeTags(String id, TodoTask todo) async {
    await (_db.delete(_db.taskTags)..where((t) => t.taskId.equals(id))).go();
    for (final p in todo.projects.toSet()) {
      await _db
          .into(_db.taskTags)
          .insert(
            TaskTagsCompanion.insert(taskId: id, kind: 'project', value: p),
          );
    }
    for (final c in todo.contexts.toSet()) {
      await _db
          .into(_db.taskTags)
          .insert(
            TaskTagsCompanion.insert(taskId: id, kind: 'context', value: c),
          );
    }
  }

  StoredTask _stored(TaskRow row) => StoredTask(row, TodoTask.parse(row.line));

  /// Adds a task from a todo.txt line. A line without an `id:` tag gets one.
  Future<StoredTask> add(String line, {DateTime? now}) async {
    var todo = TodoTask.parse(line);
    if (todo.id == null) todo = todo.withTag('id', _newId());
    final id = todo.id!;
    final at = (now ?? DateTime.now()).toUtc();
    await _db.transaction(() async {
      await _db
          .into(_db.tasks)
          .insert(_companion(id, todo, at).copyWith(createdAt: Value(at)));
      await _writeTags(id, todo);
    });
    return (await get(id))!;
  }

  Future<StoredTask?> get(String id) async {
    final row = await (_db.select(
      _db.tasks,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    return row == null ? null : _stored(row);
  }

  /// Tasks that are not done, oldest first.
  Future<List<StoredTask>> open() async {
    final rows =
        await (_db.select(_db.tasks)
              ..where((t) => t.status.equalsValue(TaskStatus.open))
              ..orderBy([
                (t) => OrderingTerm.asc(t.createdAt),
                (t) => OrderingTerm.asc(t.id),
              ]))
            .get();
    return rows.map(_stored).toList();
  }

  /// Open tasks that have no proposed or scheduled placement yet.
  Future<List<StoredTask>> queue() async {
    final placed =
        await (_db.selectOnly(_db.placements, distinct: true)
              ..addColumns([_db.placements.taskId])
              ..where(
                _db.placements.state.isIn([
                  PlacementState.proposed.name,
                  PlacementState.scheduled.name,
                ]),
              ))
            .map((r) => r.read(_db.placements.taskId))
            .get();
    final skip = placed.whereType<String>().toSet();
    return (await open()).where((t) => !skip.contains(t.id)).toList();
  }

  /// Replaces the line of a task. The `id:` tag cannot change.
  Future<StoredTask?> update(String id, String line) async {
    final current = await get(id);
    if (current == null) return null;
    final todo = TodoTask.parse(line).withTag('id', id);
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        _companion(
          id,
          todo,
          current.row.createdAt,
          completedAt: current.row.completedAt,
        ).copyWith(createdAt: const Value.absent()),
      );
      await _writeTags(id, todo);
    });
    return get(id);
  }

  /// Marks a task done and closes its open placements.
  Future<StoredTask?> complete(String id, DateTime now) async {
    final current = await get(id);
    if (current == null) return null;
    final at = now.toUtc();
    final todo = current.todo.complete(LocalDate(at.year, at.month, at.day));
    await _db.transaction(() async {
      await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
        _companion(
          id,
          todo,
          current.row.createdAt,
          status: TaskStatus.done,
          completedAt: at,
        ).copyWith(createdAt: const Value.absent()),
      );
      await (_db.update(_db.placements)..where(
            (p) =>
                p.taskId.equals(id) &
                p.state.isIn([
                  PlacementState.proposed.name,
                  PlacementState.scheduled.name,
                ]),
          ))
          .write(PlacementsCompanion(state: Value(PlacementState.done)));
    });
    return get(id);
  }

  /// Reopens a done task. Its placements are not restored.
  Future<StoredTask?> reopen(String id) async {
    final current = await get(id);
    if (current == null) return null;
    final todo = current.todo.reopen();
    await (_db.update(_db.tasks)..where((t) => t.id.equals(id))).write(
      _companion(
        id,
        todo,
        current.row.createdAt,
        status: TaskStatus.open,
      ).copyWith(
        createdAt: const Value.absent(),
        completedAt: const Value(null),
      ),
    );
    return get(id);
  }

  /// Deletes a task. Its tags and placements go with it.
  Future<void> delete(String id) =>
      (_db.delete(_db.tasks)..where((t) => t.id.equals(id))).go();
}
