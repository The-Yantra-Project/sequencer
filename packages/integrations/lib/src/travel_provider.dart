/// Where travel times come from.
library;

/// A place on the map.
class GeoPoint {
  const GeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => '$lat,$lng';
}

/// How long one trip takes and how far it is.
class TravelEstimate {
  const TravelEstimate({required this.seconds, this.meters});

  final double seconds;
  final double? meters;

  /// Whole minutes, rounded up, and at least one.
  int get minutes => (seconds / 60).ceil().clamp(1, 1 << 20);
}

/// The map service could not be used: it refused, was unreachable, or sent
/// something unreadable.
class TravelProviderException implements Exception {
  const TravelProviderException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract interface class MapService {
  /// A short name stored with each fetched time, for example `osm`.
  String get name;

  /// Whether this provider can work out trips by [mode], an index into the
  /// travel modes (drive, transit, walk, bike).
  bool supports(int mode);

  /// Finds an address on the map, or null when it is not found.
  Future<GeoPoint?> geocode(String address);

  /// The time from every point to every other by [mode]. `result[i][j]` is the
  /// trip from `points[i]` to `points[j]`, or null when there is no route.
  Future<List<List<TravelEstimate?>>> matrix(List<GeoPoint> points, int mode);
}
