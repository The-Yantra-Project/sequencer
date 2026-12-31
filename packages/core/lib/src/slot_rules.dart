/// Time slot rules: what may be placed where in the week.
library;

import 'grid.dart';

enum SlotRule { free, context, blocked }

enum Severity { hard, soft }

/// A stretch of the day with a rule. An end before the start crosses midnight.
class TimeSlot {
  const TimeSlot({
    required this.name,
    required this.startMin,
    required this.endMin,
    required this.days,
    required this.rule,
    this.contexts = const [],
    this.severity = Severity.soft,
    this.extra = const {},
  });

  final String name;
  final int startMin;
  final int endMin;
  final Set<int> days;
  final SlotRule rule;
  final List<String> contexts;
  final Severity severity;
  final Map<String, Object?> extra;
}

/// One 30 minute cell of a day after the slot rules are applied.
class SlotCell {
  const SlotCell(this.rule, this.severity, this.contexts, [this.name = '']);

  static const free = SlotCell(SlotRule.free, Severity.soft, {});

  final SlotRule rule;
  final Severity severity;

  /// The contexts allowed here, for a context cell.
  final Set<String> contexts;

  /// The slot or slots that made this cell, for messages.
  final String name;

  bool get isHardBlocked =>
      rule == SlotRule.blocked && severity == Severity.hard;
}

int _rank(SlotCell c) => switch (c.rule) {
  SlotRule.blocked => c.severity == Severity.hard ? 3 : 2,
  SlotRule.context => 1,
  SlotRule.free => 0,
};

/// Applies the slot rules to a day grid: `result[weekday - 1][cell]`, where
/// Monday is weekday 1 and a cell is 30 minutes.
///
/// A blocked slot covers every cell it touches, so a rule is never softened
/// by rounding. A free or context slot covers only cells it contains. A slot
/// that crosses midnight continues into the next day. Where rules overlap,
/// a hard block beats a soft block, which beats a context rule, which beats
/// free time; context rules that overlap combine their contexts.
List<List<SlotCell>> compileSlots(List<TimeSlot> slots) {
  final grid = List.generate(
    7,
    (_) => List<SlotCell>.filled(slotsPerDay, SlotCell.free),
  );
  void apply(int day, int from, int to, TimeSlot t) {
    for (var c = 0; c < slotsPerDay; c++) {
      final a = c * slotMin;
      final b = a + slotMin;
      final covered = t.rule == SlotRule.blocked
          ? a < to && b > from
          : a >= from && b <= to;
      if (!covered) continue;
      final next = SlotCell(
        t.rule,
        t.severity,
        t.rule == SlotRule.context ? t.contexts.toSet() : const {},
        t.name,
      );
      final cur = grid[day][c];
      if (_rank(next) > _rank(cur)) {
        grid[day][c] = next;
      } else if (_rank(next) == _rank(cur) && next.rule == SlotRule.context) {
        final both = cur.name == next.name || cur.name.isEmpty
            ? next.name
            : '${cur.name} + ${next.name}';
        grid[day][c] = SlotCell(SlotRule.context, Severity.soft, {
          ...cur.contexts,
          ...next.contexts,
        }, both);
      }
    }
  }

  for (final t in slots) {
    for (final d in t.days) {
      final day = d - 1;
      if (t.startMin < t.endMin) {
        apply(day, t.startMin, t.endMin, t);
      } else {
        apply(day, t.startMin, 24 * 60, t);
        apply(d % 7, 0, t.endMin, t);
      }
    }
  }
  return grid;
}

/// The compiled rules laid over a planning week.
///
/// [firstWeekday] is the weekday of the week's first day, 1 for Monday.
class SlotRules {
  const SlotRules(this.grid, {this.firstWeekday = 1});

  final List<List<SlotCell>> grid;
  final int firstWeekday;

  /// The cell of a slot index counted from the start of the week.
  /// The first slot of the day that is not hard blocked, so after a sleep
  /// block. A day that is blocked throughout starts at its end.
  int dayStartSlot(int day) {
    for (var i = 0; i < slotsPerDay; i++) {
      if (!cell(day * slotsPerDay + i).isHardBlocked) return i;
    }
    return slotsPerDay;
  }

  SlotCell cell(int slot) =>
      grid[(firstWeekday - 1 + slot ~/ slotsPerDay) % 7][slot % slotsPerDay];

  static bool _matches(SlotCell c, List<String> contexts) =>
      contexts.any(c.contexts.contains);

  /// False when any cell of [slots] slots from [start] is a hard block, or a
  /// hard context cell that none of [contexts] matches.
  bool allows(List<String> contexts, int start, int slots) {
    for (var s = start; s < start + slots; s++) {
      final c = cell(s);
      if (c.isHardBlocked) return false;
      if (c.rule == SlotRule.context &&
          c.severity == Severity.hard &&
          !_matches(c, contexts)) {
        return false;
      }
    }
    return true;
  }

  /// What a placement breaks that the user allowed to be broken, one message
  /// per slot name.
  List<String> softViolations(List<String> contexts, int start, int slots) {
    final out = <String>{};
    for (var s = start; s < start + slots; s++) {
      final c = cell(s);
      if (c.rule == SlotRule.blocked && c.severity == Severity.soft) {
        out.add("inside '${c.name}', a time you blocked");
      } else if (c.rule == SlotRule.context && !_matches(c, contexts)) {
        out.add("outside the contexts for '${c.name}'");
      }
    }
    return out.toList();
  }
}
