import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'block_colors.dart';
import 'day_items.dart';
import 'format.dart';

/// All seven days at once, as small coloured bars. Tap a day to see what is in it.
class CompactWeek extends StatelessWidget {
  const CompactWeek({super.key, required this.week});

  final WeekData week;
  static const double hourHeight = 17;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = Theme.of(context).colorScheme;
    final today = c.today;
    final days = [for (var d = 0; d < nDays; d++) week.grid.start.addDays(d)];
    final selected = c.selectedDay != null && days.contains(c.selectedDay)
        ? c.selectedDay!
        : (days.contains(today) ? today : days.first);
    var from = 7;
    var to = 22;
    for (final b in week.blocks) {
      from = from < b.startMin ~/ 60 ? from : b.startMin ~/ 60;
      to = to > (b.endMin + 59) ~/ 60 ? to : (b.endMin + 59) ~/ 60;
    }
    final hours = to - from;
    final chosen = week.blocks.where((b) => b.date == selected).toList()
      ..sort((a, b) => a.startMin.compareTo(b.startMin));
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(width: 28),
              for (final d in days)
                Expanded(
                  child: InkWell(
                    onTap: () => c.selectDay(d),
                    child: Semantics(
                      button: true,
                      selected: d == selected,
                      label:
                          '${longDayLabel(DateTime(d.year, d.month, d.day))}, ${week.blocks.where((b) => b.date == d).length} items',
                      child: Container(
                        color: d == selected ? s.secondaryContainer : null,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            Text(
                              DateFormat('E')
                                  .format(DateTime(d.year, d.month, d.day))
                                  .substring(0, 1),
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                            const SizedBox(height: 2),
                            Container(
                              width: 26,
                              height: 26,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: d == today ? s.primary : null,
                              ),
                              child: Text(
                                '${d.day}',
                                style: TextStyle(
                                  color: d == today ? s.onPrimary : null,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          Container(
            margin: const EdgeInsets.only(top: 4),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: s.outlineVariant),
                bottom: BorderSide(color: s.outlineVariant),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 28,
                  child: Column(
                    children: [
                      for (var h = from; h < to; h++)
                        SizedBox(
                          height: hourHeight,
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 3),
                              child: Text(
                                h.toString().padLeft(2, '0'),
                                style: Theme.of(context).textTheme.labelSmall
                                    ?.copyWith(fontSize: 9),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                for (final d in days)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => c.selectDay(d),
                      child: Container(
                        height: hours * hourHeight,
                        decoration: BoxDecoration(
                          color: d == selected
                              ? s.secondaryContainer.withValues(alpha: 0.4)
                              : null,
                          border: Border(
                            left: BorderSide(color: s.outlineVariant),
                          ),
                        ),
                        child: Stack(
                          children: [
                            for (final b in week.blocks.where(
                              (b) => b.date == d,
                            ))
                              Positioned(
                                top: (b.startMin - from * 60) / 60 * hourHeight,
                                left: 2,
                                right: 2,
                                height:
                                    ((b.endMin - b.startMin) / 60 * hourHeight -
                                            1)
                                        .clamp(4, 24 * hourHeight),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: blockFill(s, b.kind),
                                    borderRadius: BorderRadius.circular(2),
                                    border: Border(
                                      left: BorderSide(
                                        color: blockEdge(s, b.kind),
                                        width: 3,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 4),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              runSpacing: 4,
              children: [
                Text(
                  '${longDayLabel(DateTime(selected.year, selected.month, selected.day))} · ${chosen.length} ${chosen.length == 1 ? 'item' : 'items'}',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                TextButton(
                  onPressed: () => c.openDayInAgenda(selected),
                  child: const Text('Open in agenda'),
                ),
              ],
            ),
          ),
          if (chosen.isEmpty)
            Text(
              'Nothing on this day.',
              style: TextStyle(color: s.onSurfaceVariant),
            ),
          for (final b in chosen) DayItemTile(b),
          const SizedBox(height: 72),
        ],
      ),
    );
  }
}
