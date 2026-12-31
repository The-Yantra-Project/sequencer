/// Slot grid, tasks, occupancy and valid candidate slots.
library;

import 'grid.dart';
import 'slot_rules.dart';
import 'travel.dart';

export 'grid.dart';

const int meeting = 4;
const List<String> kinds = ['deep', 'admin', 'health', 'errand'];

/// Travel slots needed between two places when nothing better is known.
const List<List<int>> travel = defaultTravelSlots;

/// A task to place.
///
/// [slots] counts slots of 25 minutes of work plus a 5 minute break.
/// [priority] 0 is highest. [window] is a (start, end) slot-of-day range.
/// [after] is the index of a prerequisite task, or -1. [mode] is the travel
/// mode used to reach the task.
class Task {
  const Task({
    required this.kind,
    required this.slots,
    required this.priority,
    required this.dueDay,
    this.window,
    this.place = 0,
    this.shared = false,
    this.after = -1,
    this.mode = 0,
    this.contexts = const [],
  });

  factory Task.fromJson(Map<String, dynamic> j) => Task(
    kind: j['kind'] as int,
    slots: j['slots'] as int,
    priority: j['priority'] as int,
    dueDay: j['due_day'] as int,
    window: j['window'] == null
        ? null
        : (
            (j['window'] as List).cast<int>()[0],
            (j['window'] as List).cast<int>()[1],
          ),
    place: j['place'] as int,
    shared: j['shared'] as bool,
    after: j['after'] as int,
    mode: (j['mode'] as int?) ?? 0,
    contexts: ((j['contexts'] as List?) ?? const []).cast<String>(),
  );

  final int kind;
  final int slots;
  final int priority;
  final int dueDay;
  final (int, int)? window;
  final int place;
  final bool shared;
  final int after;

  /// How to travel to this task: index into [travelModes].
  final int mode;

  /// The task's contexts, lowercase and without the `@`.
  final List<String> contexts;

  Task copyWith({int? slots, int? priority, int? dueDay, int? after}) => Task(
    kind: kind,
    slots: slots ?? this.slots,
    priority: priority ?? this.priority,
    dueDay: dueDay ?? this.dueDay,
    window: window,
    place: place,
    shared: shared,
    after: after ?? this.after,
    mode: mode,
    contexts: contexts,
  );
}

/// What occupies each slot of the week.
class World {
  World()
    : busy = List.filled(nSlots, false),
      kindAt = List.filled(nSlots, -1),
      placeAt = List.filled(nSlots, -1),
      big = List.filled(nSlots, false),
      modeAt = List.filled(nSlots, 0);

  factory World.fromJson(Map<String, dynamic> j) {
    final w = World();
    for (var i = 0; i < nSlots; i++) {
      w.busy[i] = (j['busy'] as List)[i] == 1;
      w.kindAt[i] = (j['kind_at'] as List)[i] as int;
      w.placeAt[i] = (j['place_at'] as List)[i] as int;
      w.big[i] = (j['big'] as List)[i] == 1;
    }
    return w;
  }

  World._(this.busy, this.kindAt, this.placeAt, this.big, this.modeAt);

  /// An independent copy.
  World copy() => World._(
    List.of(busy),
    List.of(kindAt),
    List.of(placeAt),
    List.of(big),
    List.of(modeAt),
  );

  final List<bool> busy;
  final List<int> kindAt;
  final List<int> placeAt;
  final List<bool> big;

  /// Travel mode used to reach each occupied slot's item.
  final List<int> modeAt;

  void occupy(
    int start,
    int slots,
    int kind,
    int place, {
    bool isBig = false,
    int mode = 0,
  }) {
    for (var i = start; i < start + slots; i++) {
      busy[i] = true;
      kindAt[i] = kind;
      placeAt[i] = place;
      big[i] = isBig;
      modeAt[i] = mode;
    }
  }

  void clear(int start, int slots) {
    for (var i = start; i < start + slots; i++) {
      busy[i] = false;
      kindAt[i] = -1;
      placeAt[i] = -1;
      big[i] = false;
      modeAt[i] = 0;
    }
  }

  /// Last busy slot at or before each slot (-1 if none) and first at or
  /// after each slot ([nSlots] if none).
  (List<int>, List<int>) neighbours() {
    final prev = List.filled(nSlots, -1);
    final next = List.filled(nSlots, nSlots);
    var last = -1;
    for (var i = 0; i < nSlots; i++) {
      if (busy[i]) last = i;
      prev[i] = last;
    }
    var first = nSlots;
    for (var i = nSlots - 1; i >= 0; i--) {
      if (busy[i]) first = i;
      next[i] = first;
    }
    return (prev, next);
  }
}

/// Lists every valid start slot for [task], ascending.
///
/// A start is valid when the task fits inside waking hours on a day up to its
/// due day, overlaps nothing, and leaves enough travel time to the items just
/// before and after it on the same day. With [rules] the hard slot rules decide
/// what is allowed, and a task never crosses midnight. Without them, waking
/// hours are 07:00 to 22:00. [bufferSlots] extra empty slots are kept next to
/// any neighbour on the same day, on top of the travel gap. With [rules] and
/// [homePlace], the first item of a day also leaves room to travel from home
/// after the day starts.
List<int> candidateStarts(
  Task task,
  World world, {
  int minStart = 0,
  TravelTimes times = const TravelTimes(),
  SlotRules? rules,
  int bufferSlots = 0,
  int? homePlace,
}) {
  final cum = List.filled(nSlots + 1, 0);
  for (var i = 0; i < nSlots; i++) {
    cum[i + 1] = cum[i] + (world.busy[i] ? 1 : 0);
  }
  final starts = <int>[];
  for (var s = 0; s <= nSlots - task.slots; s++) {
    final inDay = s % slotsPerDay;
    final inWaking = rules == null
        ? inDay >= wake && inDay + task.slots <= sleep
        : inDay + task.slots <= slotsPerDay &&
              rules.allows(task.contexts, s, task.slots);
    if (s >= minStart &&
        inWaking &&
        s ~/ slotsPerDay <= task.dueDay &&
        cum[s + task.slots] - cum[s] == 0) {
      starts.add(s);
    }
  }
  if (starts.isEmpty) return starts;
  final (prev, next) = world.neighbours();
  final out = <int>[];
  for (final s in starts) {
    final end = s + task.slots;
    final p = s == 0 ? -1 : prev[s - 1];
    final q = next[end < nSlots - 1 ? end : nSlots - 1];
    final day = s ~/ slotsPerDay;
    final nearP = p >= 0 && p ~/ slotsPerDay == day;
    final nearQ = q < nSlots && q ~/ slotsPerDay == day;
    final needP = nearP
        ? times.slots(world.placeAt[p], task.place, task.mode) + bufferSlots
        : 0;
    final needQ = nearQ
        ? times.slots(task.place, world.placeAt[q], world.modeAt[q]) +
              bufferSlots
        : 0;
    final leave = rules != null && homePlace != null && !nearP
        ? times.slots(homePlace, task.place, task.mode)
        : 0;
    final badLeave =
        leave > 0 && s % slotsPerDay - rules!.dayStartSlot(day) < leave;
    final bad =
        badLeave || (nearP && s - 1 - p < needP) || (nearQ && q - end < needQ);
    if (!bad) out.add(s);
  }
  return out;
}
