import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'todo_chips.dart';

/// A line to type a task in todo.txt form, with what it was understood as.
class AddTaskBar extends StatefulWidget {
  const AddTaskBar({super.key, this.onAdded, this.autofocus = false});

  /// Called after a task was added.
  final VoidCallback? onAdded;
  final bool autofocus;

  @override
  State<AddTaskBar> createState() => _AddTaskBarState();
}

class _AddTaskBarState extends State<AddTaskBar> {
  final _text = TextEditingController();
  TodoTask _parsed = TodoTask.parse('');
  bool _adding = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final line = _text.text.trim();
    if (line.isEmpty || _adding) return;
    setState(() => _adding = true);
    final c = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final task = await c.addTask(line);
    if (!mounted) return;
    _text.clear();
    setState(() {
      _parsed = TodoTask.parse('');
      _adding = false;
    });
    widget.onAdded?.call();
    if (task.row.durationMin == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Added. Add a duration such as dur:1h so it can be scheduled.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final warnings = _parsed.warnings;
    final hasText = _text.text.trim().isNotEmpty;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _text,
                    autofocus: widget.autofocus,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _add(),
                    onChanged: (v) =>
                        setState(() => _parsed = TodoTask.parse(v)),
                    style: const TextStyle(fontFamily: 'monospace'),
                    decoration: const InputDecoration(
                      labelText: 'Add a task',
                      hintText: '(A) Write report @deep dur:2h due:2026-12-30 loc:office',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: hasText && !_adding ? _add : null,
                  child: const Text('Add'),
                ),
              ],
            ),
            if (hasText) ...[
              const SizedBox(height: 8),
              TodoChips(_parsed),
              if (_parsed.durationMinutes == null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'No duration yet. Add dur:1h so it can be scheduled.',
                    style: TextStyle(color: scheme.onSurfaceVariant),
                  ),
                ),
              for (final w in warnings)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    w.toString(),
                    style: TextStyle(color: scheme.error),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Opens the add-task line in a sheet, for narrow screens.
Future<void> showAddTaskSheet(BuildContext context) {
  final c = AppScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheet) => AppScope(
      controller: c,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(sheet).bottom,
        ),
        child: AddTaskBar(
          autofocus: true,
          onAdded: () => Navigator.of(sheet).pop(),
        ),
      ),
    ),
  );
}
