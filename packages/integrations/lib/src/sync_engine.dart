/// Two-way sync between the database and Google Calendar.
library;

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'calendar_gateway.dart';
import 'event_codec.dart';

/// What reading the calendar changed.
class PullReport {
  int events = 0;
  int adopted = 0;
  int movedByUser = 0;

  /// Owned blocks whose length was changed in Google, so the task's `dur:` was.
  int resizedByUser = 0;
  int dropped = 0;
  int fullReads = 0;
  final List<String> failures = [];
}

/// What writing to the calendar changed.
class PushReport {
  int created = 0;
  int updated = 0;
  int deleted = 0;
  int conflicts = 0;
  final List<String> failures = [];

  bool get changedAnything => created + updated + deleted > 0;
}

class SyncReport {
  SyncReport(this.pull, this.push);

  final PullReport pull;
  final PushReport push;
}

/// Reads calendar changes into the database and writes placements and travel
/// blocks back.
///
/// Events the app owns carry private properties naming their task. An event
/// without them is protected, unless it is in the write calendar and its
/// description holds a todo.txt line with a duration: then the app adopts it
/// as a task and takes over its time.
class SyncEngine {
  SyncEngine(this._db, this._gateway)
    : _events = EventsRepository(_db),
      _tasks = TasksRepository(_db),
      _placements = PlacementsRepository(_db),
      _travel = TravelRepository(_db),
      _settings = SettingsRepository(_db),
      _sync = SyncStateRepository(_db),
      _moves = UserMovesRepository(_db);

  final SequencerDatabase _db;
  final CalendarGateway _gateway;
  final EventsRepository _events;
  final TasksRepository _tasks;
  final PlacementsRepository _placements;
  final TravelRepository _travel;
  final SettingsRepository _settings;
  final SyncStateRepository _sync;
  final UserMovesRepository _moves;

  /// How far back and ahead the first read looks.
  static const Duration lookBack = Duration(days: 30);
  static const Duration lookAhead = Duration(days: 120);

  Future<SyncReport> sync({required DateTime now}) async =>
      SyncReport(await pull(now: now), await push(now: now));

  String _resolve(String id, List<RemoteCalendar> calendars) {
    if (id != 'primary') return id;
    return calendars.where((c) => c.primary).map((c) => c.id).firstOrNull ?? id;
  }

  Future<({String write, List<String> read})> _calendarIds() async {
    final settings = (await _settings.load()).settings;
    final all = await _gateway.calendars();
    final write = _resolve(settings.calendarWrite, all);
    final read = settings.calendarsRead.contains('*')
        ? [for (final c in all) c.id]
        : [for (final id in settings.calendarsRead) _resolve(id, all)];
    return (write: write, read: {...read, write}.toList());
  }

  /// Reads every calendar's changes since the last sync.
  Future<PullReport> pull({required DateTime now}) async {
    final report = PullReport();
    final ids = await _calendarIds();
    for (final id in ids.read) {
      try {
        await _pullCalendar(id, ids.write, now, report);
      } on Exception catch (e) {
        report.failures.add('$id: $e');
      }
    }
    return report;
  }

  Future<void> _pullCalendar(
    String calendarId,
    String writeId,
    DateTime now,
    PullReport report,
  ) async {
    var token = (await _sync.get(calendarId))?.syncToken;
    var full = token == null;
    late List<RemoteEvent> events;
    String? next;

    Future<void> fetch() async {
      events = [];
      String? page;
      do {
        final r = await _gateway.list(
          calendarId,
          syncToken: full ? null : token,
          timeMin: full ? now.subtract(lookBack) : null,
          timeMax: full ? now.add(lookAhead) : null,
          pageToken: page,
        );
        events.addAll(r.events);
        page = r.nextPageToken;
        next = r.nextSyncToken ?? next;
      } while (page != null);
    }

    try {
      await fetch();
    } on SyncTokenExpired {
      await _sync.clearToken(calendarId);
      token = null;
      full = true;
      next = null;
      await fetch();
    }
    if (full) report.fullReads++;

    await _db.transaction(() async {
      if (full) {
        final seen = {for (final e in events) e.id};
        final from = now.subtract(lookBack);
        final to = now.add(lookAhead);
        for (final row in await _events.forCalendar(calendarId)) {
          if (seen.contains(row.id) ||
              row.endAt.isBefore(from) ||
              row.startAt.isAfter(to)) {
            continue;
          }
          await _remoteDeleted(row.id, calendarId, report);
        }
      }
      for (final e in events) {
        report.events++;
        await _apply(e, writeId, now, report);
      }
      await _sync.save(calendarId, syncToken: next, now: now);
    });
  }

  Future<void> _apply(
    RemoteEvent e,
    String writeId,
    DateTime now,
    PullReport report,
  ) async {
    if (e.cancelled) return _remoteDeleted(e.id, e.calendarId, report);
    if (isOwnedByApp(e) && !e.allDay) return _applyOwned(e, report, now);
    if (e.calendarId == writeId && !e.allDay && await _adopt(e, now, report)) {
      return;
    }
    await _events.upsertAll([
      EventInput(
        id: e.id,
        calendarId: e.calendarId,
        startAt: e.start,
        endAt: e.end,
        title: e.title,
        location: e.location,
        etag: e.etag,
      ),
    ], now: now);
  }

  Future<void> _applyOwned(
    RemoteEvent e,
    PullReport report,
    DateTime now,
  ) async {
    final kind = e.privateProps[kindProp];
    final taskId = e.privateProps[taskProp];
    final stored = await _events.byId(e.id, e.calendarId);
    await _events.upsertAll([
      EventInput(
        id: e.id,
        calendarId: e.calendarId,
        startAt: e.start,
        endAt: e.end,
        title: e.title,
        location: e.location,
        ownership: Ownership.owned,
        etag: e.etag,
        taskId: kind == 'task' ? taskId : null,
      ),
    ], now: now);
    if (kind != 'task') return;
    final p = await _placements.byEventId(e.id);
    if (p == null) return;
    final differs =
        !p.startAt.isAtSameMomentAs(e.start) ||
        !p.endAt.isAtSameMomentAs(e.end);
    if (!differs) return;

    // The calendar only counts as changed when it differs from what it showed
    // last time. Otherwise the app moved the block and has not written it yet.
    final remoteChanged =
        stored != null &&
        (!stored.startAt.isAtSameMomentAs(e.start) ||
            !stored.endAt.isAtSameMomentAs(e.end));
    if (stored != null && !remoteChanged) return;

    final slots = slotsFor(e.start, e.end);
    await _placements.setTimes(p.id, e.start, e.end, slots, pinned: true);
    report.movedByUser++;
    if (remoteChanged) {
      await _moves.add(
        taskId: p.taskId,
        chunkIdx: p.chunkIdx,
        fromStart: stored.startAt,
        toStart: e.start,
        toEnd: e.end,
        slots: slots,
        source: 'edit',
        now: now,
      );
    }
    // A block stretched or shrunk in Google says how long the task takes, so
    // `dur:` follows the blocks instead of the planner placing the task again.
    var task = await _tasks.get(p.taskId);
    if (task != null && slots != p.slots) {
      final live = (await _placements.forTask(p.taskId)).where(
        (r) =>
            r.state == PlacementState.scheduled ||
            r.state == PlacementState.proposed,
      );
      final total = live.fold<int>(0, (a, r) => a + r.slots);
      task = await _tasks.update(
        p.taskId,
        task.todo.withTag('dur', '${total * workMin}m').toLine(),
      );
      report.resizedByUser++;
    }
    final updated = (await _placements.byEventId(e.id))!;
    if (task != null) {
      await _events.setSig(
        e.id,
        e.calendarId,
        signature(taskDraft(task.todo, updated)),
      );
    }
  }

  /// Makes a task of an event whose description holds a todo.txt line.
  /// Returns false when it does not.
  Future<bool> _adopt(RemoteEvent e, DateTime now, PullReport report) async {
    final line = adoptableLine(e.description);
    if (line == null) return false;
    final todo = line.withTag('own', 'seq');
    final slots = ((line.durationMinutes! + workMin - 1) ~/ workMin).clamp(
      1,
      nSlots,
    );
    final stored = await _tasks.add(todo.toLine(), now: now);
    await _placements.apply(
      [
        PlacementInput(
          taskId: stored.id,
          chunkIdx: 0,
          chunkCount: 1,
          startAt: e.start,
          endAt: e.start.add(Duration(minutes: slots * slotMin)),
          slots: slots,
          eventId: e.id,
        ),
      ],
      replacing: [stored.id],
    );
    await _events.upsertAll([
      EventInput(
        id: e.id,
        calendarId: e.calendarId,
        startAt: e.start,
        endAt: e.end,
        title: e.title,
        location: e.location,
        ownership: Ownership.owned,
        etag: e.etag,
        taskId: stored.id,
      ),
    ], now: now);
    await _moves.add(
      taskId: stored.id,
      chunkIdx: 0,
      toStart: e.start,
      toEnd: e.start.add(Duration(minutes: slots * slotMin)),
      slots: slots,
      source: 'adopt',
      now: now,
    );
    report.adopted++;
    return true;
  }

  /// An event was deleted on the calendar.
  Future<void> _remoteDeleted(
    String eventId,
    String calendarId,
    PullReport report,
  ) async {
    final row = await _events.byId(eventId, calendarId);
    if (row != null && row.ownership == Ownership.owned) {
      final p = await _placements.byEventId(eventId);
      if (p != null) {
        final task = await _tasks.get(p.taskId);
        if (task != null &&
            task.row.status == TaskStatus.open &&
            p.state != PlacementState.done) {
          await _placements.deleteById(p.id);
          report.dropped++;
        } else {
          await _placements.setEventId(p.id, null);
        }
      }
      final b = await _travel.blockByEventId(eventId);
      if (b != null) await _travel.deleteBlock(b.id);
    }
    await _events.delete(eventId, calendarId);
  }

  /// Writes placements and travel blocks to the write calendar, and removes
  /// events that no longer belong to anything.
  Future<PushReport> push({required DateTime now}) async {
    final report = PushReport();
    final ids = await _calendarIds();
    final cal = ids.write;

    Future<void> write({
      required String? eventId,
      required EventDraft draft,
      required Future<void> Function(String id) record,
    }) async {
      final sig = signature(draft);
      try {
        EventRow? row = eventId == null
            ? null
            : await _events.byId(eventId, cal);
        if (eventId != null && row != null) {
          final same =
              row.contentSig == sig &&
              row.startAt.isAtSameMomentAs(draft.start) &&
              row.endAt.isAtSameMomentAs(draft.end);
          if (same) return;
        }
        RemoteEvent saved;
        var created = eventId == null;
        if (eventId == null) {
          saved = await _gateway.insert(cal, draft);
        } else {
          try {
            saved = await _gateway.update(
              cal,
              eventId,
              draft,
              ifMatchEtag: row?.etag,
            );
          } on EventNotFound {
            saved = await _gateway.insert(cal, draft);
            created = true;
          }
        }
        await record(saved.id);
        await _events.upsertAll([
          EventInput(
            id: saved.id,
            calendarId: cal,
            startAt: draft.start,
            endAt: draft.end,
            title: draft.title,
            location: draft.location,
            ownership: Ownership.owned,
            etag: saved.etag,
            taskId: draft.privateProps[taskProp],
            contentSig: sig,
          ),
        ], now: now);
        created ? report.created++ : report.updated++;
      } on PreconditionFailed {
        report.conflicts++;
      } on Exception catch (e) {
        report.failures.add('${draft.title}: $e');
      }
    }

    final names = <String, String>{};
    for (final p in await _placements.onCalendar()) {
      final task = await _tasks.get(p.taskId);
      if (task == null) continue;
      names[p.taskId] = task.todo.text;
      await write(
        eventId: p.eventId,
        draft: taskDraft(task.todo, p),
        record: (id) =>
            id == p.eventId ? Future.value() : _placements.setEventId(p.id, id),
      );
    }
    for (final b in await _travel.blocks()) {
      await write(
        eventId: b.eventId,
        draft: travelDraft(
          b,
          fromName: names[b.fromKey],
          toName: names[b.toKey],
        ),
        record: (id) => id == b.eventId
            ? Future.value()
            : _travel.setBlockEventId(b.id, id),
      );
    }

    final used = <String>{
      for (final p in await _placements.onCalendar()) ?p.eventId,
      for (final b in await _travel.blocks()) ?b.eventId,
    };
    final everyPlacement = await _allPlacementEventIds();
    for (final row in await _events.ownedIn(cal)) {
      if (used.contains(row.id) || everyPlacement.contains(row.id)) continue;
      try {
        await _gateway.delete(cal, row.id);
      } on EventNotFound {
        // Already gone.
      } on Exception catch (e) {
        report.failures.add('delete ${row.id}: $e');
        continue;
      }
      await _events.delete(row.id, cal);
      report.deleted++;
    }
    return report;
  }

  Future<Set<String>> _allPlacementEventIds() async {
    final rows = await _db.select(_db.placements).get();
    return {for (final r in rows) ?r.eventId};
  }
}
