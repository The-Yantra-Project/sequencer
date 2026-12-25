import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import 'format.dart';

/// The parts of a todo.txt line, shown as small labels.
class TodoChips extends StatelessWidget {
  const TodoChips(this.todo, {super.key});

  final TodoTask todo;

  @override
  Widget build(BuildContext context) {
    final labels = <(String, bool)>[
      if (todo.priority != null) ('(${todo.priority})', true),
      for (final p in todo.projects) ('+$p', false),
      for (final c in todo.contexts) ('@$c', false),
      if (todo.durationMinutes != null)
        (durationLabel(todo.durationMinutes!), false),
      if (todo.due != null) ('due ${todo.due}', false),
      if (todo.window != null)
        (
          '${minutesLabel(todo.window!.$1)}–${minutesLabel(todo.window!.$2)}',
          false,
        ),
      if (todo.place != null) ('at ${todo.place}', false),
      if (todo.mode != null) ('by ${travelModes[todo.mode!]}', false),
    ];
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final (text, strong) in labels)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: strong
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(text, style: Theme.of(context).textTheme.labelMedium),
          ),
      ],
    );
  }
}
