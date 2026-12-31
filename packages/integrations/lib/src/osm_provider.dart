/// Travel times from OpenStreetMap services.
library;

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'travel_provider.dart';

/// Looks up addresses with Nominatim and travel times with an OSRM server.
///
/// Both services are run by volunteers, so the usage rules are kept: requests
/// say what app they come from, address searches are at most one a second and
/// go one at a time, and travel times for all places are asked for in a single
/// table request, not trip by trip. Public transport is not something OSRM
/// can plan, so that mode is not supported here.
///
/// With no routing address given, the public server at routing.openstreetmap.de
/// is used, which has separate car, foot and bike data. With an address of your
/// own, every mode is asked of that server as driving, walking or cycling, so
/// a server that holds one profile gives that profile's time for every mode.
class OsmTravelProvider implements MapService {
  OsmTravelProvider(
    this._http, {
    String geocodingBase = '',
    String routingBase = '',
    this.userAgent = 'Sequencer/0.1 (personal planner)',
    this.minGap = const Duration(seconds: 1),
    Future<void> Function(Duration)? sleep,
    DateTime Function()? clock,
  }) : _geo = _trim(geocodingBase.isEmpty ? defaultGeocoding : geocodingBase),
       _route = _trim(routingBase.isEmpty ? defaultRouting : routingBase),
       _customRoute = routingBase.isNotEmpty,
       _sleep = sleep ?? ((d) => Future<void>.delayed(d)),
       _now = clock ?? (() => DateTime.now().toUtc());

  static const defaultGeocoding = 'https://nominatim.openstreetmap.org';
  static const defaultRouting = 'https://routing.openstreetmap.de';

  /// The most points one table request may hold.
  static const maxPoints = 80;

  static String _trim(String s) =>
      s.endsWith('/') ? s.substring(0, s.length - 1) : s;

  final http.Client _http;
  final String _geo;
  final String _route;
  final bool _customRoute;
  final String userAgent;
  final Duration minGap;
  final Future<void> Function(Duration) _sleep;
  final DateTime Function() _now;
  Future<void> _queue = Future.value();
  DateTime? _lastSearch;

  @override
  String get name => 'osm';

  /// Drive, walk and bike. Index 1 is public transport.
  @override
  bool supports(int mode) => mode == 0 || mode == 2 || mode == 3;

  Map<String, String> get _headers => {
    'user-agent': userAgent,
    'accept': 'application/json',
  };

  /// Runs [job] after every earlier job, so searches go one at a time.
  Future<T> _one<T>(Future<T> Function() job) {
    final done = Completer<T>();
    _queue = _queue.then((_) async {
      try {
        done.complete(await job());
      } on Object catch (e, st) {
        done.completeError(e, st);
      }
    });
    return done.future;
  }

  Never _fail(http.Response r, String what) {
    if (r.statusCode == 429) {
      throw TravelProviderException(
        'The $what server asked us to slow down. Try again in a little while.',
      );
    }
    throw TravelProviderException('The $what server answered ${r.statusCode}.');
  }

  @override
  Future<GeoPoint?> geocode(String address) {
    final q = address.trim();
    if (q.isEmpty) return Future.value();
    return _one(() async {
      final last = _lastSearch;
      if (last != null) {
        final wait = minGap - _now().difference(last);
        if (wait > Duration.zero) await _sleep(wait);
      }
      _lastSearch = _now();
      final http.Response r;
      try {
        r = await _http.get(
          Uri.parse('$_geo/search').replace(
            queryParameters: {'q': q, 'format': 'jsonv2', 'limit': '1'},
          ),
          headers: _headers,
        );
      } on Object {
        throw const TravelProviderException(
          'Could not reach the address search server.',
        );
      }
      if (r.statusCode != 200) _fail(r, 'address search');
      final List<dynamic> found;
      try {
        found = jsonDecode(r.body) as List<dynamic>;
      } on Object {
        throw const TravelProviderException(
          'The address search server sent something unreadable.',
        );
      }
      if (found.isEmpty) return null;
      final first = found.first as Map<String, dynamic>;
      final lat = double.tryParse('${first['lat']}');
      final lng = double.tryParse('${first['lon']}');
      return lat == null || lng == null ? null : GeoPoint(lat, lng);
    });
  }

  ({String prefix, String profile}) _profile(int mode) {
    if (_customRoute) {
      return (
        prefix: '',
        profile: const {0: 'driving', 2: 'walking', 3: 'cycling'}[mode]!,
      );
    }
    return switch (mode) {
      0 => (prefix: '/routed-car', profile: 'driving'),
      2 => (prefix: '/routed-foot', profile: 'foot'),
      _ => (prefix: '/routed-bike', profile: 'bike'),
    };
  }

  @override
  Future<List<List<TravelEstimate?>>> matrix(
    List<GeoPoint> points,
    int mode,
  ) async {
    if (!supports(mode)) {
      throw ArgumentError('OpenStreetMap cannot plan this kind of trip');
    }
    if (points.length < 2) {
      return [
        for (final _ in points) [const TravelEstimate(seconds: 0, meters: 0)],
      ];
    }
    if (points.length > maxPoints) {
      throw const TravelProviderException('Too many places for one request.');
    }
    final p = _profile(mode);
    final coords = points.map((x) => '${x.lng},${x.lat}').join(';');
    final http.Response r;
    try {
      r = await _http.get(
        Uri.parse('$_route${p.prefix}/table/v1/${p.profile}/$coords')
            .replace(queryParameters: {'annotations': 'duration,distance'}),
        headers: _headers,
      );
    } on Object {
      throw const TravelProviderException(
        'Could not reach the routing server.',
      );
    }
    if (r.statusCode != 200) _fail(r, 'routing');
    final Map<String, dynamic> body;
    try {
      body = jsonDecode(r.body) as Map<String, dynamic>;
    } on Object {
      throw const TravelProviderException(
        'The routing server sent something unreadable.',
      );
    }
    if (body['code'] != 'Ok') {
      throw TravelProviderException(
        'The routing server said: ${body['message'] ?? body['code']}',
      );
    }
    final durations = body['durations'] as List<dynamic>?;
    final distances = body['distances'] as List<dynamic>?;
    if (durations == null || durations.length != points.length) {
      throw const TravelProviderException(
        'The routing server sent a table of the wrong size.',
      );
    }
    return [
      for (var i = 0; i < points.length; i++)
        [
          for (var j = 0; j < points.length; j++)
            if ((durations[i] as List<dynamic>)[j] == null)
              null
            else
              TravelEstimate(
                seconds: ((durations[i] as List<dynamic>)[j] as num).toDouble(),
                meters:
                    distances == null ||
                        (distances[i] as List<dynamic>)[j] == null
                    ? null
                    : ((distances[i] as List<dynamic>)[j] as num).toDouble(),
              ),
        ],
    ];
  }
}
