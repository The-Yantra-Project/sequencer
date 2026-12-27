import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';

const _dayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// "Every day", "Mon–Fri", "Sat, Sun".
String daysLabel(Set<int> days) {
  if (days.length == 7) return 'Every day';
  final sorted = days.toList()..sort();
  if (sorted.length == 5 && sorted.first == 1 && sorted.last == 5) {
    return 'Mon–Fri';
  }
  return sorted.map((d) => _dayNames[d - 1]).join(', ');
}

String describeSlot(TimeSlot t) {
  final crosses = t.endMin <= t.startMin;
  final times =
      '${formatClock(t.startMin)}–${formatClock(t.endMin)}${crosses ? ' (next day)' : ''}';
  final what = switch (t.rule) {
    SlotRule.blocked => 'Nothing goes here',
    SlotRule.context => 'Only ${t.contexts.map((c) => '@$c').join(' ')}',
    SlotRule.free => 'Anything goes',
  };
  final strength = t.rule == SlotRule.free
      ? ''
      : (t.severity == Severity.hard
            ? ', never broken'
            : ', broken only if nothing else fits');
  return '$times · ${daysLabel(t.days)} · $what$strength';
}

class SlotsPage extends StatelessWidget {
  const SlotsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.settings;
    final scheme = Theme.of(context).colorScheme;

    Future<void> save(List<TimeSlot> slots) =>
        c.saveSettings(s.copyWith(slots: slots));

    Future<void> edit(int? index) async {
      final result = await showSlotEditor(
        context,
        initial: index == null ? null : s.slots[index],
      );
      if (result == null) return;
      final next = [...s.slots];
      if (index == null) {
        next.add(result);
      } else {
        next[index] = result;
      }
      await save(next);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Time slots')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(null),
        icon: const Icon(Icons.add),
        label: const Text('Add slot'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text(
            'Slots tell the scheduler where things may go. A blocked slot keeps tasks out, such as sleep. A context slot is for tasks with that context only, such as office hours for @work. A slot that is never broken is a hard rule. One that is broken only if nothing else fits is soft, and the preview then warns you.',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Text(
            'A typical week with these slots',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 8),
          SlotsPreview(slots: s.slots),
          const SizedBox(height: 8),
          const _Legend(),
          const SizedBox(height: 16),
          if (s.slots.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'No slots. Tasks may go at any time of day.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          for (var i = 0; i < s.slots.length; i++)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                onTap: () => edit(i),
                title: Text(s.slots[i].name),
                subtitle: Text(describeSlot(s.slots[i])),
                trailing: IconButton(
                  tooltip: 'Delete ${s.slots[i].name}',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => save([...s.slots]..removeAt(i)),
                ),
              ),
            ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => save(Settings.defaults().slots),
            child: const Text('Reset to the default slots'),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    Widget item(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(color: s.outlineVariant),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
    return Wrap(
      spacing: 16,
      runSpacing: 6,
      children: [
        item(s.surface, 'Free'),
        item(s.primaryContainer, 'Context only'),
        item(s.tertiaryContainer, 'Blocked, soft'),
        item(s.onSurface.withValues(alpha: 0.75), 'Blocked, hard'),
      ],
    );
  }
}

/// A week at a glance: a row per day, a cell per half hour, coloured by the
/// rule that applies there.
class SlotsPreview extends StatelessWidget {
  const SlotsPreview({super.key, required this.slots});

  final List<TimeSlot> slots;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final grid = compileSlots(slots);
    return Semantics(
      label: 'A picture of the week with your slots. The slots are listed below it.',
      excludeSemantics: true,
      child: SizedBox(
        height: 7 * 16 + 20,
        child: CustomPaint(
          painter: _PreviewPainter(
            grid: grid,
            free: s.surface,
            context: s.primaryContainer,
            soft: s.tertiaryContainer,
            hard: s.onSurface.withValues(alpha: 0.75),
            line: s.outlineVariant,
            text: s.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

class _PreviewPainter extends CustomPainter {
  _PreviewPainter({
    required this.grid,
    required this.free,
    required this.context,
    required this.soft,
    required this.hard,
    required this.line,
    required this.text,
  });

  final List<List<SlotCell>> grid;
  final Color free;
  final Color context;
  final Color soft;
  final Color hard;
  final Color line;
  final Color text;

  @override
  void paint(Canvas canvas, Size size) {
    const labelWidth = 34.0;
    const top = 16.0;
    final cellW = (size.width - labelWidth) / slotsPerDay;
    final rowH = (size.height - top) / 7;
    final paint = Paint();
    for (var d = 0; d < 7; d++) {
      for (var c = 0; c < slotsPerDay; c++) {
        final cell = grid[d][c];
        paint.color = switch (cell.rule) {
          SlotRule.free => free,
          SlotRule.context => context,
          SlotRule.blocked => cell.severity == Severity.hard ? hard : soft,
        };
        canvas.drawRect(
          Rect.fromLTWH(
            labelWidth + c * cellW,
            top + d * rowH,
            cellW + 0.5,
            rowH - 1,
          ),
          paint,
        );
      }
      _text(
        canvas,
        _dayNames[d],
        Offset(0, top + d * rowH + (rowH - 12) / 2),
        11,
      );
    }
    final border = Paint()
      ..color = line
      ..style = PaintingStyle.stroke;
    canvas.drawRect(
      Rect.fromLTWH(
        labelWidth,
        top,
        size.width - labelWidth,
        size.height - top - 1,
      ),
      border,
    );
    for (final h in [0, 6, 12, 18]) {
      final x = labelWidth + h * 2 * cellW;
      canvas.drawLine(Offset(x, top), Offset(x, size.height - 1), border);
      _text(canvas, h.toString().padLeft(2, '0'), Offset(x + 2, 0), 10);
    }
  }

  void _text(Canvas canvas, String t, Offset at, double size) {
    final p = TextPainter(
      text: TextSpan(
        text: t,
        style: TextStyle(color: text, fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    p.paint(canvas, at);
  }

  @override
  bool shouldRepaint(_PreviewPainter old) =>
      old.grid != grid || old.free != free || old.hard != hard;
}

/// A form for one slot. Returns the slot, or null when cancelled.
Future<TimeSlot?> showSlotEditor(BuildContext context, {TimeSlot? initial}) =>
    showModalBottomSheet<TimeSlot>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheet) => _SlotEditor(initial: initial),
    );

class _SlotEditor extends StatefulWidget {
  const _SlotEditor({this.initial});

  final TimeSlot? initial;

  @override
  State<_SlotEditor> createState() => _SlotEditorState();
}

class _SlotEditorState extends State<_SlotEditor> {
  late final TextEditingController _name;
  late final TextEditingController _start;
  late final TextEditingController _end;
  late final TextEditingController _contexts;
  late Set<int> _days;
  late SlotRule _rule;
  late Severity _severity;

  @override
  void initState() {
    super.initState();
    final t = widget.initial;
    _name = TextEditingController(text: t?.name ?? '');
    _start = TextEditingController(text: formatClock(t?.startMin ?? 12 * 60));
    _end = TextEditingController(text: formatClock(t?.endMin ?? 13 * 60));
    _contexts = TextEditingController(
      text: t?.contexts.map((c) => '@$c').join(' ') ?? '',
    );
    _days = {
      ...(t?.days ?? const {1, 2, 3, 4, 5, 6, 7}),
    };
    _rule = t?.rule ?? SlotRule.blocked;
    _severity = t?.severity ?? Severity.soft;
  }

  @override
  void dispose() {
    _name.dispose();
    _start.dispose();
    _end.dispose();
    _contexts.dispose();
    super.dispose();
  }

  List<String> get _contextList => [
    for (final w in _contexts.text.split(RegExp(r'[\s,]+')))
      if (w.replaceFirst('@', '').trim().isNotEmpty)
        w.replaceFirst('@', '').trim().toLowerCase(),
  ];

  String? get _problem {
    if (_name.text.trim().isEmpty) return 'Give the slot a name.';
    final a = parseClock(_start.text);
    final b = parseClock(_end.text);
    if (a == null || b == null) {
      return 'Write times as HH:MM, for example 09:30.';
    }
    if (a == b) {
      return 'The start and end must differ. For a slot that crosses midnight, make the end earlier than the start.';
    }
    if (_days.isEmpty) return 'Pick at least one day.';
    if (_rule == SlotRule.context && _contextList.isEmpty) {
      return 'Name at least one context, such as @work.';
    }
    return null;
  }

  Future<void> _pick(TextEditingController field) async {
    final now = parseClock(field.text) ?? 0;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now ~/ 60, minute: now % 60),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t != null) {
      setState(() => field.text = formatClock(t.hour * 60 + t.minute));
    }
  }

  void _save() {
    final a = parseClock(_start.text)!;
    final b = parseClock(_end.text)!;
    Navigator.pop(
      context,
      TimeSlot(
        name: _name.text.trim(),
        startMin: a,
        endMin: b,
        days: {..._days},
        rule: _rule,
        contexts: _rule == SlotRule.context ? _contextList : const [],
        severity: _severity,
        extra: widget.initial?.extra ?? const {},
      ),
    );
  }

  Widget _time(String label, TextEditingController c) => Expanded(
    child: TextField(
      controller: c,
      keyboardType: TextInputType.datetime,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        isDense: true,
        suffixIcon: IconButton(
          tooltip: 'Pick $label time',
          icon: const Icon(Icons.schedule),
          onPressed: () => _pick(c),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final problem = _problem;
    final a = parseClock(_start.text);
    final b = parseClock(_end.text);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.initial == null ? 'New slot' : 'Edit slot',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _name,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'Name',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _time('Start', _start),
                const SizedBox(width: 12),
                _time('End', _end),
              ],
            ),
            if (a != null && b != null && b < a)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Ends the next day.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 12),
            Text('Days', style: Theme.of(context).textTheme.labelLarge),
            Wrap(
              spacing: 6,
              children: [
                for (var d = 1; d <= 7; d++)
                  FilterChip(
                    label: Text(_dayNames[d - 1]),
                    selected: _days.contains(d),
                    onSelected: (v) =>
                        setState(() => v ? _days.add(d) : _days.remove(d)),
                  ),
              ],
            ),
            Wrap(
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () =>
                      setState(() => _days = {1, 2, 3, 4, 5, 6, 7}),
                  child: const Text('Every day'),
                ),
                TextButton(
                  onPressed: () => setState(() => _days = {1, 2, 3, 4, 5}),
                  child: const Text('Weekdays'),
                ),
                TextButton(
                  onPressed: () => setState(() => _days = {6, 7}),
                  child: const Text('Weekends'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'What goes here',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 4),
            Wrap(
              spacing: 8,
              children: [
                for (final (rule, label) in [
                  (SlotRule.blocked, 'Nothing'),
                  (SlotRule.context, 'Only some'),
                  (SlotRule.free, 'Anything'),
                ])
                  ChoiceChip(
                    label: Text(label),
                    selected: _rule == rule,
                    onSelected: (_) => setState(() => _rule = rule),
                  ),
              ],
            ),
            if (_rule == SlotRule.context) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _contexts,
                onChanged: (_) => setState(() {}),
                decoration: const InputDecoration(
                  labelText: 'Contexts allowed',
                  hintText: '@work @admin',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
            if (_rule != SlotRule.free) ...[
              const SizedBox(height: 12),
              Text(
                'If nothing else fits',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                children: [
                  for (final (sev, label) in [
                    (Severity.soft, 'Break it, and warn me'),
                    (Severity.hard, 'Never break it'),
                  ])
                    ChoiceChip(
                      label: Text(label),
                      selected: _severity == sev,
                      onSelected: (_) => setState(() => _severity = sev),
                    ),
                ],
              ),
            ],
            if (problem != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(problem, style: TextStyle(color: scheme.error)),
              ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 8,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: problem == null ? _save : null,
                  child: const Text('Save slot'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
