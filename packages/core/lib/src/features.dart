/// Feature extraction for candidate slots. Mirrors the Python trainer.
library;

import 'dart:math' as math;

import 'sim.dart';

const int _gapCap = 4;
const int _lunchStart = 24;
const int _lunchEnd = 26;
const List<int> _bands = [7, 9, 11, 13, 15, 17, 19, 22];
const int _firstHour = 7;
const int _nHours = 15;
const int _deepCapSlots = 8;
const double _fullDay = 0.75;
const List<double> _overrun = [1.0, 0.3, 0.0, 0.5];

List<String> _names() {
  final n = <String>['hour_sin', 'hour_cos'];
  for (var h = _firstHour; h < _firstHour + _nHours; h++) {
    n.add('hour_${h.toString().padLeft(2, '0')}');
  }
  for (final k in kinds) {
    for (var i = 0; i < _bands.length - 1; i++) {
      n.add(
        '${k}_${_bands[i].toString().padLeft(2, '0')}_${_bands[i + 1].toString().padLeft(2, '0')}',
      );
    }
  }
  n.addAll([
    'earliness',
    'earliness_x_priority',
    'in_window',
    'outside_window',
  ]);
  n.addAll([
    'slack',
    'last_day',
    'gap_before',
    'gap_after',
    'adjacent',
    'tight',
  ]);
  n.addAll(['day_load', 'long_morning', 'long_evening', 'lunch_overlap']);
  n.addAll(['is_resched', 'days_late', 'same_tod', 'same_day']);
  n.addAll(['deep_day_total', 'deep_over_cap', 'slack_violation']);
  n.addAll([
    'travel_before',
    'travel_after',
    'same_place_prev',
    'same_place_next',
  ]);
  n.addAll(['same_kind_prev', 'same_kind_next', 'after_big', 'before_big']);
  n.addAll(['deep_after_big', 'deep_before_big', 'overrun_no_gap']);
  n.addAll(['has_dep', 'dep_days', 'shared_late', 'shared_same_day']);
  return n;
}

final List<String> featureNames = List.unmodifiable(_names());

double _b(bool v) => v ? 1.0 : 0.0;

/// Computes one feature row per candidate start of [task].
///
/// [origin] is the original start slot when rescheduling. [depEnd] is the end
/// slot of the prerequisite task.
List<List<double>> buildFeatures(
  Task task,
  List<int> starts,
  World world, {
  int? origin,
  int? depEnd,
}) {
  final (prev, next) = world.neighbours();
  final dayBusy = List.filled(nDays, 0);
  final dayWaking = List.filled(nDays, 0);
  final dayDeep = List.filled(nDays, 0);
  for (var i = 0; i < nSlots; i++) {
    final d = i ~/ slotsPerDay;
    final sod = i % slotsPerDay;
    if (world.busy[i]) {
      dayBusy[d]++;
      if (sod >= wake && sod < sleep) dayWaking[d]++;
    }
    if (world.kindAt[i] == 0) dayDeep[d]++;
  }
  final deepTask = _b(task.kind == 0);
  final long = task.slots / 6.0;
  final rows = <List<double>>[];
  for (final s in starts) {
    final end = s + task.slots;
    final p = s == 0 ? -1 : prev[s - 1];
    final q = next[math.min(end, nSlots - 1)];
    final gapB = p < 0 ? _gapCap : math.min(s - 1 - p, _gapCap);
    final gapA = math.min(q - end, _gapCap);
    final day = s ~/ slotsPerDay;
    final sod = s % slotsPerDay;
    final hour = sod / 2.0;
    final load = dayBusy[day] / 24.0;

    var inWindow = 0.0;
    var outside = 0.0;
    if (task.window != null) {
      inWindow = _b(
        sod >= task.window!.$1 && sod + task.slots <= task.window!.$2,
      );
      outside = 1.0 - inWindow;
    }
    final lunch =
        math.max(
          0,
          math.min(sod + task.slots, _lunchEnd) - math.max(sod, _lunchStart),
        ) /
        2.0;

    var daysLate = 0.0;
    var sameTod = 0.0;
    var sameDay = 0.0;
    if (origin != null) {
      daysLate = (s - origin) / slotsPerDay;
      sameTod = _b((sod - origin % slotsPerDay).abs() <= 1);
      sameDay = _b(day == origin ~/ slotsPerDay);
    }

    final deepTotal = (dayDeep[day] + deepTask * task.slots) / _deepCapSlots;
    final deepOver = deepTask * math.max(0.0, deepTotal - 1.0);
    final fullness = (dayWaking[day] + task.slots) / (sleep - wake);
    final slackViol = math.max(0.0, fullness - _fullDay) / (1 - _fullDay);

    final nearP = p >= 0 && p ~/ slotsPerDay == day && gapB <= 1;
    final nearQ = q < nSlots && q ~/ slotsPerDay == day && gapA <= 1;
    final pp = p < 0 ? 0 : p;
    final qq = q < nSlots - 1 ? q : nSlots - 1;
    final samePlaceP = _b(nearP && world.placeAt[pp] == task.place);
    final samePlaceQ = _b(nearQ && world.placeAt[qq] == task.place);
    final sameKindP = _b(nearP && world.kindAt[pp] == task.kind);
    final sameKindQ = _b(nearQ && world.kindAt[qq] == task.kind);
    final travelP = nearP && world.placeAt[pp] >= 0
        ? travel[world.placeAt[pp]][task.place] / 2.0
        : 0.0;
    final travelQ = nearQ && world.placeAt[qq] >= 0
        ? travel[task.place][world.placeAt[qq]] / 2.0
        : 0.0;
    final afterBig = _b(nearP && world.big[pp]);
    final beforeBig = _b(nearQ && world.big[qq]);
    final overrun = _overrun[task.kind] * _b(nearQ && gapA == 0);

    final hasDep = depEnd == null ? 0.0 : 1.0;
    final depDays = depEnd == null
        ? 0.0
        : math.max(0, s - depEnd) / slotsPerDay / 3.0;

    final hourBin = (hour.floor() - _firstHour).clamp(0, _nHours - 1);
    final early = day / 6.0;
    final shared = _b(task.shared);

    final row = <double>[
      math.sin(2 * math.pi * hour / 24),
      math.cos(2 * math.pi * hour / 24),
      for (var h = 0; h < _nHours; h++) _b(h == hourBin),
      for (var k = 0; k < kinds.length; k++)
        for (var i = 0; i < _bands.length - 1; i++)
          _b(task.kind == k && hour >= _bands[i] && hour < _bands[i + 1]),
      early,
      early * (2 - task.priority) / 2.0,
      inWindow,
      outside,
      (task.dueDay - day) / 6.0,
      _b(day == task.dueDay),
      gapB / _gapCap,
      gapA / _gapCap,
      _b(gapB == 0 || gapA == 0),
      _b(gapB == 1 || gapA == 1),
      load,
      long * _b(hour < 12),
      long * _b(hour >= 17),
      lunch,
      _b(origin != null),
      daysLate / 3.0,
      sameTod,
      sameDay,
      deepTotal * deepTask,
      deepOver,
      slackViol,
      travelP,
      travelQ,
      samePlaceP,
      samePlaceQ,
      sameKindP,
      sameKindQ,
      afterBig,
      beforeBig,
      deepTask * afterBig,
      deepTask * beforeBig,
      overrun,
      hasDep,
      depDays,
      shared * daysLate / 3.0,
      shared * sameDay,
    ];
    assert(row.length == featureNames.length);
    rows.add(row);
  }
  return rows;
}
