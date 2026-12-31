/// Travel times from Google Maps Platform.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'travel_provider.dart';

/// Looks up addresses with the Geocoding API and times trips with the Routes
/// API's route matrix, which is the only provider here that plans public
/// transport.
///
/// The key is the user's own. It is sent only to Google, and no message made
/// here contains it, because the HTTP errors that mention the address of a
/// request would.
class GoogleMapsProvider implements MapService {
  GoogleMapsProvider(
    this._http,
    this._key, {
    this.geocodingUrl = 'https://maps.googleapis.com/maps/api/geocode/json',
    this.matrixUrl =
        'https://routes.googleapis.com/distanceMatrix/v2:computeRouteMatrix',
  });

  /// Origins times destinations one request may hold: 625 for most modes and
  /// 100 for transit.
  static const maxElements = 625;
  static const maxTransitElements = 100;

  /// Cost of every request grows with the number of elements, so a matrix of
  /// more places than this is refused.
  static const maxPoints = 50;

  static const _modes = ['DRIVE', 'TRANSIT', 'WALK', 'BICYCLE'];

  final http.Client _http;
  final String _key;
  final String geocodingUrl;
  final String matrixUrl;

  @override
  String get name => 'google';

  @override
  bool supports(int mode) => mode >= 0 && mode < _modes.length;

  TravelProviderException _refused(http.Response r, String what) {
    String? detail;
    try {
      var body = jsonDecode(r.body);
      if (body is List<dynamic> && body.isNotEmpty) body = body.first;
      if (body is Map<String, dynamic>) {
        final error = body['error'];
        detail = error is Map<String, dynamic>
            ? error['message'] as String?
            : body['error_message'] as String?;
      }
    } on Object {
      detail = null;
    }
    if (r.statusCode == 429) {
      return TravelProviderException(
        'Google Maps said the $what limit was reached. Try again later.',
      );
    }
    if (r.statusCode == 400 || r.statusCode == 401 || r.statusCode == 403) {
      return TravelProviderException(
        'Google Maps refused the $what request${detail == null ? '' : ': $detail'}. Check the key, and that the Geocoding and Routes APIs are turned on for it.',
      );
    }
    return TravelProviderException(
      'Google Maps answered ${r.statusCode} to the $what request.',
    );
  }

  @override
  Future<GeoPoint?> geocode(String address) async {
    final q = address.trim();
    if (q.isEmpty) return null;
    final http.Response r;
    try {
      r = await _http.get(
        Uri.parse(geocodingUrl)
            .replace(queryParameters: {'address': q, 'key': _key}),
      );
    } on Object {
      throw const TravelProviderException('Could not reach Google Maps.');
    }
    if (r.statusCode != 200) throw _refused(r, 'address');
    final Map<String, dynamic> body;
    try {
      body = jsonDecode(r.body) as Map<String, dynamic>;
    } on Object {
      throw const TravelProviderException(
        'Google Maps sent something unreadable.',
      );
    }
    switch (body['status']) {
      case 'OK':
        final results = body['results'] as List<dynamic>? ?? const [];
        if (results.isEmpty) return null;
        final loc =
            ((results.first as Map<String, dynamic>)['geometry']
                    as Map<String, dynamic>?)?['location']
                as Map<String, dynamic>?;
        final lat = (loc?['lat'] as num?)?.toDouble();
        final lng = (loc?['lng'] as num?)?.toDouble();
        return lat == null || lng == null ? null : GeoPoint(lat, lng);
      case 'ZERO_RESULTS':
        return null;
      case 'OVER_QUERY_LIMIT' || 'OVER_DAILY_LIMIT':
        throw const TravelProviderException(
          'Google Maps said the address limit was reached. Try again later.',
        );
      default:
        final why = body['error_message'];
        throw TravelProviderException(
          'Google Maps refused the address request${why == null ? '' : ': $why'}. Check the key, and that the Geocoding API is turned on for it.',
        );
    }
  }

  Map<String, dynamic> _waypoint(GeoPoint p) => {
    'waypoint': {
      'location': {
        'latLng': {'latitude': p.lat, 'longitude': p.lng},
      },
    },
  };

  @override
  Future<List<List<TravelEstimate?>>> matrix(
    List<GeoPoint> points,
    int mode,
  ) async {
    if (!supports(mode)) {
      throw ArgumentError('Google Maps cannot plan this kind of trip');
    }
    final n = points.length;
    if (n < 2) {
      return [
        for (final _ in points) [const TravelEstimate(seconds: 0, meters: 0)],
      ];
    }
    if (n > maxPoints) {
      throw const TravelProviderException('Too many places for one request.');
    }
    final limit = mode == 1 ? maxTransitElements : maxElements;
    final side = math.sqrt(limit).floor();
    final out = [
      for (var i = 0; i < n; i++) List<TravelEstimate?>.filled(n, null),
    ];
    for (var i = 0; i < n; i++) {
      out[i][i] = const TravelEstimate(seconds: 0, meters: 0);
    }
    for (var o = 0; o < n; o += side) {
      for (var d = 0; d < n; d += side) {
        final oEnd = math.min(o + side, n);
        final dEnd = math.min(d + side, n);
        await _block(points, mode, o, oEnd, d, dEnd, out);
      }
    }
    return out;
  }

  Future<void> _block(
    List<GeoPoint> points,
    int mode,
    int o0,
    int o1,
    int d0,
    int d1,
    List<List<TravelEstimate?>> out,
  ) async {
    final body = {
      'origins': [for (var i = o0; i < o1; i++) _waypoint(points[i])],
      'destinations': [for (var j = d0; j < d1; j++) _waypoint(points[j])],
      'travelMode': _modes[mode],
      if (mode == 0) 'routingPreference': 'TRAFFIC_UNAWARE',
    };
    final http.Response r;
    try {
      r = await _http.post(
        Uri.parse(matrixUrl),
        headers: {
          'content-type': 'application/json',
          'x-goog-api-key': _key,
          'x-goog-fieldmask': 'originIndex,destinationIndex,duration,distanceMeters,status,condition',
        },
        body: jsonEncode(body),
      );
    } on Object {
      throw const TravelProviderException('Could not reach Google Maps.');
    }
    if (r.statusCode != 200) throw _refused(r, 'route');
    final List<dynamic> elements;
    try {
      final decoded = jsonDecode(r.body);
      elements = decoded is List<dynamic> ? decoded : [decoded];
    } on Object {
      throw const TravelProviderException(
        'Google Maps sent something unreadable.',
      );
    }
    for (final e in elements) {
      if (e is! Map<String, dynamic>) continue;
      final i = e['originIndex'] as int? ?? 0;
      final j = e['destinationIndex'] as int? ?? 0;
      if (i < 0 || j < 0 || i >= o1 - o0 || j >= d1 - d0) continue;
      final status = e['status'];
      final failed =
          status is Map<String, dynamic> &&
          status.isNotEmpty &&
          (status['code'] ?? 0) != 0;
      final seconds = _seconds(e['duration']);
      if (failed || e['condition'] == 'ROUTE_NOT_FOUND' || seconds == null) {
        continue;
      }
      if (o0 + i == d0 + j) continue;
      out[o0 + i][d0 + j] = TravelEstimate(
        seconds: seconds,
        meters: (e['distanceMeters'] as num?)?.toDouble(),
      );
    }
  }

  /// Google writes durations as seconds with an `s`, such as `1234s`.
  static double? _seconds(Object? v) {
    if (v is! String || !v.endsWith('s')) return null;
    return double.tryParse(v.substring(0, v.length - 1));
  }
}
