/// Planning one week from stored data. Pure: no database, no clock.
library;

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'fixed_events.dart';
import 'plan_types.dart';
import 'week_grid.dart';

PlannedChunk _chunk(WeekGrid g, Chunk c) =>
    PlannedChunk(g.slotStart(c.start), g.slotStart(c.end), c.slots);

PlannedTravel _travel(WeekGrid g, TravelBlock b) => PlannedTravel(
  fromKey: b.fromId,
  toKey: b.toId,
  start: g.slotStart(b.chunk.start),
  end: g.slotStart(b.chunk.end),
  minutes: b.minutes,
  mode: b.mode,
  source: b.source,
  infeasible: b.infeasible,
);

/// What a planning run starts from: the tasks as schedulable items, the fixed
/// events, and the solver options.
class PlanContext {
  const PlanContext(
    this.items,
    this.problems,
    this.outsideWeek,
    this.fixed,
    this.options,
    this.nowSlot,
  );

  final List<Item> items;
  final List<TaskProblem> problems;
  final List<String> outsideWeek;
  final World fixed;
  final Options options;
  final int nowSlot;
}

/// Turns stored tasks, placements and events into what the solver needs.
///
/// A task with a placement entirely in another week is left out. A block that
/// has started before now is pinned. A task whose length changed since it was
/// placed starts again unplaced.
PlanContext prepareContext(PlanInput input) {
  final grid = input.grid;
  final settings = input.settings;
  final config = settings.mappingConfig(grid.start);
  final startUtc = grid.startUtc;
  final endUtc = grid.endUtc;
  final nowSlot = grid.ceilSlotOf(input.now).clamp(0, nSlots);

  final rowsByTask = <String, List<PlacementRow>>{};
  for (final r in input.placements) {
    rowsByTask.putIfAbsent(r.taskId, () => []).add(r);
  }
  bool inWeek(PlacementRow r) =>
      !r.startAt.isBefore(startUtc) && r.startAt.isBefore(endUtc);

  final items = <Item>[];
  final problems = <TaskProblem>[];
  final outside = <String>[];
  for (final t in input.tasks) {
    if (input.excluded.contains(t.id)) continue;
    final rows = rowsByTask[t.id] ?? const <PlacementRow>[];
    final live = [
      for (final r in rows)
        if (r.state == PlacementState.scheduled ||
            r.state == PlacementState.proposed)
          r,
    ];
    if (live.isNotEmpty && !live.any(inWeek)) {
      outside.add(t.id);
      continue;
    }
    final mapping = toTask(t.todo, config);
    final task = mapping.task;
    if (task == null) {
      problems.add(TaskProblem(t.id, mapping.problems));
      continue;
    }
    if (mapping.problems.isNotEmpty) {
      problems.add(TaskProblem(t.id, mapping.problems, blocking: false));
    }
    final chunks = <Chunk>[
      for (final r in live.where(inWeek))
        Chunk(grid.slotOf(r.startAt).clamp(0, nSlots - r.slots), r.slots),
    ];
    final stale = chunks.fold<int>(0, (a, c) => a + c.slots) != task.slots;
    if (stale) chunks.clear();
    final missed = rows
        .where((r) => r.state == PlacementState.missed && inWeek(r))
        .toList();
    items.add(
      Item(
        id: t.id,
        task: task,
        placed: chunks,
        pinned:
            chunks.isNotEmpty &&
            (live.any((r) => r.pinned) ||
                input.kept.contains(t.id) ||
                chunks.any((c) => c.start < nowSlot)),
        origin: chunks.isEmpty && missed.isNotEmpty
            ? grid.slotOf(missed.last.startAt)
            : null,
      ),
    );
  }

  return PlanContext(
    items,
    problems,
    outside,
    buildFixedWorld(grid: grid, events: input.events, settings: settings),
    Options(
      maxChunksPerDay: settings.maxChunksPerDay,
      now: nowSlot,
      travel: input.travel,
      rules: SlotRules(
        compileSlots(settings.slots),
        firstWeekday: grid.firstWeekday,
      ),
      bufferSlots: (settings.bufferMin + slotMin - 1) ~/ slotMin,
      homePlace: settings.places.isEmpty ? null : 0,
      recordChoices: input.recordChoices,
    ),
    nowSlot,
  );
}

/// The candidates behind a time the user chose: every slot the task could
/// have had in its week, with the slot the user took among them.
///
/// The user's own block is taken out of the week first, so the slots it
/// held are free again. The user's slot is included even when the rules
/// would not have offered it, because the user may know better.
class EditCandidates {
  const EditCandidates(this.starts, this.rows, this.chosen);

  final List<int> starts;
  final List<List<double>> rows;

  /// Index into [starts] of the slot the user took.
  final int chosen;
}

EditCandidates? editCandidates(
  PlanInput input, {
  required String taskId,
  required int chunkIdx,
  required int chosenSlot,
  required int slots,
}) {
  final ctx = prepareContext(
    PlanInput(
      settings: input.settings,
      grid: input.grid,
      now: input.now,
      tasks: input.tasks,
      placements: input.placements,
      events: input.events,
      storedTravel: input.storedTravel,
      travel: input.travel,
      chooser: input.chooser,
      chooserUsed: input.chooserUsed,
      proposalId: input.proposalId,
      recordChoices: false,
    ),
  );
  final item = ctx.items.where((i) => i.id == taskId).firstOrNull;
  if (item == null) return null;
  final world = ctx.fixed.copy();
  final mine = [...item.placed]..sort((a, b) => a.start.compareTo(b.start));
  for (final other in ctx.items) {
    for (var k = 0; k < other.placed.length; k++) {
      if (other.id == taskId && k == chunkIdx) continue;
      final c = other.placed[k];
      world.occupy(
        c.start,
        c.slots,
        other.task.kind,
        other.task.place,
        mode: other.task.mode,
      );
    }
  }
  final part = item.task.copyWith(slots: slots, dueDay: nDays - 1);
  final starts = candidateStarts(
    part,
    world,
    times: ctx.options.travel,
    rules: ctx.options.rules,
    bufferSlots: ctx.options.bufferSlots,
    homePlace: ctx.options.homePlace,
  );
  if (!starts.contains(chosenSlot)) {
    starts
      ..add(chosenSlot)
      ..sort();
  }
  if (mine.isEmpty) return null;
  return EditCandidates(
    starts,
    buildFeatures(part, starts, world),
    starts.indexOf(chosenSlot),
  );
}

/// Plans the week in [input].
///
/// Tasks that are not done are placed around protected events, the slot
/// rules and travel times. A task already planned stays unless a more
/// important one needs the space. A task whose placements are all in another
/// week is left out, and one that missed its slot is placed again.
PlanResult planWeek(PlanInput input) {
  final grid = input.grid;
  final settings = input.settings;
  final ctx = prepareContext(input);
  final items = ctx.items;
  final fixed = ctx.fixed;
  final problems = ctx.problems;
  final outside = ctx.outsideWeek;
  final proposal = schedule(
    items: items,
    fixed: fixed,
    chooser: input.chooser,
    options: ctx.options,
  );

  final blocks = planTravel(
    proposal,
    input.travel,
    homePlace: ctx.options.homePlace,
    rules: ctx.options.rules,
  );
  final travel = [for (final b in blocks) _travel(grid, b)];
  final before = [
    for (final r in input.storedTravel)
      PlannedTravel(
        fromKey: r.fromKey,
        toKey: r.toKey,
        start: r.startAt,
        end: r.endAt,
        minutes: r.minutes,
        mode: r.mode,
        source: switch (r.source) {
          TravelSourceKind.provider => TravelSource.provider,
          TravelSourceKind.fixed => TravelSource.fixed,
          TravelSourceKind.estimate => TravelSource.estimate,
        },
      ),
  ];
  final travelChanges = TravelChanges(
    [
      for (final b in travel)
        if (!before.any(b.sameAs)) b,
    ],
    [
      for (final b in before)
        if (!travel.any(b.sameAs)) b,
    ],
    [
      for (final b in travel)
        if (before.any(b.sameAs)) b,
    ],
  );

  final places = <int>{
    for (final i in items) i.task.place,
    for (var s = 0; s < nSlots; s++)
      if (fixed.busy[s] && fixed.placeAt[s] >= 0) fixed.placeAt[s],
  };
  final modes = <int>{
    for (final i in items) i.task.mode,
    settings.defaultTravelMode,
  };

  return PlanResult(
    proposalId: input.proposalId,
    grid: grid,
    proposal: proposal,
    changes: [
      for (final c in proposal.changes)
        PlannedChange(
          c.itemId,
          c.kind,
          [for (final k in c.before) _chunk(grid, k)],
          [for (final k in c.after) _chunk(grid, k)],
          c.reason,
        ),
    ],
    travel: travel,
    travelChanges: travelChanges,
    pendingTravel: input.travel.pending(places, modes),
    problems: problems,
    outsideWeek: outside,
    chooser: input.chooserUsed,
  );
}
