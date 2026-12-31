/// The planning week as a grid of 30 minute slots.
library;

import 'package:sequencer_core/sequencer_core.dart';

import 'zone.dart';

/// Converts between slot numbers (0 to 335 from the start of the week) and
/// real instants. Slots follow the wall clock, so a day with a daylight
/// saving change has the same 48 slots and the instants shift with it.
class WeekGrid {
  const WeekGrid(this.start, this.zone);

  /// The first day of the week.
  final LocalDate start;
  final ZoneClock zone;

  int get firstWeekday => start.weekday;

  DateTime get startUtc => slotStart(0);
  DateTime get endUtc => slotStart(nSlots);

  /// The UTC instant a slot begins. Slot [nSlots] is the end of the week.
  DateTime slotStart(int slot) => zone.toUtc(
    start.addDays(slot ~/ slotsPerDay),
    (slot % slotsPerDay) * slotMin,
  );

  /// The slot containing [instant]. It can lie outside 0 to 335.
  int slotOf(DateTime instant) {
    final (date, minute) = zone.fromUtc(instant);
    return date.daysSince(start) * slotsPerDay + minute ~/ slotMin;
  }

  /// The first slot boundary at or after [instant].
  int ceilSlotOf(DateTime instant) {
    final f = slotOf(instant);
    return slotStart(f).isBefore(instant.toUtc()) ? f + 1 : f;
  }
}
