/// The Google Calendar REST API behind [CalendarGateway].
library;

import 'dart:convert';

import 'package:http/http.dart' as http;

import 'calendar_gateway.dart';

/// Talks to Google Calendar over HTTPS with an already authorised client.
///
/// Signing in is not done here. Pass a client that adds the OAuth access
/// token to each request, for example one from `googleapis_auth`.
class GoogleCalendarGateway implements CalendarGateway {
  // ignore: prefer_initializing_formals
  GoogleCalendarGateway(
    this._client, {
    this._base = 'https://www.googleapis.com/calendar/v3',
  });

  final http.Client _client;
  final String _base;

  Uri _uri(String path, [Map<String, String>? query]) =>
      Uri.parse('$_base$path').replace(queryParameters: query);

  static String _enc(String s) => Uri.encodeComponent(s);

  Future<Map<String, dynamic>> _json(http.Response r, {String? eventId}) async {
    if (r.statusCode >= 200 && r.statusCode < 300) {
      return r.body.isEmpty ? {} : jsonDecode(r.body) as Map<String, dynamic>;
    }
    switch (r.statusCode) {
      case 412:
        throw const PreconditionFailed();
      case 404:
        throw EventNotFound(eventId ?? '');
      default:
        throw CalendarException(r.statusCode, r.body);
    }
  }

  @override
  Future<List<RemoteCalendar>> calendars() async {
    final out = <RemoteCalendar>[];
    String? page;
    do {
      final r = await _client.get(
        _uri('/users/me/calendarList', {
          'minAccessRole': 'reader',
          'pageToken': ?page,
        }),
      );
      final j = await _json(r);
      for (final c in (j['items'] as List? ?? const [])) {
        final m = c as Map<String, dynamic>;
        out.add(
          RemoteCalendar(
            m['id'] as String,
            (m['summary'] as String?) ?? '',
            primary: m['primary'] == true,
          ),
        );
      }
      page = j['nextPageToken'] as String?;
    } while (page != null);
    return out;
  }

  @override
  Future<EventPage> list(
    String calendarId, {
    String? syncToken,
    DateTime? timeMin,
    DateTime? timeMax,
    String? pageToken,
  }) async {
    final r = await _client.get(
      _uri('/calendars/${_enc(calendarId)}/events', {
        'singleEvents': 'true',
        'maxResults': '250',
        'syncToken': ?syncToken,
        if (syncToken == null && timeMin != null)
          'timeMin': timeMin.toUtc().toIso8601String(),
        if (syncToken == null && timeMax != null)
          'timeMax': timeMax.toUtc().toIso8601String(),
        'pageToken': ?pageToken,
      }),
    );
    if (r.statusCode == 410) throw const SyncTokenExpired();
    final j = await _json(r);
    return EventPage(
      [
        for (final e in (j['items'] as List? ?? const []))
          parseEvent(calendarId, e as Map<String, dynamic>),
      ],
      nextPageToken: j['nextPageToken'] as String?,
      nextSyncToken: j['nextSyncToken'] as String?,
    );
  }

  @override
  Future<RemoteEvent> insert(String calendarId, EventDraft draft) async {
    final r = await _client.post(
      _uri('/calendars/${_enc(calendarId)}/events'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode(encodeDraft(draft)),
    );
    return parseEvent(calendarId, await _json(r));
  }

  @override
  Future<RemoteEvent> update(
    String calendarId,
    String eventId,
    EventDraft draft, {
    String? ifMatchEtag,
  }) async {
    final r = await _client.put(
      _uri('/calendars/${_enc(calendarId)}/events/${_enc(eventId)}'),
      headers: {'content-type': 'application/json', 'if-match': ?ifMatchEtag},
      body: jsonEncode(encodeDraft(draft)),
    );
    return parseEvent(calendarId, await _json(r, eventId: eventId));
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    final r = await _client.delete(
      _uri('/calendars/${_enc(calendarId)}/events/${_enc(eventId)}'),
    );
    if (r.statusCode == 404 || r.statusCode == 410) {
      throw EventNotFound(eventId);
    }
    if (r.statusCode < 200 || r.statusCode >= 300) {
      throw CalendarException(r.statusCode, r.body);
    }
  }

  /// The JSON body for an event.
  static Map<String, dynamic> encodeDraft(EventDraft d) => {
    'summary': d.title,
    'description': d.description,
    'location': ?d.location,
    'start': {'dateTime': d.start.toUtc().toIso8601String()},
    'end': {'dateTime': d.end.toUtc().toIso8601String()},
    'reminders': {'useDefault': false},
    'extendedProperties': {'private': d.privateProps},
  };

  /// Reads an event resource. A cancelled event may carry only an id.
  static RemoteEvent parseEvent(String calendarId, Map<String, dynamic> j) {
    DateTime? time(Object? v) {
      if (v is! Map<String, dynamic>) return null;
      final dt = v['dateTime'] as String?;
      if (dt != null) return DateTime.parse(dt).toUtc();
      final d = v['date'] as String?;
      return d == null ? null : DateTime.parse('${d}T00:00:00Z');
    }

    final start = time(j['start']);
    final end = time(j['end']);
    final props =
        ((j['extendedProperties'] as Map<String, dynamic>?)?['private']
            as Map<String, dynamic>?) ??
        const {};
    return RemoteEvent(
      id: j['id'] as String,
      calendarId: calendarId,
      start: start ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      end: end ?? start ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      title: (j['summary'] as String?) ?? '',
      description: j['description'] as String?,
      location: j['location'] as String?,
      etag: j['etag'] as String?,
      allDay:
          (j['start'] as Map<String, dynamic>?)?.containsKey('date') ?? false,
      cancelled: j['status'] == 'cancelled',
      privateProps: {for (final e in props.entries) e.key: '${e.value}'},
    );
  }
}
