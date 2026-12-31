import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:test/test.dart';

http.Response json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  late List<http.Request> seen;
  late List<Duration> slept;
  var now = DateTime.utc(2026, 12, 21, 9);

  OsmTravelProvider make(
    http.Response Function(http.Request r) answer, {
    String geo = '',
    String route = '',
  }) {
    seen = [];
    slept = [];
    now = DateTime.utc(2026, 12, 21, 9);
    return OsmTravelProvider(
      MockClient((r) async {
        seen.add(r);
        return answer(r);
      }),
      geocodingBase: geo,
      routingBase: route,
      sleep: (d) async {
        slept.add(d);
        now = now.add(d);
      },
      clock: () => now,
    );
  }

  group('finding an address', () {
    test(
      'asks Nominatim, says who is asking, and reads the first answer',
      () async {
        final p = make(
          (r) => json([
            {'lat': '48.8584', 'lon': '2.2945', 'display_name': 'Eiffel Tower'},
          ]),
        );
        final point = await p.geocode('  Eiffel Tower, Paris ');
        expect(point, const GeoPoint(48.8584, 2.2945));
        final r = seen.single;
        expect(r.url.host, 'nominatim.openstreetmap.org');
        expect(r.url.path, '/search');
        expect(r.url.queryParameters, {
          'q': 'Eiffel Tower, Paris',
          'format': 'jsonv2',
          'limit': '1',
        });
        expect(r.headers['user-agent'], startsWith('Sequencer/'));
        expect(
          r.headers['user-agent'],
          isNot(contains('@')),
          reason: 'no personal details are sent',
        );
      },
    );

    test('an address the map does not know gives null, and an empty one asks nothing', () async {
      final p = make((r) => json([]));
      expect(await p.geocode('Nowhere Lane 99'), isNull);
      expect(await p.geocode('   '), isNull);
      expect(seen, hasLength(1));
    });

    test(
      'searches wait at least a second between them and go one at a time',
      () async {
        final p = make(
          (r) => json([
            {'lat': '1', 'lon': '2'},
          ]),
        );
        await Future.wait([p.geocode('a'), p.geocode('b'), p.geocode('c')]);
        expect(seen.map((r) => r.url.queryParameters['q']), ['a', 'b', 'c']);
        expect(slept, hasLength(2));
        expect(
          slept.every((d) => d >= const Duration(milliseconds: 999)),
          isTrue,
        );
      },
    );

    test('a server of your own is used when one is set', () async {
      final p = make(
        (r) => json([
          {'lat': '1', 'lon': '2'},
        ]),
        geo: 'https://geo.example.org/',
      );
      await p.geocode('x');
      expect(
        seen.single.url.toString(),
        startsWith('https://geo.example.org/search?'),
      );
    });

    test('problems are explained', () async {
      var status = 429;
      final p = make(
        (r) => status == 200
            ? http.Response('<html>', 200)
            : http.Response('', status),
      );
      await expectLater(
        p.geocode('a'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('slow down'),
          ),
        ),
      );
      status = 503;
      await expectLater(
        p.geocode('b'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('503'),
          ),
        ),
      );
      status = 200;
      await expectLater(
        p.geocode('c'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('unreadable'),
          ),
        ),
      );
      final offline = OsmTravelProvider(
        MockClient((r) async => throw http.ClientException('no route to host')),
        sleep: (_) async {},
      );
      await expectLater(
        offline.geocode('d'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('Could not reach'),
          ),
        ),
      );
    });
  });

  group('travel times', () {
    const home = GeoPoint(53.80, -1.55);
    const office = GeoPoint(53.79, -1.54);
    const gym = GeoPoint(53.81, -1.56);

    Map<String, dynamic> table() => {
      'code': 'Ok',
      'durations': [
        [0, 601.2, 1200],
        [610, 0, null],
        [1195.5, 800, 0],
      ],
      'distances': [
        [0, 5000, 9000],
        [5100, 0, null],
        [9100, 6000, 0],
      ],
    };

    test('one table request covers every pair, with longitude first', () async {
      final p = make((r) => json(table()));
      final t = await p.matrix([home, office, gym], 0);
      expect(seen, hasLength(1));
      final r = seen.single;
      expect(r.url.host, 'routing.openstreetmap.de');
      expect(
        r.url.path,
        '/routed-car/table/v1/driving/-1.55,53.8;-1.54,53.79;-1.56,53.81',
      );
      expect(r.url.queryParameters['annotations'], 'duration,distance');
      expect(r.headers['user-agent'], startsWith('Sequencer/'));
      expect(t[0][1]!.seconds, 601.2);
      expect(t[0][1]!.minutes, 11, reason: 'rounded up');
      expect(t[0][1]!.meters, 5000);
      expect(t[2][0]!.minutes, 20);
      expect(t[1][2], isNull, reason: 'no route');
      expect(t[0][0]!.minutes, 1, reason: 'never zero');
    });

    test(
      'walking and cycling use the foot and bike data of the public server',
      () async {
        final p = make((r) => json(table()));
        await p.matrix([home, office, gym], 2);
        await p.matrix([home, office, gym], 3);
        expect(seen[0].url.path, startsWith('/routed-foot/table/v1/foot/'));
        expect(seen[1].url.path, startsWith('/routed-bike/table/v1/bike/'));
      },
    );

    test(
      'a server of your own is asked for driving, walking or cycling',
      () async {
        final p = make((r) => json(table()), route: 'https://osrm.example.org');
        await p.matrix([home, office, gym], 0);
        await p.matrix([home, office, gym], 2);
        await p.matrix([home, office, gym], 3);
        expect(seen.map((r) => r.url.path.split('/').take(4).join('/')), [
          '/table/v1/driving',
          '/table/v1/walking',
          '/table/v1/cycling',
        ]);
        expect(seen.every((r) => r.url.host == 'osrm.example.org'), isTrue);
      },
    );

    test(
      'public transport is not supported and is refused before any request',
      () async {
        final p = make((r) => json(table()));
        expect(
          [for (var m = 0; m < 4; m++) p.supports(m)],
          [true, false, true, true],
        );
        expect(() => p.matrix([home, office], 1), throwsArgumentError);
        expect(seen, isEmpty);
      },
    );

    test('a table without distances still works', () async {
      final p = make(
        (r) => json({
          'code': 'Ok',
          'durations': [
            [0, 60],
            [60, 0],
          ],
        }),
      );
      final t = await p.matrix([home, office], 0);
      expect(t[0][1]!.meters, isNull);
      expect(t[0][1]!.minutes, 1);
    });

    test(
      'fewer than two points need no request, too many are refused',
      () async {
        final p = make((r) => json(table()));
        expect((await p.matrix([home], 0)).single.single!.seconds, 0);
        expect(seen, isEmpty);
        await expectLater(
          p.matrix([for (var i = 0; i < 81; i++) home], 0),
          throwsA(isA<TravelProviderException>()),
        );
      },
    );

    test('problems are explained', () async {
      var answer = http.Response('', 429);
      final p = make((r) => answer);
      await expectLater(
        p.matrix([home, office], 0),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('slow down'),
          ),
        ),
      );
      answer = json({
        'code': 'InvalidQuery',
        'message': 'Coordinates are invalid',
      });
      await expectLater(
        p.matrix([home, office], 0),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('Coordinates are invalid'),
          ),
        ),
      );
      answer = json({
        'code': 'Ok',
        'durations': [
          [0],
        ],
      });
      await expectLater(
        p.matrix([home, office], 0),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('wrong size'),
          ),
        ),
      );
      answer = http.Response('nope', 200);
      await expectLater(
        p.matrix([home, office], 0),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('unreadable'),
          ),
        ),
      );
    });
  });
}
