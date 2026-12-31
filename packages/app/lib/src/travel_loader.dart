/// Building the travel table from stored rules and fetched times.
library;

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

/// The cache bucket used until times depend on the time of day.
const String travelBucket = TravelRepository.bucket;

/// Reads the user's long-trip rules and the fetched times, and numbers the
/// places as the settings list them.
class TravelLoader {
  TravelLoader(SequencerDatabase db)
    : _places = PlacesRepository(db),
      _travel = TravelRepository(db);

  final PlacesRepository _places;
  final TravelRepository _travel;

  Future<TravelTimes> load(
    Settings settings,
    DateTime now, {
    Duration maxAge = const Duration(days: 7),
  }) async {
    final stored = await _places.all();
    final idByIndex = <int, int>{};
    final indexById = <int, int>{};
    for (var i = 0; i < settings.places.length; i++) {
      final match = stored
          .where((p) => p.name == settings.places[i].name)
          .firstOrNull;
      if (match != null) {
        idByIndex[i] = match.id;
        indexById[match.id] = i;
      }
    }

    final rules = <TravelKey, TravelRule>{};
    for (final r in await _travel.rules()) {
      final from = indexById[r.fromPlace];
      final to = indexById[r.toPlace];
      if (from == null || to == null) continue;
      rules[TravelKey(from, to, r.mode)] = TravelRule(switch (r.policy) {
        TravelPolicyKind.full => TravelPolicy.full,
        TravelPolicyKind.fixed => TravelPolicy.fixed,
        TravelPolicyKind.none => TravelPolicy.none,
      }, fixedMinutes: r.fixedMinutes);
    }

    final cached = await _travel.fresh(maxAge: maxAge, now: now);
    final minutes = <TravelKey, int>{};
    for (final a in idByIndex.entries) {
      for (final b in idByIndex.entries) {
        if (a.key == b.key) continue;
        for (var mode = 0; mode < travelModes.length; mode++) {
          final row =
              cached[TravelRepository.cacheKey(
                a.value,
                b.value,
                mode,
                travelBucket,
              )];
          if (row != null) minutes[TravelKey(a.key, b.key, mode)] = row.minutes;
        }
      }
    }
    return TravelTimes(
      minutes: minutes,
      rules: rules,
      askOverMinutes: settings.askOverMin,
    );
  }
}
