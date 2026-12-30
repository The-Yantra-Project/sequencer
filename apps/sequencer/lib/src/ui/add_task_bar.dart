import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'theme.dart';
import 'todo_chips.dart';

enum TaskInputVariant { weekHeader, queuePhone, queueDesktop }

/// A single-line todo.txt composer, styled for each of the three desktop and
/// phone header layouts.
class TaskInputForm extends StatefulWidget {
  const TaskInputForm({
    super.key,
    required this.variant,
    this.onAdded,
  });

  final TaskInputVariant variant;
  final VoidCallback? onAdded;

  @override
  State<TaskInputForm> createState() => _TaskInputFormState();
}

class _TaskInputFormState extends State<TaskInputForm> {
  final _text = TextEditingController();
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
    setState(() => _adding = false);
    widget.onAdded?.call();
    if (task.row.durationMin == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Added. Add dur:1h so it can be scheduled.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? obsidian700 : paper300;
    final hasText = _text.text.trim().isNotEmpty;

    final input = TextField(
      controller: _text,
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => _add(),
      onChanged: (_) => setState(() {}),
      style: mono(context, size: 12).copyWith(
        color: dark ? slate100 : slate900,
      ),
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: switch (widget.variant) {
          TaskInputVariant.weekHeader =>
            'Add a task in todo.txt… e.g. (A) Write report +work @deep dur:2h due:2026-12-30',
          TaskInputVariant.queuePhone => '(A) Task +proj @deep dur:1h',
          TaskInputVariant.queueDesktop =>
            '(A) Write proposal +work @deep dur:90m due:2026-12-30 loc:office by:bike',
        },
        hintStyle: mono(context, size: 12).copyWith(
          color: dark ? slate500 : slate400,
          fontWeight: FontWeight.w400,
        ),
      ),
    );

    final button = FilledButton(
      onPressed: hasText && !_adding ? _add : null,
      style: FilledButton.styleFrom(
        backgroundColor: spruce600,
        foregroundColor: Colors.white,
        disabledBackgroundColor: spruce600.withValues(alpha: 0.4),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.85),
        elevation: 0,
        minimumSize: const Size(0, 28),
        padding: EdgeInsets.symmetric(
          horizontal: widget.variant == TaskInputVariant.queuePhone ? 10 : 12,
          vertical: widget.variant == TaskInputVariant.queueDesktop ? 8 : 4,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(
            widget.variant == TaskInputVariant.weekHeader ? 8 : 12,
          ),
        ),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      child: Text(
        widget.variant == TaskInputVariant.queueDesktop ? 'Add Task' : 'Add',
      ),
    );

    switch (widget.variant) {
      case TaskInputVariant.weekHeader:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: dark
                ? obsidian850
                : paper100.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Text(
                '+',
                style: mono(context, size: 12, weight: FontWeight.w700)
                    .copyWith(color: dark ? spruce400 : spruce600),
              ),
              const SizedBox(width: 8),
              Expanded(child: input),
              const SizedBox(width: 8),
              button,
            ],
          ),
        );
      case TaskInputVariant.queuePhone:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: dark ? obsidian900 : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Expanded(child: input),
              const SizedBox(width: 8),
              button,
            ],
          ),
        );
      case TaskInputVariant.queueDesktop:
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: dark ? obsidian900 : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: dark ? obsidian800 : paper200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: dark ? 0.22 : 0.04),
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: input,
                ),
              ),
              const SizedBox(width: 8),
              button,
            ],
          ),
        );
    }
  }
}

/// The todo.txt composer inside the phone bottom sheet.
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


  bool _chipAlreadyShown(String tok) {
    if (tok == '(A)' || tok == '(B)' || tok == '(C)') {
      return _parsed.priority != null;
    }
    if (tok.startsWith('@')) return _parsed.contexts.contains(tok.substring(1));
    if (tok.startsWith('+')) return _parsed.projects.contains(tok.substring(1));
    return false;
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final warnings = _parsed.warnings;
    final hasText = _text.text.trim().isNotEmpty;
    final border = dark ? obsidian700 : paper300;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: dark ? obsidian700 : slate300,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Add a task',
            style: displayFont(size: 16, weight: FontWeight.w700).copyWith(
              color: dark ? slate100 : slate900,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _text,
            autofocus: widget.autofocus,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _add(),
            onChanged: (v) => setState(() => _parsed = TodoTask.parse(v)),
            style: mono(context, size: 12).copyWith(
              color: dark ? slate100 : slate900,
            ),
            decoration: InputDecoration(
              hintText: '(A) Write report +work @deep dur:2h',
              hintStyle: mono(context, size: 12).copyWith(
                color: dark ? slate500 : slate400,
              ),
              filled: true,
              fillColor: dark ? obsidian950 : Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 11,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: spruce600, width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final tok in const [
                '(A)',
                'dur:1h',
                '@deep',
                '+work',
                'due:2026-12-30',
              ])
                if (!_chipAlreadyShown(tok))
                Material(
                  color: dark
                      ? obsidian800
                      : paper200.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _insertToken(tok),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: Text(
                        tok,
                        style: mono(context, size: 10.5).copyWith(
                          color: dark ? slate200 : slate700,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (hasText) ...[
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
                  color: dark
                      ? amber950.withValues(alpha: 0.4)
                      : amber50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'No duration yet. Add dur:1h so it can be scheduled.',
                  style: TextStyle(
                    fontSize: 10.5,
                    color: dark ? amber300 : amber800,
                  ),
                ),
              ),
            for (final w in warnings)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  w.toString(),
                  style: TextStyle(color: scheme.error, fontSize: 11),
                ),
              ),
          ] else
            Text.rich(
              TextSpan(
                style: TextStyle(
                  fontSize: 11,
                  color: dark ? slate400 : slate500,
                ),
                children: const [
                  TextSpan(text: 'Type todo.txt tags like '),
                  TextSpan(
                    text: 'dur:1h',
                    style: TextStyle(fontFamily: 'JetBrains Mono'),
                  ),
                  TextSpan(text: ', '),
                  TextSpan(
                    text: '@deep',
                    style: TextStyle(fontFamily: 'JetBrains Mono'),
                  ),
                  TextSpan(text: '…'),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                style: TextButton.styleFrom(
                  foregroundColor: dark ? slate400 : slate500,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                ),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: hasText && !_adding ? _add : null,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the add-task line in a sheet, for narrow screens.
Future<void> showAddTaskSheet(BuildContext context) {
  final c = AppScope.of(context);
  final dark = Theme.of(context).brightness == Brightness.dark;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    backgroundColor: dark ? obsidian900 : paper50,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      side: BorderSide.none,
    ),
    builder: (sheet) => AppScope(
      controller: c,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          20,
          20,
          32 + MediaQuery.viewInsetsOf(sheet).bottom,
        ),
        child: AddTaskBar(
          autofocus: true,
          onAdded: () => Navigator.of(sheet).pop(),
        ),
      ),
    ),
  );
}
