/// Travel blocks between consecutive items in different places.
library;

import 'grid.dart';
import 'sim.dart';
import 'slot_rules.dart';
import 'solver.dart';
import 'travel.dart';

/// The id of the start of the day in a [TravelBlock]'s `fromId`.
const String homeId = 'home';

/// A trip to place on the calendar.
///
/// [fromId] and [toId] name the items either side. A block ends when the next
/// item starts. [infeasible] is true when the gap is too short, which can only
/// happen between two fixed events.
class TravelBlock {
  const TravelBlock({
    required this.fromId,
    required this.toId,
    required this.chunk,
    required this.minutes,
    required this.mode,
    required this.source,
    this.infeasible = false,
  });

  final String fromId;
  final String toId;
  final Chunk chunk;
  final int minutes;
  final int mode;
  final TravelSource source;
  final bool infeasible;

  String get key => '$fromId>$toId';

  @override
  bool operator ==(Object other) =>
      other is TravelBlock &&
      other.key == key &&
      other.chunk == chunk &&
      other.minutes == minutes;

  @override
  int get hashCode => Object.hash(key, chunk, minutes);
}

class _Segment {
  _Segment(this.id, this.start, this.end, this.place, this.mode);

  final String id;
  final int start;
  final int end;
  final int place;
  final int mode;
}

/// Finds the trips needed between consecutive items on each day.
///
/// Fixed events are the occupied slots of the proposal's world that no item
/// uses; each contiguous run at one place is one event. A trip is skipped
/// when the user's rule for that pair is "none". With [homePlace], the first
/// item of each day also gets a trip from there, which is infeasible when it
/// would start before the day does (see [SlotRules.dayStartSlot]).
List<TravelBlock> planTravel(
  Proposal proposal,
  TravelTimes times, {
  int? homePlace,
  SlotRules? rules,
}) {
  final owned = List<bool>.filled(nSlots, false);
  final segments = <_Segment>[];
  for (final item in proposal.items) {
    for (final c in item.placed) {
      for (var s = c.start; s < c.end; s++) {
        owned[s] = true;
      }
      segments.add(
        _Segment(item.id, c.start, c.end, item.task.place, item.task.mode),
      );
    }
  }
  final w = proposal.world;
  var s = 0;
  while (s < nSlots) {
    if (!w.busy[s] || owned[s]) {
      s++;
      continue;
    }
    var e = s + 1;
    while (e < nSlots &&
        w.busy[e] &&
        !owned[e] &&
        w.placeAt[e] == w.placeAt[s] &&
        e ~/ slotsPerDay == s ~/ slotsPerDay) {
      e++;
    }
    segments.add(_Segment('event@$s', s, e, w.placeAt[s], w.modeAt[s]));
    s = e;
  }
  segments.sort((a, b) => a.start.compareTo(b.start));

  final blocks = <TravelBlock>[];
  if (homePlace != null) {
    final seen = <int>{};
    for (final b in segments) {
      final day = b.start ~/ slotsPerDay;
      if (!seen.add(day) || b.place == homePlace) continue;
      final slots = times.slots(homePlace, b.place, b.mode);
      if (slots == 0) continue;
      final dayStart = day * slotsPerDay + (rules?.dayStartSlot(day) ?? 0);
      blocks.add(
        TravelBlock(
          fromId: homeId,
          toId: b.id,
          chunk: Chunk(b.start - slots, slots),
          minutes: times.effectiveMinutes(homePlace, b.place, b.mode),
          mode: b.mode,
          source: times.sourceOf(homePlace, b.place, b.mode),
          infeasible: b.start - slots < dayStart,
        ),
      );
    }
  }
  for (var i = 0; i + 1 < segments.length; i++) {
    final a = segments[i];
    final b = segments[i + 1];
    if (a.start ~/ slotsPerDay != b.start ~/ slotsPerDay ||
        a.place == b.place) {
      continue;
    }
    final minutes = times.effectiveMinutes(a.place, b.place, b.mode);
    final slots = times.slots(a.place, b.place, b.mode);
    if (slots == 0) continue;
    final gap = b.start - a.end;
    blocks.add(
      TravelBlock(
        fromId: a.id,
        toId: b.id,
        chunk: Chunk(b.start - slots, slots),
        minutes: minutes,
        mode: b.mode,
        source: times.sourceOf(a.place, b.place, b.mode),
        infeasible: gap < slots,
      ),
    );
  }
  return blocks;
}

/// What changes between two travel plans.
class TravelDiff {
  const TravelDiff(this.added, this.removed, this.unchanged);

  final List<TravelBlock> added;
  final List<TravelBlock> removed;
  final List<TravelBlock> unchanged;
}

/// Compares the travel blocks already on the calendar with a new plan.
///
/// A block that moved or changed length is reported as removed and added.
TravelDiff diffTravel(List<TravelBlock> before, List<TravelBlock> after) {
  final added = [
    for (final b in after)
      if (!before.contains(b)) b,
  ];
  final removed = [
    for (final b in before)
      if (!after.contains(b)) b,
  ];
  final unchanged = [
    for (final b in after)
      if (before.contains(b)) b,
  ];
  return TravelDiff(added, removed, unchanged);
}
