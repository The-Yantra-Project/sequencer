/// Queue assembly: priorities, splitting, deadlines, eviction and diff.
library;

import 'dart:math' as math;

import 'features.dart';
import 'scorer.dart';
import 'sim.dart';
import 'slot_rules.dart';
import 'travel.dart';

/// A contiguous block of slots.
class Chunk {
  const Chunk(this.start, this.slots);

  final int start;
  final int slots;

  int get end => start + slots;

  @override
  bool operator ==(Object other) =>
      other is Chunk && other.start == start && other.slots == slots;

  @override
  int get hashCode => Object.hash(start, slots);

  @override
  String toString() => 'Chunk($start, $slots)';
}

/// A task together with where it is currently placed.
///
/// [task.after] indexes into the list given to [schedule]. [origin] is the
/// original start slot of a missed task being placed again.
class Item {
  const Item({
    required this.id,
    required this.task,
    this.placed = const [],
    this.pinned = false,
    this.origin,
  });

  final String id;
  final Task task;
  final List<Chunk> placed;
  final bool pinned;
  final int? origin;

  Item withPlaced(List<Chunk> chunks) =>
      Item(id: id, task: task, placed: chunks, pinned: pinned);
}

/// Planning limits.
class Options {
  const Options({
    this.maxChunksPerDay = 2,
    this.now = 0,
    this.maxBumps = 2,
    this.travel = const TravelTimes(),
    this.rules,
    this.bufferSlots = 0,
    this.homePlace,
    this.recordChoices = false,
  });

  final int maxChunksPerDay;
  final int now;
  final int maxBumps;

  /// Travel times used for the gap between items in different places.
  final TravelTimes travel;

  /// The user's slot rules. Without them waking hours are 07:00 to 22:00.
  final SlotRules? rules;

  /// Whole empty slots kept between neighbouring items, from `buffer_min`.
  final int bufferSlots;

  /// Where each day starts. The first item of a day leaves room to get there
  /// from here. Null turns the rule off.
  final int? homePlace;

  /// Keep, for each placed chunk, the candidates the chooser saw and which it
  /// picked, so the user's accepts and rejects can teach the scorer.
  final bool recordChoices;
}

/// The slot chosen among candidates.
class Choice {
  const Choice(this.index, {this.confidence, this.fellBack = false});

  final int index;
  final double? confidence;
  final bool fellBack;
}

/// Picks one start among valid candidates.
abstract interface class SlotChooser {
  Choice choose(
    Task task,
    List<int> starts,
    World world, {
    int? origin,
    int? depEnd,
  });
}

/// Algorithm mode: always the earliest valid slot.
class EarliestFitChooser implements SlotChooser {
  const EarliestFitChooser();

  @override
  Choice choose(
    Task task,
    List<int> starts,
    World world, {
    int? origin,
    int? depEnd,
  }) => const Choice(0);
}

/// Decision-model mode: the scorer's favourite.
///
/// A [threshold] above zero falls back to the earliest slot when the scorer's
/// [confidence] is lower. Simulation showed no probability-based confidence
/// predicts when the scorer beats the earliest slot, so the default never gates.
class ModelChooser implements SlotChooser {
  const ModelChooser(this.scorer, {this.threshold = 0.0});

  final LinearScorer scorer;
  final double threshold;

  @override
  Choice choose(
    Task task,
    List<int> starts,
    World world, {
    int? origin,
    int? depEnd,
  }) {
    if (starts.length == 1) return const Choice(0, confidence: 1.0);
    final rows = buildFeatures(
      task,
      starts,
      world,
      origin: origin,
      depEnd: depEnd,
    );
    final p = scorer.probs(rows);
    final conf = confidence(p);
    if (conf < threshold) return Choice(0, confidence: conf, fellBack: true);
    var top = 0;
    for (var i = 1; i < p.length; i++) {
      if (p[i] > p[top]) top = i;
    }
    return Choice(top, confidence: conf);
  }
}

/// One choice of a slot: what the chooser was offered and what it took.
class ChoiceEvent {
  const ChoiceEvent({
    required this.itemId,
    required this.chunk,
    required this.starts,
    required this.chosen,
    required this.rows,
    this.confidence,
    this.fellBack = false,
  });

  final String itemId;

  /// The block that was placed, as a task of that chunk's length.
  final Chunk chunk;

  /// The valid start slots, in time order.
  final List<int> starts;

  /// Index into [starts] of the slot taken.
  final int chosen;

  /// The feature row of every start, in the same order.
  final List<List<double>> rows;
  final double? confidence;

  /// True when the model was not confident and the earliest slot was used.
  final bool fellBack;
}

enum ChangeKind { placed, split, moved, pushed, unchanged }

/// One line of the preview.
class Change {
  const Change(this.itemId, this.kind, this.before, this.after, this.reason);

  final String itemId;
  final ChangeKind kind;
  final List<Chunk> before;
  final List<Chunk> after;
  final String reason;
}

enum WarningKind {
  dueBumped,
  late,
  unscheduled,
  blocked,
  lowConfidence,
  outsideWindow,
  slotRule,
}

class PlanWarning {
  const PlanWarning(this.itemId, this.kind, this.message);

  final String itemId;
  final WarningKind kind;
  final String message;
}

/// The outcome of [schedule].
class Proposal {
  const Proposal(
    this.items,
    this.world,
    this.changes,
    this.warnings, [
    this.choices = const {},
  ]);

  final List<Item> items;
  final World world;
  final List<Change> changes;
  final List<PlanWarning> warnings;

  /// The choices behind the final placements, by item id. Empty unless
  /// [Options.recordChoices] was set. Items that were not newly placed or
  /// moved have none.
  final Map<String, List<ChoiceEvent>> choices;
}

/// Plans every movable item around the fixed events in [fixed].
///
/// Items already placed keep their slots unless a higher priority item needs
/// them; the lowest priority is evicted first. An item that cannot meet its
/// due day is raised one priority level at a time up to [Options.maxBumps],
/// then placed late with a warning, or left unscheduled.
Proposal schedule({
  required List<Item> items,
  required World fixed,
  required SlotChooser chooser,
  Options options = const Options(),
}) => _Planner(items, fixed, chooser, options).run();

const _letters = 'ABC';

class _Planner {
  _Planner(this.items, World fixed, this.chooser, this.options)
    : world = fixed.copy(),
      eff = [for (final i in items) i.task.priority],
      bumps = List.filled(items.length, 0),
      placed = {} {
    for (var i = 0; i < items.length; i++) {
      if (items[i].placed.isEmpty) continue;
      final clash = items[i].placed.any(
        (c) => Iterable<int>.generate(
          c.slots,
          (k) => c.start + k,
        ).any((s) => world.busy[s]),
      );
      if (clash && !items[i].pinned) {
        reasons[i] = 'A calendar event now takes this time';
        continue;
      }
      placed[i] = List.of(items[i].placed);
      for (final c in items[i].placed) {
        world.occupy(
          c.start,
          c.slots,
          items[i].task.kind,
          items[i].task.place,
          mode: items[i].task.mode,
        );
      }
    }
    _inherit();
  }

  final List<Item> items;
  final SlotChooser chooser;
  final Options options;
  final World world;
  final List<int> eff;
  final List<int> bumps;
  final Map<int, List<Chunk>> placed;
  final Map<int, String> reasons = {};
  final Map<int, List<ChoiceEvent>> choices = {};
  var _lastChoices = <ChoiceEvent>[];
  final List<PlanWarning> warnings = [];
  final Set<int> failed = {};
  final Set<int> late = {};
  var fellBack = false;
  var steps = 0;

  /// A prerequisite is at least as urgent as everything waiting on it.
  void _inherit() {
    var changed = true;
    while (changed) {
      changed = false;
      for (var d = 0; d < items.length; d++) {
        final a = items[d].task.after;
        if (a >= 0 && eff[a] > eff[d]) {
          eff[a] = eff[d];
          changed = true;
        }
      }
    }
  }

  Proposal run() {
    final queue = [
      for (var i = 0; i < items.length; i++)
        if (!placed.containsKey(i)) i,
    ];
    while (queue.isNotEmpty) {
      final i = _next(queue);
      if (i == null) {
        for (final b in queue) {
          failed.add(b);
          warnings.add(
            PlanWarning(
              items[b].id,
              WarningKind.blocked,
              'Waiting on a task that could not be placed',
            ),
          );
        }
        break;
      }
      queue.remove(i);
      final chunks = _place(i, queue);
      if (chunks == null) {
        failed.add(i);
        warnings.add(
          PlanWarning(
            items[i].id,
            WarningKind.unscheduled,
            'No slot this week; pushed to next week',
          ),
        );
      }
    }
    return _result();
  }

  int? _next(List<int> queue) {
    final ready = queue.where((i) {
      final a = items[i].task.after;
      return a < 0 ||
          placed.containsKey(a) ||
          failed.contains(a) ||
          !queue.contains(a);
    }).toList();
    if (ready.isEmpty) return null;
    ready.sort((a, b) {
      final byPriority = eff[a].compareTo(eff[b]);
      if (byPriority != 0) return byPriority;
      final byDue = items[a].task.dueDay.compareTo(items[b].task.dueDay);
      return byDue != 0 ? byDue : a.compareTo(b);
    });
    return ready.first;
  }

  List<Chunk>? _place(int i, List<int> queue) {
    final item = items[i];
    final a = item.task.after;
    if (a >= 0 && failed.contains(a)) return null;
    final depEnd = a >= 0 && placed[a] != null
        ? placed[a]!.map((c) => c.end).reduce(math.max)
        : null;
    final minStart = math.max(options.now, depEnd ?? 0);
    final minStartWithMiss = item.origin == null
        ? minStart
        : math.max(minStart, item.origin! + 1);

    while (true) {
      var chunks = _attempt(
        i,
        minStartWithMiss,
        item.task.dueDay,
        depEnd,
        strict: true,
      );
      chunks ??= _evictAndAttempt(i, queue, minStartWithMiss, depEnd);
      chunks ??= _attempt(
        i,
        minStartWithMiss,
        item.task.dueDay,
        depEnd,
        strict: false,
      );
      if (chunks != null) return _commit(i, chunks);
      if (eff[i] > 0 && bumps[i] < options.maxBumps) {
        final from = _letters[math.min(eff[i], 2)];
        eff[i]--;
        bumps[i]++;
        _inherit();
        warnings.add(
          PlanWarning(
            item.id,
            WarningKind.dueBumped,
            'Priority raised from $from to ${_letters[eff[i]]} to fit before the due date',
          ),
        );
        continue;
      }
      break;
    }
    final relaxed =
        _attempt(i, minStartWithMiss, nDays - 1, depEnd, strict: true) ??
        _attempt(i, minStartWithMiss, nDays - 1, depEnd, strict: false);
    if (relaxed != null) {
      late.add(i);
      warnings.add(
        PlanWarning(
          item.id,
          WarningKind.late,
          'No slot before the due date; placed after it',
        ),
      );
      return _commit(i, relaxed);
    }
    return null;
  }

  List<Chunk> _commit(int i, List<Chunk> chunks) {
    if (fellBack) {
      warnings.add(
        PlanWarning(
          items[i].id,
          WarningKind.lowConfidence,
          'Earliest slot used: the model was not confident',
        ),
      );
    }
    final rules = options.rules;
    if (rules != null) {
      final broken = {
        for (final c in chunks)
          ...rules.softViolations(items[i].task.contexts, c.start, c.slots),
      };
      for (final b in broken) {
        warnings.add(
          PlanWarning(items[i].id, WarningKind.slotRule, 'Placed $b'),
        );
      }
    }
    placed[i] = chunks;
    if (options.recordChoices) choices[i] = _lastChoices;
    for (final c in chunks) {
      world.occupy(
        c.start,
        c.slots,
        items[i].task.kind,
        items[i].task.place,
        mode: items[i].task.mode,
      );
    }
    return chunks;
  }

  List<Chunk>? _evictAndAttempt(
    int i,
    List<int> queue,
    int minStart,
    int? depEnd,
  ) {
    if (++steps > items.length * 12) return null;
    final dueDay = items[i].task.dueDay;
    final victims =
        [
          for (final e in placed.entries)
            if (e.key != i &&
                e.key != items[i].task.after &&
                !items[e.key].pinned &&
                eff[e.key] > eff[i] &&
                e.value.any(
                  (c) => c.start ~/ slotsPerDay <= dueDay && c.end > minStart,
                ))
              e.key,
        ]..sort((a, b) {
          final byPriority = eff[b].compareTo(eff[a]);
          if (byPriority != 0) return byPriority;
          final byDue = items[b].task.dueDay.compareTo(items[a].task.dueDay);
          return byDue != 0 ? byDue : b.compareTo(a);
        });
    if (victims.isEmpty) return null;

    final worldBefore = world.copy();
    final placedBefore = {
      for (final e in placed.entries) e.key: List.of(e.value),
    };
    final choicesBefore = Map.of(choices);
    final freed = <int>[];
    for (final v in victims) {
      if (!placed.containsKey(v)) continue;
      _free(v, freed);
      final chunks = _attempt(i, minStart, dueDay, depEnd, strict: true);
      if (chunks != null) {
        for (final f in freed) {
          reasons[f] = 'Moved to make room for ${items[i].id}';
        }
        queue.addAll(freed.where((f) => !queue.contains(f)));
        return chunks;
      }
    }
    _restore(worldBefore, placedBefore);
    choices
      ..clear()
      ..addAll(choicesBefore);
    return null;
  }

  void _free(int i, List<int> freed) {
    final chunks = placed.remove(i);
    choices.remove(i);
    if (chunks == null) return;
    for (final c in chunks) {
      world.clear(c.start, c.slots);
    }
    freed.add(i);
    for (var d = 0; d < items.length; d++) {
      if (items[d].task.after == i &&
          placed.containsKey(d) &&
          !items[d].pinned) {
        _free(d, freed);
      }
    }
  }

  void _restore(World before, Map<int, List<Chunk>> placedBefore) {
    for (var s = 0; s < nSlots; s++) {
      world.busy[s] = before.busy[s];
      world.kindAt[s] = before.kindAt[s];
      world.placeAt[s] = before.placeAt[s];
      world.big[s] = before.big[s];
      world.modeAt[s] = before.modeAt[s];
    }
    placed
      ..clear()
      ..addAll(placedBefore);
  }

  /// Finds chunks for item [i] without changing the real world.
  /// With [strict] only slots that break no soft slot rule are used.
  List<Chunk>? _attempt(
    int i,
    int minStart,
    int dueDay,
    int? depEnd, {
    required bool strict,
  }) {
    if (!strict && options.rules == null) return null;
    final item = items[i];
    final task = item.task.copyWith(dueDay: dueDay);
    fellBack = false;
    final w = world.copy();
    final chunks = <Chunk>[];
    final recorded = <ChoiceEvent>[];
    var remaining = task.slots;
    var cursor = minStart;
    var first = true;
    while (remaining > 0) {
      var done = false;
      for (var c = remaining; c >= 1; c--) {
        final part = task.copyWith(slots: c);
        var starts = candidateStarts(
          part,
          w,
          minStart: cursor,
          times: options.travel,
          rules: options.rules,
          bufferSlots: options.bufferSlots,
          homePlace: options.homePlace,
        );
        if (strict && options.rules != null) {
          starts = [
            for (final s in starts)
              if (options.rules!.softViolations(task.contexts, s, c).isEmpty) s,
          ];
        }
        starts = [
          for (final s in starts)
            if (chunks
                    .where((k) => k.start ~/ slotsPerDay == s ~/ slotsPerDay)
                    .length <
                options.maxChunksPerDay)
              s,
        ];
        if (starts.isEmpty) continue;
        final choice = chooser.choose(
          part,
          starts,
          w,
          origin: first ? item.origin : null,
          depEnd: first ? depEnd : null,
        );
        if (choice.fellBack) fellBack = true;
        final start = starts[choice.index];
        if (options.recordChoices) {
          recorded.add(
            ChoiceEvent(
              itemId: item.id,
              chunk: Chunk(start, c),
              starts: starts,
              chosen: choice.index,
              rows: buildFeatures(
                part,
                starts,
                w,
                origin: first ? item.origin : null,
                depEnd: first ? depEnd : null,
              ),
              confidence: choice.confidence,
              fellBack: choice.fellBack,
            ),
          );
        }
        w.occupy(start, c, task.kind, task.place, mode: task.mode);
        chunks.add(Chunk(start, c));
        cursor = start + c;
        remaining -= c;
        done = true;
        first = false;
        break;
      }
      if (!done) return null;
    }
    _lastChoices = recorded;
    return chunks;
  }

  Proposal _result() {
    final out = <Item>[];
    final changes = <Change>[];
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final after = List.of(placed[i] ?? const <Chunk>[])
        ..sort((a, b) => a.start.compareTo(b.start));
      out.add(item.withPlaced(after));
      final before = item.placed;
      final same =
          before.length == after.length &&
          Iterable<int>.generate(before.length)
              .every((k) => before[k] == after[k]);
      final ChangeKind kind;
      var reason = reasons[i] ?? '';
      if (after.isEmpty) {
        kind = ChangeKind.pushed;
        reason = 'No slot this week';
      } else if (before.isEmpty) {
        kind = after.length > 1 ? ChangeKind.split : ChangeKind.placed;
        reason = item.origin != null
            ? 'Missed; placed again'
            : (after.length > 1
                  ? 'Split over ${after.length} slots'
                  : 'Placed');
      } else if (same) {
        kind = ChangeKind.unchanged;
      } else {
        kind = ChangeKind.moved;
        if (reason.isEmpty) reason = 'Moved';
      }
      changes.add(Change(item.id, kind, before, after, reason));
      final w = item.task.window;
      if (w != null &&
          after.any(
            (c) =>
                c.start % slotsPerDay < w.$1 ||
                (c.end - 1) % slotsPerDay + 1 > w.$2,
          )) {
        warnings.add(
          PlanWarning(
            item.id,
            WarningKind.outsideWindow,
            'Outside the preferred time window',
          ),
        );
      }
    }
    return Proposal(out, world, changes, warnings, {
      for (final e in choices.entries) items[e.key].id: e.value,
    });
  }
}
