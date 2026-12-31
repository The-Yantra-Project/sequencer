/// The use cases the app runs: plan the week, then apply what the user accepts.
library;

import 'dart:math';

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'plan_types.dart';
import 'planner.dart';
import 'travel_loader.dart';
import 'week_grid.dart';
import 'zone.dart';

/// What applying a plan wrote.
class ApplyReport {
  const ApplyReport({
    required this.placed,
    required this.split,
    required this.moved,
    required this.pushed,
    required this.travelAdded,
    required this.travelRemoved,
  });

  final int placed;
  final int split;
  final int moved;
  final int pushed;
  final int travelAdded;
  final int travelRemoved;

  /// True when the calendar needs writes.
  bool get changedAnything =>
      placed + split + moved + pushed + travelAdded + travelRemoved > 0;
}

/// Thrown when a plan is applied while long trips still need an answer.
class PlanBlockedException implements Exception {
  const PlanBlockedException(this.pending);

  final List<TravelKey> pending;

  @override
  String toString() =>
      'The plan cannot be applied until ${pending.length} long trip(s) are answered';
}

/// Where the rejection-based switch stands.
class GateStatus {
  const GateStatus({
    required this.switchedOff,
    required this.retryDue,
    required this.rejected,
    required this.total,
    required this.retryAt,
    required this.since,
  });

  /// True when the model is off because most recent proposals were rejected.
  final bool switchedOff;

  /// True when it was off but is due a fresh chance, which starts at the next
  /// plan.
  final bool retryDue;

  /// Proposals rejected, and counted, in the current window.
  final int rejected;
  final int total;

  /// When the model will be tried again by itself, or null if it will not.
  final DateTime? retryAt;

  /// The last fresh start, or null if there has not been one.
  final DateTime? since;
}

/// Plans the week from what is stored and writes the result back.
class PlanningService {
  PlanningService(
    this._db, {
    this.zone = const DeviceZone(),
    this.shippedWeightsJson,
    Random? random,
  }) : _random = random ?? Random.secure(),
       _tasks = TasksRepository(_db),
       _placements = PlacementsRepository(_db),
       _events = EventsRepository(_db),
       _settings = SettingsRepository(_db),
       _travel = TravelRepository(_db),
       _scorer = ScorerRepository(_db),
       _decisions = DecisionsRepository(_db),
       _state = AppStateRepository(_db),
       _loader = TravelLoader(_db);

  final SequencerDatabase _db;
  final ZoneClock zone;

  /// The scorer weights that ship with the app, used until the user's own
  /// learned weights exist.
  final String? shippedWeightsJson;
  final Random _random;
  final TasksRepository _tasks;
  final PlacementsRepository _placements;
  final EventsRepository _events;
  final SettingsRepository _settings;
  final TravelRepository _travel;
  final ScorerRepository _scorer;
  final DecisionsRepository _decisions;
  final AppStateRepository _state;
  final TravelLoader _loader;

  /// The device state key holding the last fresh start of the model.
  static const gateKey = 'model_gate_since';

  /// The stored settings, with any warnings from reading them.
  Future<SettingsResult> loadSettings() => _settings.load();

  /// Runs [body] in one database transaction.
  Future<T> atomically<T>(Future<T> Function() body) => _db.transaction(body);

  /// Records the user's answer for a long trip, so planning no longer waits
  /// on it. [key] numbers places as the settings list them.
  Future<void> answerTravel(
    TravelKey key,
    TravelPolicy policy, {
    int fixedMinutes = 0,
  }) async {
    final settings = (await _settings.load()).settings;
    final places = await PlacesRepository(_db).all();
    int? idOf(int index) {
      if (index < 0 || index >= settings.places.length) return null;
      return places
          .where((p) => p.name == settings.places[index].name)
          .firstOrNull
          ?.id;
    }

    final from = idOf(key.from);
    final to = idOf(key.to);
    if (from == null || to == null) {
      throw ArgumentError('That trip names a place that is not saved yet');
    }
    await _travel.setRule(from, to, key.mode, switch (policy) {
      TravelPolicy.full => TravelPolicyKind.full,
      TravelPolicy.fixed => TravelPolicyKind.fixed,
      TravelPolicy.none => TravelPolicyKind.none,
    }, fixedMinutes: fixedMinutes);
  }

  static const _weekStartDay = {'monday': 1, 'saturday': 6, 'sunday': 7};

  /// The first day of the week containing [now], by the week start setting.
  LocalDate weekStartFor(DateTime now, Settings settings) {
    final (today, _) = zone.fromUtc(now);
    final first = _weekStartDay[settings.weekStart] ?? 1;
    return today.addDays(-((today.weekday - first + 7) % 7));
  }

  String _newId() =>
      List.generate(8, (_) => _random.nextInt(16).toRadixString(16)).join();

  /// Whether the model is switched off for rejections, and when it will be
  /// tried again.
  ///
  /// Only decisions made since the last fresh start count, and the model
  /// needs a full window of them before it can be switched off again. A fresh
  /// start happens when the user asks ([tryModelAgain]) or by itself once
  /// `retry_model_after_days` have passed since the last model decision.
  Future<GateStatus> gateStatus(DateTime now, {Settings? settings}) async {
    final s = settings ?? (await _settings.load()).settings;
    final since = await _state.getTime(gateKey);
    final rate = await _decisions.acceptRate(s.rejectionWindow, since: since);
    final watching =
        s.mode == SchedulerMode.decisionModel && s.switchBackOnRejection;
    final tripped =
        watching &&
        rate.total >= s.rejectionWindow &&
        (1 - rate.rate!) > s.rejectionLimit;
    DateTime? retryAt;
    if (tripped && s.retryModelAfterDays > 0) {
      final last = await _decisions.latestModelDecision();
      if (last != null) {
        retryAt = last.add(Duration(days: s.retryModelAfterDays));
      }
    }
    return GateStatus(
      switchedOff: tripped && (retryAt == null || now.isBefore(retryAt)),
      retryDue: tripped && retryAt != null && !now.isBefore(retryAt),
      rejected: rate.total - rate.accepted,
      total: rate.total,
      retryAt: retryAt,
      since: since,
    );
  }

  /// Gives the model a fresh start: the proposals rejected so far no longer
  /// count, and it takes a full window of new ones to switch it off again.
  Future<void> tryModelAgain(DateTime now) => _state.setTime(gateKey, now);

  Future<(SlotChooser, ChooserUsed)> _chooser(
    Settings settings,
    DateTime now,
  ) async {
    if (settings.mode == SchedulerMode.algorithm) {
      return (const EarliestFitChooser(), ChooserUsed.algorithm);
    }
    final gate = await gateStatus(now, settings: settings);
    if (gate.switchedOff) {
      return (const EarliestFitChooser(), ChooserUsed.algorithmAfterRejections);
    }
    if (gate.retryDue) await tryModelAgain(now);
    final json = await _scorer.loadWeights() ?? shippedWeightsJson;
    if (json == null) {
      return (const EarliestFitChooser(), ChooserUsed.algorithm);
    }
    try {
      return (ModelChooser(LinearScorer.fromJson(json)), ChooserUsed.model);
    } on FormatException {
      return (const EarliestFitChooser(), ChooserUsed.algorithm);
    }
  }

  /// Plans the week that contains [now], or the one starting on [weekStart].
  ///
  /// Placements that ended before [now] without being completed are marked
  /// missed first, so they are placed again. [kept] tasks stay where they
  /// are and [excluded] tasks are left out, which is how unticking a change
  /// in the preview produces a new, consistent plan.
  Future<PlanResult> plan({
    required DateTime now,
    LocalDate? weekStart,
    Set<String> kept = const {},
    Set<String> excluded = const {},
  }) async => planWeek(
    await buildInput(
      now: now,
      weekStart: weekStart,
      kept: kept,
      excluded: excluded,
    ),
  );

  /// Reads everything a plan for the week needs, and marks blocks that ended
  /// before [now] as missed.
  Future<PlanInput> buildInput({
    required DateTime now,
    LocalDate? weekStart,
    Set<String> kept = const {},
    Set<String> excluded = const {},
  }) async {
    final settings = (await _settings.load()).settings;
    final grid = WeekGrid(weekStart ?? weekStartFor(now, settings), zone);
    await _placements.markMissed(now);
    final tasks = await _tasks.open();
    final (chooser, used) = await _chooser(settings, now);
    return PlanInput(
      settings: settings,
      grid: grid,
      now: now,
      tasks: tasks,
      placements: await _placements.forTasks(tasks.map((t) => t.id)),
      events: await _events.between(grid.startUtc, grid.endUtc),
      storedTravel: await _travel.blocks(within: (grid.startUtc, grid.endUtc)),
      travel: await _loader.load(settings, now),
      chooser: chooser,
      chooserUsed: used,
      proposalId: _newId(),
      kept: kept,
      excluded: excluded,
    );
  }

  /// Writes a plan: the new placements of every task that changed, and the
  /// travel blocks of the week. Throws [PlanBlockedException] while long
  /// trips are unanswered. A task keeps the calendar event id of each chunk
  /// that stays in the same position in its list, so the event is updated in
  /// place.
  Future<ApplyReport> apply(PlanResult plan) async {
    if (plan.blocked) throw PlanBlockedException(plan.pendingTravel);
    var placed = 0, split = 0, moved = 0, pushed = 0;
    await _db.transaction(() async {
      for (final c in plan.changes) {
        if (c.kind == ChangeKind.unchanged) continue;
        final old = await _placements.forTask(c.taskId);
        final inputs = [
          for (var i = 0; i < c.after.length; i++)
            PlacementInput(
              taskId: c.taskId,
              chunkIdx: i,
              chunkCount: c.after.length,
              startAt: c.after[i].start,
              endAt: c.after[i].end,
              slots: c.after[i].slots,
              eventId: i < old.length ? old[i].eventId : null,
            ),
        ];
        await _placements.apply(inputs, replacing: [c.taskId]);
        switch (c.kind) {
          case ChangeKind.placed:
            placed++;
          case ChangeKind.split:
            split++;
          case ChangeKind.moved:
            moved++;
          case ChangeKind.pushed:
            pushed++;
          case ChangeKind.unchanged:
            break;
        }
      }
      await _travel.replaceBlocks(
        [
          for (final t in plan.travel.where((t) => !t.infeasible))
            TravelBlockInput(
              fromKey: t.fromKey,
              toKey: t.toKey,
              startAt: t.start,
              endAt: t.end,
              mode: t.mode,
              minutes: t.minutes,
              source: switch (t.source) {
                TravelSource.provider => TravelSourceKind.provider,
                TravelSource.fixed => TravelSourceKind.fixed,
                TravelSource.estimate => TravelSourceKind.estimate,
              },
            ),
        ],
        within: (plan.grid.startUtc, plan.grid.endUtc),
      );
    });
    return ApplyReport(
      placed: placed,
      split: split,
      moved: moved,
      pushed: pushed,
      travelAdded: plan.travelChanges.added.length,
      travelRemoved: plan.travelChanges.removed.length,
    );
  }
}
