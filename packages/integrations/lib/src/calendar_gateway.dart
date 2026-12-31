/// What the sync needs from a calendar service.
library;

/// A calendar the user can see.
class RemoteCalendar {
  const RemoteCalendar(this.id, this.summary, {this.primary = false});

  final String id;
  final String summary;
  final bool primary;
}

/// An event as the calendar service holds it. Times are UTC.
class RemoteEvent {
  const RemoteEvent({
    required this.id,
    required this.calendarId,
    required this.start,
    required this.end,
    required this.title,
    this.description,
    this.location,
    this.etag,
    this.allDay = false,
    this.cancelled = false,
    this.privateProps = const {},
  });

  final String id;
  final String calendarId;
  final DateTime start;
  final DateTime end;
  final String title;
  final String? description;
  final String? location;
  final String? etag;
  final bool allDay;

  /// True for an event deleted since the last sync.
  final bool cancelled;

  /// Private extended properties, which only this app reads.
  final Map<String, String> privateProps;
}

/// What the app wants an event to look like.
class EventDraft {
  const EventDraft({
    required this.title,
    required this.start,
    required this.end,
    this.description = '',
    this.location,
    this.privateProps = const {},
  });

  final String title;
  final String description;
  final DateTime start;
  final DateTime end;
  final String? location;
  final Map<String, String> privateProps;
}

/// One page of a listing.
class EventPage {
  const EventPage(this.events, {this.nextPageToken, this.nextSyncToken});

  final List<RemoteEvent> events;
  final String? nextPageToken;

  /// Given on the last page. Pass it next time to get only what changed.
  final String? nextSyncToken;
}

/// The sync token is too old. Read everything again.
class SyncTokenExpired implements Exception {
  const SyncTokenExpired();

  @override
  String toString() => 'The sync token expired';
}

/// The event changed since the version the write was based on.
class PreconditionFailed implements Exception {
  const PreconditionFailed();

  @override
  String toString() => 'The event changed on the calendar';
}

/// The event no longer exists.
class EventNotFound implements Exception {
  const EventNotFound(this.id);

  final String id;

  @override
  String toString() => 'Event $id was not found';
}

/// Any other failure from the service.
class CalendarException implements Exception {
  const CalendarException(this.status, this.message);

  final int status;
  final String message;

  @override
  String toString() => 'Calendar error $status: $message';
}

abstract interface class CalendarGateway {
  Future<List<RemoteCalendar>> calendars();

  /// Lists events. With a [syncToken] only changes are returned, including
  /// deletions as cancelled events. Otherwise events between [timeMin] and
  /// [timeMax] are returned, with repeating events expanded.
  Future<EventPage> list(
    String calendarId, {
    String? syncToken,
    DateTime? timeMin,
    DateTime? timeMax,
    String? pageToken,
  });

  Future<RemoteEvent> insert(String calendarId, EventDraft draft);

  /// Replaces an event. With [ifMatchEtag] the write fails with
  /// [PreconditionFailed] when the event has changed since.
  Future<RemoteEvent> update(
    String calendarId,
    String eventId,
    EventDraft draft, {
    String? ifMatchEtag,
  });

  Future<void> delete(String calendarId, String eventId);
}
