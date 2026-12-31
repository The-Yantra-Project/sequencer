/// Turns a parsed todo.txt line into a schedulable [Task].
library;

import 'sim.dart';
import 'todotxt.dart';

/// The user's settings that give a line its meaning.
///
/// [kindOfContext] maps a context such as `deep` to an index into [kinds].
/// [placeByName] maps a lowercase place name to a place index, and
/// [placeOfContext] maps a context to the place it defaults to.
class MappingConfig {
  const MappingConfig({
    required this.weekStart,
    this.kindOfContext = const {},
    this.placeByName = const {},
    this.placeOfContext = const {},
    this.defaultKind = 1,
    this.defaultPlace = 0,
    this.defaultMode = 1,
  });

  final LocalDate weekStart;
  final Map<String, int> kindOfContext;
  final Map<String, int> placeByName;
  final Map<String, int> placeOfContext;
  final int defaultKind;
  final int defaultPlace;
  final int defaultMode;
}

/// The outcome of mapping one line.
///
/// [task] is null when the line cannot be scheduled, with the reasons in
/// [problems]. A task can come with problems too, for example a place that
/// still needs geocoding.
class TaskMapping {
  const TaskMapping(this.task, this.problems);

  final Task? task;
  final List<String> problems;
}

/// Maps [line] to a task for the week that starts on [config.weekStart].
TaskMapping toTask(TodoTask line, MappingConfig config) {
  final problems = <String>[];
  if (line.done) return const TaskMapping(null, ['already done']);
  final minutes = line.durationMinutes;
  if (minutes == null) {
    return TaskMapping(null, [
      line.tag('dur') == null
          ? 'no dur: tag, so the time needed is unknown'
          : 'dur: is not a valid duration',
    ]);
  }

  var kind = config.defaultKind;
  for (final c in line.contexts) {
    final k = config.kindOfContext[c.toLowerCase()];
    if (k != null) {
      kind = k;
      break;
    }
  }

  var place = config.defaultPlace;
  final loc = line.place;
  if (loc != null) {
    final found = config.placeByName[loc.toLowerCase()];
    if (found != null) {
      place = found;
    } else {
      problems.add('place "$loc" is not in your places; it needs geocoding');
    }
  } else {
    for (final c in line.contexts) {
      final p = config.placeOfContext[c.toLowerCase()];
      if (p != null) {
        place = p;
        break;
      }
    }
  }

  final due = line.due;
  final dueDay = due == null
      ? nDays - 1
      : due.daysSince(config.weekStart).clamp(0, nDays - 1);
  final w = line.window;
  final priority = switch (line.priority) {
    'A' => 0,
    'B' => 1,
    _ => 2,
  };

  return TaskMapping(
    Task(
      kind: kind,
      slots: ((minutes + workMin - 1) ~/ workMin).clamp(1, 1000),
      priority: priority,
      dueDay: dueDay,
      window: w == null
          ? null
          : (w.$1 ~/ slotMin, (w.$2 + slotMin - 1) ~/ slotMin),
      place: place,
      mode: line.mode ?? config.defaultMode,
      contexts: [for (final c in line.contexts) c.toLowerCase()],
    ),
    problems,
  );
}
