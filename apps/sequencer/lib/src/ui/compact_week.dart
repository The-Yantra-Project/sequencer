import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'day_items.dart';
import 'format.dart';
import 'theme.dart';

Color _barColor(ColorScheme s, BlockKind k) {
  final dark = s.brightness == Brightness.dark;
  return switch (k) {
    BlockKind.task => dark ? spruce400 : spruce600,
    BlockKind.event => const Color(0xFF94A3B8),
    BlockKind.travel => amber600,
    BlockKind.missed => const Color(0xFFEF4444),
    BlockKind.done => dark ? spruce600 : emerald600,
  };
}

/// All seven days at once, as small coloured bars. Tap a day to see what is in it.
class CompactWeek extends StatelessWidget {
  const CompactWeek({super.key, required this.week});

  final WeekData week;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final today = c.today;
    final days = [for (var d = 0; d < nDays; d++) week.grid.start.addDays(d)];
    final selected = c.selectedDay != null && days.contains(c.selectedDay)
        ? c.selectedDay!
        : (days.contains(today) ? today : days.first);
    final chosen = week.blocks.where((b) => b.date == selected).toList()
      ..sort((a, b) => a.startMin.compareTo(b.startMin));
    final border = dark ? obsidian800 : paper200;
    final muted = dark ? slate400 : slate500;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TextButton(
                onPressed: c.goToToday,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  minimumSize: const Size(0, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Today',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Tooltip(
                      message: 'Previous week',
                      child: InkWell(
                        onTap: () => c.shiftWeek(-1),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          child: Text('‹', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                    ),
                    Container(width: 1, height: 16, color: border),
                    Tooltip(
                      message: 'Next week',
                      child: InkWell(
                        onTap: () => c.shiftWeek(1),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 3,
                          ),
                          child: Text('›', style: TextStyle(fontSize: 15)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: dark ? obsidian900 : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < days.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _dayCell(context, c, days[i], selected, today),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${longDayLabel(DateTime(selected.year, selected.month, selected.day))} · ${chosen.length} ${chosen.length == 1 ? 'item' : 'items'}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: displayFont(
                    size: 12,
                    weight: FontWeight.w700,
                  ).copyWith(color: dark ? spruce300 : spruce700),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: () => c.openDayInAgenda(selected),
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 4,
                  ),
                  child: Text(
                    'Open in agenda',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: dark ? spruce300 : spruce700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (chosen.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'Nothing on this day.',
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ),
          for (final b in chosen) DayItemTile(b),
          const SizedBox(height: 72),
        ],
      ),
    );
  }

  Widget _dayCell(
    BuildContext context,
    AppController c,
    LocalDate d,
    LocalDate selected,
    LocalDate today,
  ) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final scheme = Theme.of(context).colorScheme;
    final isSelected = d == selected;
    final isToday = d == today;
    final blocks = week.blocks.where((b) => b.date == d).toList()
      ..sort((a, b) => a.startMin.compareTo(b.startMin));
    final fg = isSelected
        ? (dark ? spruce200 : spruce800)
        : (dark ? slate400 : slate500);
    return Semantics(
      button: true,
      selected: isSelected,
      label:
          '${longDayLabel(DateTime(d.year, d.month, d.day))}, ${blocks.length} ${blocks.length == 1 ? 'item' : 'items'}${isToday ? ', today' : ''}',
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => c.selectDay(d),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isSelected
                ? (dark ? spruce900.withValues(alpha: 0.6) : spruce100)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: dark ? spruce400 : spruce500, width: 1)
                : null,
          ),
          child: Column(
            children: [
              Text(
                _dayLetter(d),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${d.day}',
                style:
                    mono(
                      context,
                      size: 9.5,
                      weight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ).copyWith(
                      color: isSelected
                          ? (dark ? spruce300 : spruce700)
                          : (dark ? slate400 : slate400),
                    ),
              ),
              const SizedBox(height: 6),
              Container(
                height: 96,
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: dark ? obsidian950 : paper100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRect(
                  child: Column(
                    children: [
                      for (final b in blocks.take(5))
                        Container(
                          width: double.infinity,
                          height: 12,
                          margin: const EdgeInsets.only(bottom: 4),
                          decoration: BoxDecoration(
                            color: _barColor(scheme, b.kind),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _dayLetter(LocalDate d) => switch (d.weekday) {
  1 => 'M',
  2 => 'T',
  3 => 'W',
  4 => 'T',
  5 => 'F',
  6 => 'S',
  _ => 'S',
};
