import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'format.dart';
import 'theme.dart';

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
    final dark = Theme.of(context).brightness == Brightness.dark;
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
    final muted = const Color(0xFF94A3B8);
    return AlertDialog(
      backgroundColor: dark ? const Color(0xFF121917) : Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: dark ? const Color(0xFF2A3734) : const Color(0xFFE8E5DC),
        ),
      ),
      titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      contentPadding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      title: Text(
        'Jump to date',
        style: displayFont(
          size: 14,
          weight: FontWeight.w700,
        ).copyWith(color: s.onSurface),
      ),
      content: SizedBox(
        width: 340,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _navButton(
                    context,
                    tooltip: 'Previous month',
                    icon: Icons.chevron_left,
                    onTap: () => _moveMonth(-1),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        monthLabel(_plain(_month)),
                        style: displayFont(
                          size: 14,
                          weight: FontWeight.w700,
                        ).copyWith(color: s.onSurface),
                      ),
                    ),
                  ),
                  _navButton(
                    context,
                    tooltip: 'Next month',
                    icon: Icons.chevron_right,
                    onTap: () => _moveMonth(1),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  for (final i in initials)
                    Expanded(
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            i,
                            style: mono(
                              context,
                              size: 10,
                            ).copyWith(color: muted),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              for (var row = 0; row < (cells.length + 6) ~/ 7; row++)
                Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final i = row * 7 + col;
                            final d = i < cells.length ? cells[i] : null;
                            if (d == null) return const SizedBox(height: 40);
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
                                  height: 40,
                                  child: Center(
                                    child: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: isSelected
                                            ? s.primary
                                            : Colors.transparent,
                                        border: isToday && !isSelected
                                            ? Border.all(color: s.primary)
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
                                              style:
                                                  mono(
                                                    context,
                                                    size: 11,
                                                    weight: isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                  ).copyWith(
                                                    color: isSelected
                                                        ? Colors.white
                                                        : (isToday
                                                              ? s.primary
                                                              : s.onSurface),
                                                  ),
                                            ),
                                            const SizedBox(height: 1),
                                            Container(
                                              width: 3.5,
                                              height: 3.5,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: hasItems
                                                    ? (isSelected
                                                          ? Colors.white
                                                          : (dark
                                                                ? spruce300
                                                                : spruce600))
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
              const SizedBox(height: 6),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => setState(() {
                      _selected = today;
                      _month = LocalDate(today.year, today.month, 1);
                      _loadDots();
                    }),
                    style: TextButton.styleFrom(
                      foregroundColor: dark
                          ? const Color(0xFF72C7B0)
                          : const Color(0xFF095548),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(0, 34),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Today'),
                  ),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: dark
                              ? const Color(0xFFCBD5E1)
                              : const Color(0xFF475569),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 34),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, _selected),
                        style: FilledButton.styleFrom(
                          backgroundColor: s.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          minimumSize: const Size(0, 34),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text('Go to ${dayLabel(_plain(_selected))}'),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navButton(
    BuildContext context, {
    required String tooltip,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(
        icon,
        size: 18,
        color: dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
      ),
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: Colors.transparent,
        side: BorderSide.none,
      ),
    );
  }
}
