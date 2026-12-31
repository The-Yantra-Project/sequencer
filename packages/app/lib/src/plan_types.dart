/// What a planning run takes in and gives back, in real times.
library;

import 'package:sequencer_core/sequencer_core.dart';
import 'package:sequencer_data/sequencer_data.dart';

import 'week_grid.dart';

/// A block of time with real start and end instants (UTC).
class PlannedChunk {
  const PlannedChunk(this.start, this.end, this.slots);

  final DateTime start;
  final DateTime end;
  final int slots;

  @override
  bool operator ==(Object other) =>
      other is PlannedChunk &&
      other.start.isAtSameMomentAs(start) &&
      other.end.isAtSameMomentAs(end);

  @override
  int get hashCode =>
      Object.hash(start.millisecondsSinceEpoch, end.millisecondsSinceEpoch);

  @override
  String toString() => '$start-$end';
}

/// One line of the preview.
class PlannedChange {
  const PlannedChange(
    this.taskId,
    this.kind,
    this.before,
    this.after,
    this.reason,
  );

  final String taskId;
  final ChangeKind kind;
  final List<PlannedChunk> before;
  final List<PlannedChunk> after;
  final String reason;
}

/// A trip to put on the calendar.
class PlannedTravel {
  const PlannedTravel({
    required this.fromKey,
    required this.toKey,
    required this.start,
    required this.end,
    required this.minutes,
    required this.mode,
    required this.source,
    this.infeasible = false,
  });

  final String fromKey;
  final String toKey;
  final DateTime start;
  final DateTime end;
  final int minutes;
  final int mode;
  final TravelSource source;
  final bool infeasible;

  String get key => '$fromKey>$toKey';

  /// Same trip at the same instants. Stored times read back as local times, so
  /// instants are compared, not the values.
  bool sameAs(PlannedTravel o) =>
      key == o.key &&
      start.isAtSameMomentAs(o.start) &&
      end.isAtSameMomentAs(o.end) &&
      minutes == o.minutes;
}

/// What happens to travel blocks if the plan is applied.
class TravelChanges {
  const TravelChanges(this.added, this.removed, this.unchanged);

  final List<PlannedTravel> added;
  final List<PlannedTravel> removed;
  final List<PlannedTravel> unchanged;
}

/// A task that could not be planned, or was planned with a caveat.
class TaskProblem {
  const TaskProblem(this.taskId, this.messages, {this.blocking = true});

  final String taskId;
  final List<String> messages;

  /// True when the task was left out of the plan.
  final bool blocking;
}

/// Which chooser made the plan.
enum ChooserUsed { algorithm, model, algorithmAfterRejections }

/// A full proposal in real times, ready for the preview.
class PlanResult {
  const PlanResult({
    required this.proposalId,
    required this.grid,
    required this.proposal,
    required this.changes,
    required this.travel,
    required this.travelChanges,
    required this.pendingTravel,
    required this.problems,
    required this.outsideWeek,
    required this.chooser,
  });

  final String proposalId;
  final WeekGrid grid;
  final Proposal proposal;
  final List<PlannedChange> changes;
  final List<PlannedTravel> travel;
  final TravelChanges travelChanges;

  /// Long trips the user has not answered yet. The plan cannot be applied
  /// until this is empty.
  final List<TravelKey> pendingTravel;
  final List<TaskProblem> problems;

  /// Tasks already planned in another week, left alone.
  final List<String> outsideWeek;
  final ChooserUsed chooser;

  List<PlanWarning> get warnings => proposal.warnings;

  bool get blocked => pendingTravel.isNotEmpty;

  /// Changes that would write something.
  Iterable<PlannedChange> get effective =>
      changes.where((c) => c.kind != ChangeKind.unchanged);
}

/// Everything a pure planning run needs.
class PlanInput {
  const PlanInput({
    required this.settings,
    required this.grid,
    required this.now,
    required this.tasks,
    required this.placements,
    required this.events,
    required this.storedTravel,
    required this.travel,
    required this.chooser,
    required this.chooserUsed,
    required this.proposalId,
    this.kept = const {},
    this.excluded = const {},
    this.recordChoices = true,
  });

  final Settings settings;
  final WeekGrid grid;
  final DateTime now;
  final List<StoredTask> tasks;
  final List<PlacementRow> placements;
  final List<EventRow> events;
  final List<TravelBlockRow> storedTravel;
  final TravelTimes travel;
  final SlotChooser chooser;
  final ChooserUsed chooserUsed;
  final String proposalId;

  /// Tasks that must stay where they are, as when the user unticks a move.
  final Set<String> kept;

  /// Tasks left out of this run.
  final Set<String> excluded;

  /// Keep what the chooser saw, for learning.
  final bool recordChoices;
}
