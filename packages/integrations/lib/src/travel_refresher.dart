/// Keeping the travel time cache filled from a map service.
library;

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'travel_provider.dart';

/// What a refresh found and did.
class RefreshReport {
  /// Places that were given coordinates.
  int located = 0;

  /// Places whose address the map did not know.
  final List<String> notFound = [];

  /// Places with no address, so no travel time can be found for them.
  final List<String> noAddress = [];

  /// Trips whose time was stored.
  int fetched = 0;

  /// Trips the map found no route for.
  int unroutable = 0;

  /// Ways of travelling the provider cannot plan.
  final List<int> unsupported = [];

  /// Set when the map service could not be used. Whatever was found before
  /// the problem is kept.
  String? error;

  bool get complete => error == null && notFound.isEmpty && noAddress.isEmpty;
}

/// Fills the travel time cache for every pair of the user's places.
///
/// It runs before planning, never during it, so planning works offline. Times
/// younger than [maxAge] are not asked for again.
class TravelRefresher {
  TravelRefresher(SequencerDatabase db, {this.maxAge = const Duration(days: 7)})
    : _places = PlacesRepository(db),
      _travel = TravelRepository(db);

  final Duration maxAge;
  final PlacesRepository _places;
  final TravelRepository _travel;

  Future<RefreshReport> refresh({
    required MapService provider,
    required Settings settings,
    required Iterable<int> modes,
    required DateTime now,
    bool force = false,
  }) async {
    final report = RefreshReport();
    final stored = {for (final p in await _places.all()) p.name: p};

    final located = <(StoredPlace, GeoPoint)>[];
    for (final setting in settings.places) {
      final row = stored[setting.name];
      if (row == null) continue;
      if (row.row.address.trim().isEmpty) {
        report.noAddress.add(setting.name);
        continue;
      }
      final knownLat = row.row.lat;
      final knownLng = row.row.lng;
      GeoPoint? point = knownLat == null || knownLng == null
          ? null
          : GeoPoint(knownLat, knownLng);
      if (point == null) {
        try {
          final found = await provider.geocode(row.row.address);
          if (found == null) {
            report.notFound.add(setting.name);
            continue;
          }
          point = found;
          await _places.setCoordinates(setting.name, found.lat, found.lng);
          await _travel.clearCacheForPlace(row.id);
          report.located++;
        } on TravelProviderException catch (e) {
          report.error = e.message;
          return report;
        }
      }
      located.add((row, point));
    }
    if (located.length < 2) return report;

    final fresh = await _travel.fresh(maxAge: maxAge, now: now);
    for (final mode in modes.toSet()) {
      if (!provider.supports(mode)) {
        report.unsupported.add(mode);
        continue;
      }
      String key(int i, int j) => TravelRepository.cacheKey(
        located[i].$1.id,
        located[j].$1.id,
        mode,
        TravelRepository.bucket,
      );
      final wanted = [
        for (var i = 0; i < located.length; i++)
          for (var j = 0; j < located.length; j++)
            if (i != j) (i, j),
      ];
      if (!force && wanted.every((p) => fresh.containsKey(key(p.$1, p.$2)))) {
        continue;
      }
      try {
        final table = await provider.matrix([
          for (final l in located) l.$2,
        ], mode);
        for (final (i, j) in wanted) {
          final e = table[i][j];
          if (e == null) {
            report.unroutable++;
            continue;
          }
          await _travel.putCache(
            key(i, j),
            provider.name,
            e.minutes,
            meters: e.meters?.round(),
            now: now,
          );
          report.fetched++;
        }
      } on TravelProviderException catch (e) {
        report.error = e.message;
        return report;
      }
    }
    return report;
  }
}
