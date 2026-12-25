/// Calendar events as fixed occupancy in the week.
library;

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'week_grid.dart';

/// The index of the listed place an event location refers to, or -1.
///
/// A location matches a place by its name, or when it equals or contains the
/// place's address, ignoring case.
int placeOfLocation(String? location, List<PlaceSetting> places) {
  final loc = location?.trim().toLowerCase() ?? '';
  if (loc.isEmpty) return -1;
  for (var i = 0; i < places.length; i++) {
    if (places[i].name.toLowerCase() == loc) return i;
  }
  for (var i = 0; i < places.length; i++) {
    final a = places[i].address.trim().toLowerCase();
    if (a.isNotEmpty && (loc.contains(a) || a.contains(loc))) return i;
  }
  return -1;
}

/// Events that run 23 hours or more are treated as all-day markers such as
/// birthdays and do not block time.
const Duration allDay = Duration(hours: 23);

/// Builds the world of fixed events for the week.
///
/// Only protected events block time. Events the app owns are already
/// placements. An event is rounded outward to whole slots, and one whose
/// location matches no listed place has no place, so no travel is planned
/// to or from it.
World buildFixedWorld({
  required WeekGrid grid,
  required Iterable<EventRow> events,
  required Settings settings,
}) {
  final world = World();
  for (final e in events) {
    if (e.ownership != Ownership.protected) continue;
    if (e.endAt.difference(e.startAt) >= allDay) continue;
    final first = grid.slotOf(e.startAt).clamp(0, nSlots);
    final last = grid.ceilSlotOf(e.endAt).clamp(0, nSlots);
    if (last <= first) continue;
    world.occupy(
      first,
      last - first,
      meeting,
      placeOfLocation(e.location, settings.places),
      isBig: last - first >= bigMeetingSlots,
      mode: settings.defaultTravelMode,
    );
  }
  return world;
}

/// A meeting of this many slots (90 minutes) counts as long.
const int bigMeetingSlots = 3;
