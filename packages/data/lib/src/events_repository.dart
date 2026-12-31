/// Storing calendar events read from Google.
library;

import 'package:drift/drift.dart';

import 'database.dart';
import 'tables.dart';

/// An event to store.
class EventInput {
  const EventInput({
    required this.id,
    required this.calendarId,
    required this.startAt,
    required this.endAt,
    required this.title,
    this.location,
    this.ownership = Ownership.protected,
    this.etag,
    this.taskId,
    this.contentSig,
  });

  final String id;
  final String calendarId;
  final DateTime startAt;
  final DateTime endAt;
  final String title;
  final String? location;
  final Ownership ownership;
  final String? etag;
  final String? taskId;

  /// Set when the app wrote this content. Null keeps the stored value.
  final String? contentSig;
}

class EventsRepository {
  EventsRepository(this._db);

  final SequencerDatabase _db;

  /// Adds events or updates the ones with the same id and calendar.
  Future<void> upsertAll(
    Iterable<EventInput> events, {
    required DateTime now,
  }) => _db.transaction(() async {
    for (final e in events) {
      await _db
          .into(_db.calendarEvents)
          .insertOnConflictUpdate(
            CalendarEventsCompanion.insert(
              id: e.id,
              calendarId: e.calendarId,
              startAt: e.startAt.toUtc(),
              endAt: e.endAt.toUtc(),
              title: e.title,
              location: Value(e.location),
              ownership: e.ownership,
              etag: Value(e.etag),
              updatedAt: now.toUtc(),
              taskId: Value(e.taskId),
              contentSig: e.contentSig == null
                  ? const Value.absent()
                  : Value(e.contentSig),
            ),
          );
    }
  });

  /// Events that overlap [from, to), earliest first.
  Future<List<EventRow>> between(DateTime from, DateTime to) =>
      (_db.select(_db.calendarEvents)
            ..where(
              (e) =>
                  e.startAt.isSmallerThanValue(to.toUtc()) &
                  e.endAt.isBiggerThanValue(from.toUtc()),
            )
            ..orderBy([
              (e) => OrderingTerm.asc(e.startAt),
              (e) => OrderingTerm.asc(e.id),
            ]))
          .get();

  Future<EventRow?> byId(String id, String calendarId) =>
      (_db.select(_db.calendarEvents)
            ..where((e) => e.id.equals(id) & e.calendarId.equals(calendarId)))
          .getSingleOrNull();

  /// Every stored event of a calendar.
  Future<List<EventRow>> forCalendar(String calendarId) => (_db.select(
    _db.calendarEvents,
  )..where((e) => e.calendarId.equals(calendarId))).get();

  /// Events the app owns in a calendar.
  Future<List<EventRow>> ownedIn(String calendarId) =>
      (_db.select(_db.calendarEvents)..where(
            (e) =>
                e.calendarId.equals(calendarId) &
                e.ownership.equalsValue(Ownership.owned),
          ))
          .get();

  Future<void> setSig(
    String id,
    String calendarId,
    String sig, {
    String? etag,
  }) =>
      (_db.update(
        _db.calendarEvents,
      )..where((e) => e.id.equals(id) & e.calendarId.equals(calendarId))).write(
        CalendarEventsCompanion(
          contentSig: Value(sig),
          etag: etag == null ? const Value.absent() : Value(etag),
        ),
      );

  /// Forgets every stored event of a calendar, before a full re-read.
  Future<void> clearCalendar(String calendarId) => (_db.delete(
    _db.calendarEvents,
  )..where((e) => e.calendarId.equals(calendarId))).go();

  Future<void> delete(String id, String calendarId) => (_db.delete(
    _db.calendarEvents,
  )..where((e) => e.id.equals(id) & e.calendarId.equals(calendarId))).go();
}
