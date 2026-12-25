import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'format.dart';

DateTime _plain(LocalDate d) => DateTime(d.year, d.month, d.day);

/// Picks a day from a month, with a dot under every day that has something.
Future<void> showJumpToDate(BuildContext context) async {
  final c = AppScope.of(context);
  final picked = await showDialog<LocalDate>(
    context: context,
    builder: (_) => _JumpDialog(controller: c),
  );
  if (picked != null) await c.jumpTo(picked);
}

class _JumpDialog extends StatefulWidget {
  const _JumpDialog({required this.controller});

  final AppController controller;

  @override
  State<_JumpDialog> createState() => _JumpDialogState();
}

class _JumpDialogState extends State<_JumpDialog> {
  late LocalDate _month;
  late LocalDate _selected;
  Set<LocalDate> _dots = const {};
  int _asked = 0;

  AppController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    final today = c.today;
    _selected = c.phoneView == PhoneView.week
        ? (c.selectedDay ?? today)
        : (c.agendaFocus ?? today);
    _month = LocalDate(_selected.year, _selected.month, 1);
    _loadDots();
  }

  Future<void> _loadDots() async {
    final ask = ++_asked;
    final dots = await c.datesWithItems(_month.addDays(-7), _month.addDays(42));
    if (mounted && ask == _asked) setState(() => _dots = dots);
  }

  void _moveMonth(int by) {
    final m = DateTime(_month.year, _month.month + by, 1);
    setState(() => _month = LocalDate(m.year, m.month, 1));
    _loadDots();
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final firstWeekday = switch (c.settings.weekStart) {
      'sunday' => 7,
      'saturday' => 6,
      _ => 1,
    };
    final lead = (_month.weekday - firstWeekday + 7) % 7;
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = <LocalDate?>[
      for (var i = 0; i < lead; i++) null,
      for (var d = 1; d <= daysInMonth; d++)
        LocalDate(_month.year, _month.month, d),
    ];
    final today = c.today;
    final initials = [
      for (var i = 0; i < 7; i++)
        longDayLabel(_plain(_month.addDays(-lead + i))).substring(0, 1),
    ];
    return AlertDialog(
      title: const Text('Jump to date'),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: 'Previous month',
                    onPressed: () => _moveMonth(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        monthLabel(_plain(_month)),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next month',
                    onPressed: () => _moveMonth(1),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final i in initials)
                    Expanded(
                      child: Center(
                        child: Text(
                          i,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              for (var row = 0; row < (cells.length + 6) ~/ 7; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final i = row * 7 + col;
                            final d = i < cells.length ? cells[i] : null;
                            if (d == null) return const SizedBox(height: 42);
                            final isToday = d == today;
                            final isSelected = d == _selected;
                            final hasItems = _dots.contains(d);
                            return Semantics(
                              button: true,
                              selected: isSelected,
                              label:
                                  '${longDayLabel(_plain(d))}${hasItems ? ', has items' : ''}${isToday ? ', today' : ''}',
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () => setState(() => _selected = d),
                                child: SizedBox(
                                  height: 42,
                                  child: Center(
                                    child: Container(
                                      width: 36,
                                      height: 36,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isToday ? s.primary : null,
                                        border: isSelected
                                            ? Border.all(
                                                color: s.tertiary,
                                                width: 2,
                                              )
                                            : null,
                                      ),
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              '${d.day}',
                                              softWrap: false,
                                              style: TextStyle(
                                                color: isToday
                                                    ? s.onPrimary
                                                    : null,
                                                fontWeight:
                                                    isSelected || isToday
                                                    ? FontWeight.w600
                                                    : null,
                                              ),
                                            ),
                                            Container(
                                              width: 4,
                                              height: 4,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: hasItems
                                                    ? (isToday
                                                          ? s.onPrimary
                                                          : s.primary)
                                                    : Colors.transparent,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'A dot marks a day with something in it.',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: s.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => setState(() {
            _selected = today;
            _month = LocalDate(today.year, today.month, 1);
            _loadDots();
          }),
          child: const Text('Today'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected),
          child: Text('Go to ${dayLabel(_plain(_selected))}'),
        ),
      ],
    );
  }
}
