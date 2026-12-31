/// Travel times between places, with the user's long-trip rules.
library;

/// Slots of travel between places when nothing better is known:
/// home, office, gym, other.
const List<List<int>> defaultTravelSlots = [
  [0, 1, 1, 2],
  [1, 0, 1, 2],
  [1, 1, 0, 2],
  [2, 2, 2, 0],
];

const int _slotMinutes = 30;

/// How a travel mode is addressed: drive, transit, walk, bike.
const List<String> travelModes = ['drive', 'transit', 'walk', 'bike'];

/// A place pair and the way of travelling between them.
class TravelKey {
  const TravelKey(this.from, this.to, this.mode);

  final int from;
  final int to;
  final int mode;

  @override
  bool operator ==(Object other) =>
      other is TravelKey &&
      other.from == from &&
      other.to == to &&
      other.mode == mode;

  @override
  int get hashCode => Object.hash(from, to, mode);

  @override
  String toString() => 'TravelKey($from -> $to, ${travelModes[mode]})';
}

/// What to do about a trip longer than the ask limit.
enum TravelPolicy { full, fixed, none }

/// The user's answer for one long trip.
class TravelRule {
  const TravelRule(this.policy, {this.fixedMinutes = 0});

  final TravelPolicy policy;
  final int fixedMinutes;
}

/// Where a travel time came from.
enum TravelSource { provider, estimate, fixed }

/// Travel minutes per place pair, already fetched and cached by the caller.
///
/// A trip longer than [askOverMinutes] needs a [TravelRule] before it is
/// scheduled around. Pairs without a provided time fall back to the default
/// matrix and are marked as estimates.
class TravelTimes {
  const TravelTimes({
    this.minutes = const {},
    this.rules = const {},
    this.askOverMinutes = 90,
  });

  final Map<TravelKey, int> minutes;
  final Map<TravelKey, TravelRule> rules;
  final int askOverMinutes;

  int _raw(TravelKey k) {
    final known = minutes[k];
    if (known != null) return known;
    final n = defaultTravelSlots.length;
    final slots = k.from < n && k.to < n ? defaultTravelSlots[k.from][k.to] : 2;
    return slots * _slotMinutes;
  }

  /// Minutes to reserve for the trip, after any user rule. Zero for the same
  /// place.
  int effectiveMinutes(int from, int to, int mode) {
    if (from == to || from < 0 || to < 0) return 0;
    final k = TravelKey(from, to, mode);
    final rule = rules[k];
    if (rule != null) {
      return switch (rule.policy) {
        TravelPolicy.full => _raw(k),
        TravelPolicy.fixed => rule.fixedMinutes,
        TravelPolicy.none => 0,
      };
    }
    return _raw(k);
  }

  /// Slots to reserve: minutes rounded up to whole slots.
  int slots(int from, int to, int mode) {
    final m = effectiveMinutes(from, to, mode);
    return (m + _slotMinutes - 1) ~/ _slotMinutes;
  }

  TravelSource sourceOf(int from, int to, int mode) {
    final k = TravelKey(from, to, mode);
    if (rules[k]?.policy == TravelPolicy.fixed) return TravelSource.fixed;
    return minutes.containsKey(k)
        ? TravelSource.provider
        : TravelSource.estimate;
  }

  /// True when the trip is longer than the limit and has no rule yet.
  bool needsDecision(int from, int to, int mode) {
    if (from == to || from < 0 || to < 0) return false;
    final k = TravelKey(from, to, mode);
    return !rules.containsKey(k) && _raw(k) > askOverMinutes;
  }

  /// Every long trip without a rule among [places] and [modes].
  List<TravelKey> pending(Iterable<int> places, Iterable<int> modes) {
    final ps = places.toSet().toList()..sort();
    final ms = modes.toSet().toList()..sort();
    return [
      for (final a in ps)
        for (final b in ps)
          for (final m in ms)
            if (needsDecision(a, b, m)) TravelKey(a, b, m),
    ];
  }

  TravelTimes withRule(TravelKey key, TravelRule rule) => TravelTimes(
    minutes: minutes,
    rules: {...rules, key: rule},
    askOverMinutes: askOverMinutes,
  );
}
