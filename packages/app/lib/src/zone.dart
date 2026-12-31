/// Converting between wall-clock times and instants.
library;

import 'package:sequencer_core/sequencer_core.dart';

/// Maps the week's wall-clock grid to UTC instants.
///
/// The core has no time zone database, so the app supplies one of these.
/// Flutter builds use a zone from the `timezone` package for the time zone
/// named in the settings.
abstract interface class ZoneClock {
  /// The instant of [minuteOfDay] (0 to 1440) on [date] on the wall clock.
  DateTime toUtc(LocalDate date, int minuteOfDay);

  /// The wall-clock date and minute of the day of an instant.
  (LocalDate, int) fromUtc(DateTime instant);
}

/// The device's own zone.
class DeviceZone implements ZoneClock {
  const DeviceZone();

  @override
  DateTime toUtc(LocalDate date, int minuteOfDay) => DateTime(
    date.year,
    date.month,
    date.day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  ).toUtc();

  @override
  (LocalDate, int) fromUtc(DateTime instant) {
    final l = instant.toLocal();
    return (LocalDate(l.year, l.month, l.day), l.hour * 60 + l.minute);
  }
}

/// A zone with a constant offset from UTC, with no daylight saving.
class FixedOffsetZone implements ZoneClock {
  const FixedOffsetZone(this.offset);

  final Duration offset;

  @override
  DateTime toUtc(LocalDate date, int minuteOfDay) => DateTime.utc(
    date.year,
    date.month,
    date.day,
    minuteOfDay ~/ 60,
    minuteOfDay % 60,
  ).subtract(offset);

  @override
  (LocalDate, int) fromUtc(DateTime instant) {
    final l = instant.toUtc().add(offset);
    return (LocalDate(l.year, l.month, l.day), l.hour * 60 + l.minute);
  }
}
