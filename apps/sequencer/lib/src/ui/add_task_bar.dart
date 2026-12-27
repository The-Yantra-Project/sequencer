import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'theme.dart';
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

  void _insertToken(String tok) {
    final base = _text.text.trim();
    final next = base.isEmpty ? '$tok ' : '$base $tok ';
    _text.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
    setState(() => _parsed = TodoTask.parse(next));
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
                    style: mono(context, size: 13),
                    decoration: const InputDecoration(
                      labelText: 'Add a task',
                      hintText:
                          '(A) Write report @deep dur:2h due:2026-12-30 loc:office',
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
            if (widget.autofocus && !hasText) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final tok in const [
                    '(A)',
                    'dur:1h',
                    '@deep',
                    '+work',
                  ])
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: () => _insertToken(tok),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: scheme.outlineVariant.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Text(tok, style: mono(context, size: 11)),
                      ),
                    ),
                ],
              ),
            ],
            if (hasText) ...[
              const SizedBox(height: 8),
              TodoChips(_parsed),
              if (_parsed.durationMinutes == null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: scheme.tertiaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 14,
                        color: scheme.onTertiaryContainer,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'No duration yet. Add dur:1h so it can be scheduled.',
                          style: TextStyle(
                            color: scheme.onTertiaryContainer,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              for (final w in warnings)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    w.toString(),
                    style: TextStyle(color: scheme.error, fontSize: 12),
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
