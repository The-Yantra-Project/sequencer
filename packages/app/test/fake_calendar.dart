import 'package:sequencer_integrations/sequencer_integrations.dart';

class _Item {
  _Item(this.event, this.version);

  RemoteEvent event;
  int version;
}

/// An in-memory calendar service with sync tokens, etags and deletions.
class FakeCalendar implements CalendarGateway {
  FakeCalendar() {
    for (final c in calendarList) {
      _items[c.id] = {};
    }
  }

  final List<RemoteCalendar> calendarList = const [
    RemoteCalendar('me@example.com', 'Me', primary: true),
    RemoteCalendar('work@example.com', 'Work'),
  ];
  final Map<String, Map<String, _Item>> _items = {};
  int _version = 0;
  int _ids = 0;
  int expireTokensBefore = 0;
  final List<String> log = [];
  int failNextUpdateWithPrecondition = 0;
  final Set<String> failInsertTitles = {};

  String _cal(String id) => id == 'primary' ? 'me@example.com' : id;

  /// Adds an event as another person or app would.
  RemoteEvent addRemote(
    String calendarId, {
    required DateTime start,
    required DateTime end,
    String title = 'Event',
    String? description,
    String? location,
    bool allDay = false,
    Map<String, String> props = const {},
  }) {
    final cal = _cal(calendarId);
    final id = 'r${++_ids}';
    final e = RemoteEvent(
      id: id,
      calendarId: cal,
      start: start,
      end: end,
      title: title,
      description: description,
      location: location,
      etag: 'e${++_version}',
      allDay: allDay,
      privateProps: props,
    );
    _items[cal]![id] = _Item(e, _version);
    return e;
  }

  RemoteEvent? find(String id) {
    for (final m in _items.values) {
      if (m.containsKey(id) && !m[id]!.event.cancelled) return m[id]!.event;
    }
    return null;
  }

  List<RemoteEvent> live(String calendarId) => [
    for (final i in _items[_cal(calendarId)]!.values)
      if (!i.event.cancelled) i.event,
  ];

  /// Moves or renames an event as the user would in the Google UI.
  void editRemote(
    String id, {
    DateTime? start,
    DateTime? end,
    String? title,
    String? description,
  }) {
    for (final m in _items.values) {
      final item = m[id];
      if (item == null) continue;
      final o = item.event;
      item.event = RemoteEvent(
        id: o.id,
        calendarId: o.calendarId,
        start: start ?? o.start,
        end: end ?? o.end,
        title: title ?? o.title,
        description: description ?? o.description,
        location: o.location,
        etag: 'e${++_version}',
        allDay: o.allDay,
        privateProps: o.privateProps,
      );
      item.version = _version;
    }
  }

  void deleteRemote(String id) {
    for (final m in _items.values) {
      final item = m[id];
      if (item == null) continue;
      final o = item.event;
      item.event = RemoteEvent(
        id: o.id,
        calendarId: o.calendarId,
        start: o.start,
        end: o.end,
        title: o.title,
        etag: 'e${++_version}',
        cancelled: true,
        privateProps: o.privateProps,
      );
      item.version = ++_version;
    }
  }

  @override
  Future<List<RemoteCalendar>> calendars() async => calendarList;

  @override
  Future<EventPage> list(
    String calendarId, {
    String? syncToken,
    DateTime? timeMin,
    DateTime? timeMax,
    String? pageToken,
  }) async {
    final cal = _cal(calendarId);
    log.add('list $cal ${syncToken ?? 'full'}');
    final all = _items[cal]!.values.toList();
    List<RemoteEvent> out;
    if (syncToken != null) {
      final since = int.parse(syncToken.substring(3));
      if (since < expireTokensBefore) throw const SyncTokenExpired();
      out = [
        for (final i in all)
          if (i.version > since) i.event,
      ];
    } else {
      out = [
        for (final i in all)
          if (!i.event.cancelled &&
              (timeMin == null || i.event.end.isAfter(timeMin)) &&
              (timeMax == null || i.event.start.isBefore(timeMax)))
            i.event,
      ];
    }
    final start = pageToken == null ? 0 : int.parse(pageToken);
    final page = out.skip(start).take(2).toList();
    final more = start + 2 < out.length;
    return EventPage(
      page,
      nextPageToken: more ? '${start + 2}' : null,
      nextSyncToken: more ? null : 'tok$_version',
    );
  }

  @override
  Future<RemoteEvent> insert(String calendarId, EventDraft draft) async {
    if (failInsertTitles.contains(draft.title)) {
      throw const CalendarException(500, 'boom');
    }
    final e = addRemote(
      calendarId,
      start: draft.start,
      end: draft.end,
      title: draft.title,
      description: draft.description,
      location: draft.location,
      props: draft.privateProps,
    );
    log.add('insert ${e.id} ${draft.title}');
    return e;
  }

  @override
  Future<RemoteEvent> update(
    String calendarId,
    String eventId,
    EventDraft draft, {
    String? ifMatchEtag,
  }) async {
    final cal = _cal(calendarId);
    final item = _items[cal]![eventId];
    if (item == null || item.event.cancelled) throw EventNotFound(eventId);
    if (failNextUpdateWithPrecondition > 0) {
      failNextUpdateWithPrecondition--;
      throw const PreconditionFailed();
    }
    if (ifMatchEtag != null && ifMatchEtag != item.event.etag) {
      throw const PreconditionFailed();
    }
    item.event = RemoteEvent(
      id: eventId,
      calendarId: cal,
      start: draft.start,
      end: draft.end,
      title: draft.title,
      description: draft.description,
      location: draft.location,
      etag: 'e${++_version}',
      privateProps: draft.privateProps,
    );
    item.version = _version;
    log.add('update $eventId ${draft.title}');
    return item.event;
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    final cal = _cal(calendarId);
    final item = _items[cal]![eventId];
    if (item == null || item.event.cancelled) throw EventNotFound(eventId);
    deleteRemote(eventId);
    log.add('delete $eventId');
  }
}
