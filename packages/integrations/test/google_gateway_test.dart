import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:test/test.dart';

http.Response json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

void main() {
  late List<http.Request> seen;

  GoogleCalendarGateway gateway(http.Response Function(http.Request r) answer) {
    seen = [];
    return GoogleCalendarGateway(
      MockClient((r) async {
        seen.add(r);
        return answer(r);
      }),
      base: 'https://cal.test/v3',
    );
  }

  test('calendars are read page by page', () async {
    final g = gateway(
      (r) => r.url.queryParameters['pageToken'] == null
          ? json({
              'items': [
                {'id': 'a@x', 'summary': 'A', 'primary': true},
              ],
              'nextPageToken': 'p2',
            })
          : json({
              'items': [
                {'id': 'b@x', 'summary': 'B'},
              ],
            }),
    );
    final all = await g.calendars();
    expect(all.map((c) => c.id), ['a@x', 'b@x']);
    expect(all.first.primary, isTrue);
    expect(seen.first.url.path, '/v3/users/me/calendarList');
    expect(seen.first.url.queryParameters['minAccessRole'], 'reader');
  });

  test(
    'a first listing sends the window and repeating events expanded',
    () async {
      final g = gateway((r) => json({'items': [], 'nextSyncToken': 't1'}));
      final page = await g.list(
        'me@x.com',
        timeMin: DateTime.utc(2026, 12, 1),
        timeMax: DateTime.utc(2027, 1, 1),
      );
      expect(page.nextSyncToken, 't1');
      final q = seen.single.url.queryParameters;
      expect(seen.single.url.path, '/v3/calendars/me%40x.com/events');
      expect(q['singleEvents'], 'true');
      expect(q['timeMin'], '2026-12-01T00:00:00.000Z');
      expect(q['timeMax'], '2027-01-01T00:00:00.000Z');
      expect(q.containsKey('syncToken'), isFalse);
    },
  );

  test('a sync listing sends the token and no window', () async {
    final g = gateway((r) => json({'items': [], 'nextSyncToken': 't2'}));
    await g.list(
      'primary',
      syncToken: 't1',
      timeMin: DateTime.utc(2026),
      timeMax: DateTime.utc(2027),
      pageToken: 'pg',
    );
    final q = seen.single.url.queryParameters;
    expect(q['syncToken'], 't1');
    expect(q['pageToken'], 'pg');
    expect(q.containsKey('timeMin'), isFalse);
    expect(q.containsKey('timeMax'), isFalse);
  });

  test(
    'calendar ids with special characters are encoded in the path',
    () async {
      final g = gateway((r) => json({'items': []}));
      await g.list('team#holiday@group.v.calendar.google.com');
      expect(
        seen.single.url.toString(),
        contains('team%23holiday%40group.v.calendar.google.com'),
      );
    },
  );

  test('events are parsed: timed, all-day, cancelled and ours', () async {
    final g = gateway(
      (r) => json({
        'items': [
          {
            'id': 'e1',
            'etag': '"1"',
            'summary': 'Standup',
            'location': 'Office',
            'start': {'dateTime': '2026-12-21T09:00:00+05:30'},
            'end': {'dateTime': '2026-12-21T09:30:00+05:30'},
            'extendedProperties': {
              'private': {'seq': '1', 'task': 'abc', 'kind': 'task'},
            },
          },
          {
            'id': 'e2',
            'summary': 'Holiday',
            'start': {'date': '2026-12-25'},
            'end': {'date': '2026-12-26'},
          },
          {'id': 'e3', 'status': 'cancelled'},
        ],
      }),
    );
    final events = (await g.list('c')).events;
    expect(events[0].start, DateTime.utc(2026, 12, 21, 3, 30));
    expect(events[0].end, DateTime.utc(2026, 12, 21, 4));
    expect(events[0].privateProps, {'seq': '1', 'task': 'abc', 'kind': 'task'});
    expect(isOwnedByApp(events[0]), isTrue);
    expect(events[0].location, 'Office');
    expect(events[0].etag, '"1"');
    expect(events[1].allDay, isTrue);
    expect(events[1].start, DateTime.utc(2026, 12, 25));
    expect(events[1].end.difference(events[1].start), const Duration(days: 1));
    expect(events[2].cancelled, isTrue);
  });

  test(
    'a token that is too old is reported so the caller reads everything again',
    () async {
      final g = gateway((r) => http.Response('{"error":{"code":410}}', 410));
      await expectLater(
        g.list('c', syncToken: 'old'),
        throwsA(isA<SyncTokenExpired>()),
      );
    },
  );

  test('insert posts the event with our private properties', () async {
    final g = gateway(
      (r) => json({
        'id': 'new1',
        'etag': '"9"',
        'summary': 'Report',
        'start': {'dateTime': '2026-12-21T09:00:00Z'},
        'end': {'dateTime': '2026-12-21T10:00:00Z'},
      }),
    );
    final e = await g.insert(
      'primary',
      EventDraft(
        title: 'Report',
        description: 'Report dur:1h own:seq id:abc',
        start: DateTime.utc(2026, 12, 21, 9),
        end: DateTime.utc(2026, 12, 21, 10),
        privateProps: const {'seq': '1', 'task': 'abc'},
      ),
    );
    expect(e.id, 'new1');
    expect(e.etag, '"9"');
    expect(seen.single.method, 'POST');
    final body = jsonDecode(seen.single.body) as Map<String, dynamic>;
    expect(body['summary'], 'Report');
    expect(body['start'], {'dateTime': '2026-12-21T09:00:00.000Z'});
    expect(body['extendedProperties'], {
      'private': {'seq': '1', 'task': 'abc'},
    });
    expect(body['reminders'], {'useDefault': false});
    expect(seen.single.headers['content-type'], contains('application/json'));
  });

  test('update sends the etag as If-Match and reports a stale one', () async {
    final draft = EventDraft(
      title: 'T',
      start: DateTime.utc(2026, 12, 21, 9),
      end: DateTime.utc(2026, 12, 21, 10),
    );
    var status = 200;
    final g = gateway(
      (r) => status == 200
          ? json({
              'id': 'e1',
              'etag': '"2"',
              'start': {'dateTime': '2026-12-21T09:00:00Z'},
              'end': {'dateTime': '2026-12-21T10:00:00Z'},
            })
          : http.Response('', status),
    );
    await g.update('primary', 'e1', draft, ifMatchEtag: '"1"');
    expect(seen.single.method, 'PUT');
    expect(seen.single.url.path, '/v3/calendars/primary/events/e1');
    expect(seen.single.headers['if-match'], '"1"');
    status = 412;
    await expectLater(
      g.update('primary', 'e1', draft, ifMatchEtag: '"1"'),
      throwsA(isA<PreconditionFailed>()),
    );
    status = 404;
    await expectLater(
      g.update('primary', 'e1', draft),
      throwsA(isA<EventNotFound>()),
    );
    expect(seen.last.headers.containsKey('if-match'), isFalse);
  });

  test(
    'delete succeeds, reports a missing event, and surfaces other errors',
    () async {
      var status = 204;
      final g = gateway((r) => http.Response('', status));
      await g.delete('primary', 'e1');
      expect(seen.single.method, 'DELETE');
      status = 410;
      await expectLater(
        g.delete('primary', 'e1'),
        throwsA(isA<EventNotFound>()),
      );
      status = 500;
      await expectLater(
        g.delete('primary', 'e1'),
        throwsA(isA<CalendarException>()),
      );
    },
  );

  test('an unexpected error carries its status', () async {
    final g = gateway((r) => http.Response('quota', 403));
    await expectLater(
      g.calendars(),
      throwsA(isA<CalendarException>().having((e) => e.status, 'status', 403)),
    );
  });
}
