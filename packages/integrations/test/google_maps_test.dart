import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sequencer_integrations/sequencer_integrations.dart';
import 'package:test/test.dart';

http.Response json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  const key = 'AIzaSECRETKEY';
  late List<http.Request> seen;

  GoogleMapsProvider make(http.Response Function(http.Request r) answer) {
    seen = [];
    return GoogleMapsProvider(
      MockClient((r) async {
        seen.add(r);
        return answer(r);
      }),
      key,
    );
  }

  /// Answers a matrix request the way Google does: one element per pair,
  /// taking `10 * (origin + 1) + destination` minutes, and nothing for the
  /// pairs in [missing].
  http.Response matrixAnswer(
    http.Request r, {
    Set<(int, int)> missing = const {},
    bool includeSame = true,
  }) {
    final body = jsonDecode(r.body) as Map<String, dynamic>;
    final o = (body['origins'] as List).length;
    final d = (body['destinations'] as List).length;
    return json([
      for (var i = 0; i < o; i++)
        for (var j = 0; j < d; j++)
          if (!missing.contains((i, j)))
            {
              'originIndex': i,
              'destinationIndex': j,
              'status': <String, dynamic>{},
              'condition': 'ROUTE_EXISTS',
              'duration': '${(10 * (i + 1) + j) * 60}s',
              'distanceMeters': 1000 * (i + 1) + j,
            }
          else
            {
              'originIndex': i,
              'destinationIndex': j,
              'condition': 'ROUTE_NOT_FOUND',
            },
    ]);
  }

  const points = [GeoPoint(1, 1), GeoPoint(2, 2), GeoPoint(3, 3)];

  group('geocode', () {
    test('reads the first result and sends the key as a parameter', () async {
      final g = make(
        (r) => json({
          'status': 'OK',
          'results': [
            {
              'geometry': {
                'location': {'lat': 48.8584, 'lng': 2.2945},
              },
            },
          ],
        }),
      );
      expect(
        await g.geocode(' Eiffel Tower '),
        const GeoPoint(48.8584, 2.2945),
      );
      expect(seen.single.url.queryParameters, {
        'address': 'Eiffel Tower',
        'key': key,
      });
    });

    test('an address Google does not know is not an error', () async {
      expect(
        await make((r) => json({'status': 'ZERO_RESULTS', 'results': []}))
            .geocode('Nowhere at all'),
        isNull,
      );
    });

    test('an empty address asks nothing', () async {
      final g = make((r) => json({}));
      expect(await g.geocode('  '), isNull);
      expect(seen, isEmpty);
    });

    test('a refused key is explained, with Google\'s reason', () async {
      final g = make(
        (r) => json({
          'status': 'REQUEST_DENIED',
          'error_message': 'The provided API key is invalid.',
        }),
      );
      await expectLater(
        g.geocode('x'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            allOf(
              contains('The provided API key is invalid.'),
              contains('Geocoding API'),
            ),
          ),
        ),
      );
    });

    test('the limit being reached is explained', () async {
      final g = make((r) => json({'status': 'OVER_QUERY_LIMIT'}));
      await expectLater(
        g.geocode('x'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('limit'),
          ),
        ),
      );
    });

    test('an HTTP failure never repeats the key', () async {
      final offline = GoogleMapsProvider(
        MockClient((r) async => throw http.ClientException('failed', r.url)),
        key,
      );
      await expectLater(
        offline.geocode('x'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            allOf(contains('Could not reach'), isNot(contains(key))),
          ),
        ),
      );
      final denied = make((r) => http.Response('nope', 403));
      await expectLater(
        denied.geocode('x'),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            isNot(contains(key)),
          ),
        ),
      );
    });

    test('unreadable answers are reported', () async {
      await expectLater(
        make((r) => http.Response('<html>', 200)).geocode('x'),
        throwsA(isA<TravelProviderException>()),
      );
    });
  });

  group('matrix', () {
    test('every way of travelling is supported, including transit', () {
      final g = make((r) => json([]));
      expect([for (var m = 0; m < 4; m++) g.supports(m)], everyElement(isTrue));
      expect(g.supports(4), isFalse);
      expect(g.name, 'google');
    });

    test(
      'asks for each mode by its Google name, with the key in a header',
      () async {
        final g = make((r) => matrixAnswer(r));
        for (var m = 0; m < 4; m++) {
          await g.matrix(points, m);
        }
        expect(seen.map((r) => (jsonDecode(r.body) as Map)['travelMode']), [
          'DRIVE',
          'TRANSIT',
          'WALK',
          'BICYCLE',
        ]);
        for (final r in seen) {
          expect(r.headers['x-goog-api-key'], key);
          expect(
            r.headers['x-goog-fieldmask'],
            contains('status'),
            reason: 'without status every element looks fine',
          );
          expect(r.url.toString(), isNot(contains(key)));
          expect(r.method, 'POST');
        }
        expect(
          (jsonDecode(seen.first.body) as Map)['routingPreference'],
          'TRAFFIC_UNAWARE',
        );
        expect(
          (jsonDecode(seen[1].body) as Map).containsKey('routingPreference'),
          isFalse,
        );
      },
    );

    test('sends the places as latitude and longitude waypoints', () async {
      final g = make((r) => matrixAnswer(r));
      await g.matrix(const [GeoPoint(51.5, -0.12), GeoPoint(53.8, -1.55)], 0);
      final body = jsonDecode(seen.single.body) as Map<String, dynamic>;
      expect(body['origins'][0], {
        'waypoint': {
          'location': {
            'latLng': {'latitude': 51.5, 'longitude': -0.12},
          },
        },
      });
      expect((body['destinations'] as List).length, 2);
    });

    test('reads durations written with an s, and the distance', () async {
      final m = await make((r) => matrixAnswer(r)).matrix(points, 0);
      expect(m[0][1]!.seconds, 11 * 60);
      expect(m[1][2]!.minutes, 22);
      expect(m[2][0]!.meters, 3000);
    });

    test('a place to itself takes no time, whatever Google says', () async {
      final m = await make((r) => matrixAnswer(r)).matrix(points, 0);
      for (var i = 0; i < 3; i++) {
        expect(m[i][i]!.seconds, 0);
      }
    });

    test(
      'a pair with no route is null, as is one with a failed status',
      () async {
        final g = make((r) => matrixAnswer(r, missing: {(0, 2)}));
        final m = await g.matrix(points, 1);
        expect(m[0][2], isNull);
        expect(m[0][1], isNotNull);
        final failed = make(
          (r) => json([
            {
              'originIndex': 0,
              'destinationIndex': 1,
              'status': {'code': 5, 'message': 'not found'},
              'duration': '60s',
            },
          ]),
        );
        expect((await failed.matrix(points.take(2).toList(), 0))[0][1], isNull);
      },
    );

    test('an error sent as a list, which is how the Routes API sends one, is still explained', () async {
      final g = make(
        (r) => json([
          {
            'error': {
              'code': 400,
              'message': 'API key not valid. Please pass a valid API key.',
            },
          },
        ], 400),
      );
      await expectLater(
        g.matrix(points, 0),
        throwsA(
          isA<TravelProviderException>().having(
            (e) => e.message,
            'message',
            contains('API key not valid'),
          ),
        ),
      );
    });

    test(
      'a refused request explains what to check, and never shows the key',
      () async {
        final g = make(
          (r) => json({
            'error': {
              'code': 403,
              'message': 'Routes API has not been used in project 1 before or it is disabled.',
            },
          }, 403),
        );
        await expectLater(
          g.matrix(points, 0),
          throwsA(
            isA<TravelProviderException>().having(
              (e) => e.message,
              'message',
              allOf(
                contains('Routes API has not been used'),
                contains('Check the key'),
                isNot(contains(key)),
              ),
            ),
          ),
        );
        await expectLater(
          make((r) => http.Response('', 429)).matrix(points, 0),
          throwsA(
            isA<TravelProviderException>().having(
              (e) => e.message,
              'm',
              contains('limit'),
            ),
          ),
        );
        final offline = GoogleMapsProvider(
          MockClient((r) async => throw http.ClientException('x', r.url)),
          key,
        );
        await expectLater(
          offline.matrix(points, 0),
          throwsA(
            isA<TravelProviderException>().having(
              (e) => e.message,
              'm',
              isNot(contains(key)),
            ),
          ),
        );
      },
    );

    test('a transit matrix of more than 10 places is split under the limit of 100 elements', () async {
      final twelve = [for (var i = 0; i < 12; i++) GeoPoint(i.toDouble(), 0)];
      final g = make((r) => matrixAnswer(r));
      final m = await g.matrix(twelve, 1);
      expect(seen, hasLength(4));
      for (final r in seen) {
        final b = jsonDecode(r.body) as Map<String, dynamic>;
        expect(
          (b['origins'] as List).length * (b['destinations'] as List).length,
          lessThanOrEqualTo(100),
        );
      }
      expect(m[11][11]!.seconds, 0);
      expect(m[11][0], isNotNull);
      expect(m[0][11], isNotNull);
      for (var i = 0; i < 12; i++) {
        for (var j = 0; j < 12; j++) {
          expect(m[i][j], isNotNull, reason: '$i to $j');
        }
      }
    });

    test('other modes take up to 25 places in one request', () async {
      final g = make((r) => matrixAnswer(r));
      await g.matrix([
        for (var i = 0; i < 25; i++) GeoPoint(i.toDouble(), 0),
      ], 0);
      expect(seen, hasLength(1));
      await g.matrix([
        for (var i = 0; i < 26; i++) GeoPoint(i.toDouble(), 0),
      ], 0);
      expect(seen.length, 1 + 4);
    });

    test('a single place needs no request, and too many are refused', () async {
      final g = make((r) => matrixAnswer(r));
      expect(
        (await g.matrix(const [GeoPoint(1, 1)], 0)).single.single!.seconds,
        0,
      );
      expect(seen, isEmpty);
      await expectLater(
        g.matrix([for (var i = 0; i < 51; i++) GeoPoint(i.toDouble(), 0)], 0),
        throwsA(isA<TravelProviderException>()),
      );
    });
  });
}
