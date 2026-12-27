import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'add_task_bar.dart';
import 'format.dart';
import 'agenda_pane.dart';
import 'block_colors.dart';
import 'compact_week.dart';
import 'jump_dialog.dart';
import 'preview_page.dart';
import 'theme.dart';

class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final week = c.week;
    final s = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: week == null
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, box) {
                final wide = box.maxWidth >= 840;
                final banner = c.reviewCount > 0
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                          decoration: BoxDecoration(
                            color: s.tertiaryContainer,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: s.tertiary.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.bolt,
                                size: 18,
                                color: s.onTertiaryContainer,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  c.reviewCount == 1
                                      ? 'Your calendar changed. 1 planned task would have to move.'
                                      : 'Your calendar changed. ${c.reviewCount} planned tasks would have to move.',
                                  style: TextStyle(
                                    color: s.onTertiaryContainer,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: s.tertiary,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () => openPreview(context),
                                child: const Text('Review'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : const SizedBox.shrink();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (wide)
                      const AddTaskBar()
                    else
                      Align(
                        alignment: Alignment.centerLeft,
                        child: OutlinedButton.icon(
                          onPressed: () => showAddTaskSheet(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Add task'),
                        ),
                      ),
                    banner,
                    if (wide)
                      const SizedBox(height: 12)
                    else
                      const SizedBox(height: 4),
                    if (c.loading) const LinearProgressIndicator(),
                    if (c.error != null)
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(c.error!, style: TextStyle(color: s.error)),
                      ),
                    Expanded(
                      child: wide
                          ? Column(
                              children: [
                                _Header(week: week),
                                Expanded(child: WeekGridView(week: week)),
                              ],
                            )
                          : PhoneWeek(week: week),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

/// The week on a narrow screen: an agenda of upcoming days, or all seven days
/// at once, with a calendar button to jump to a date.
class PhoneWeek extends StatelessWidget {
  const PhoneWeek({super.key, required this.week});

  final WeekData week;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final agenda = c.phoneView == PhoneView.agenda;
    final focus = agenda ? (c.agendaFocus ?? c.today) : week.grid.start;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                monthLabel(DateTime(focus.year, focus.month, focus.day)),
                style: Theme.of(context).textTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () => agenda ? c.focusAgenda() : c.goToToday(),
              child: const Text('Today'),
            ),
            if (!agenda) ...[
              IconButton(
                tooltip: 'Previous week',
                onPressed: () => c.shiftWeek(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              IconButton(
                tooltip: 'Next week',
                onPressed: () => c.shiftWeek(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
            IconButton.filledTonal(
              tooltip: 'Jump to date',
              onPressed: () => showJumpToDate(context),
              icon: const Icon(Icons.calendar_month),
            ),
          ],
        ),
        const SizedBox(height: 4),
        SegmentedButton<PhoneView>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: PhoneView.agenda, label: Text('Agenda')),
            ButtonSegment(value: PhoneView.week, label: Text('Week')),
          ],
          selected: {c.phoneView},
          onSelectionChanged: (v) => c.setPhoneView(v.first),
        ),
        const SizedBox(height: 8),
        Expanded(child: agenda ? const AgendaPane() : CompactWeek(week: week)),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.week});

  final WeekData week;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final a = week.grid.start;
    final b = a.addDays(6);
    final first = DateTime(a.year, a.month, a.day);
    final last = DateTime(b.year, b.month, b.day);
    return Row(
      children: [
        Expanded(
          child: Text(
            '${first.day} – ${dayLabel(last).substring(4)} ${last.year}',
            style: Theme.of(context).textTheme.titleMedium,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: 'Previous week',
          onPressed: () => c.shiftWeek(-1),
          icon: const Icon(Icons.chevron_left),
        ),
        FilledButton.tonal(onPressed: c.goToToday, child: const Text('Today')),
        IconButton(
          tooltip: 'Next week',
          onPressed: () => c.shiftWeek(1),
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// Seven columns of hours, for wide screens.
class WeekGridView extends StatelessWidget {
  const WeekGridView({super.key, required this.week});

  final WeekData week;
  static const double hourHeight = 52;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final scheme = Theme.of(context).colorScheme;
    var from = 7;
    var to = 22;
    for (final b in week.blocks) {
      from = from < b.startMin ~/ 60 ? from : b.startMin ~/ 60;
      to = to > (b.endMin + 59) ~/ 60 ? to : (b.endMin + 59) ~/ 60;
    }
    final hours = to - from;
    final today = c.wall(c.env.now());
    final days = [for (var d = 0; d < nDays; d++) week.grid.start.addDays(d)];
    bool isToday(LocalDate d) =>
        today.year == d.year && today.month == d.month && today.day == d.day;
    final nowMin = today.hour * 60 + today.minute;
    return Column(
      children: [
        Row(
          children: [
            const SizedBox(width: 48),
            for (final d in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isToday(d) ? scheme.primary : null,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        dayLabel(DateTime(d.year, d.month, d.day)),
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: isToday(d) ? FontWeight.bold : null,
                          color: isToday(d) ? scheme.onPrimary : null,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        Expanded(
          child: SingleChildScrollView(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 48,
                  child: Column(
                    children: [
                      for (var h = from; h < to; h++)
                        SizedBox(
                          height: hourHeight,
                          child: Align(
                            alignment: Alignment.topRight,
                            child: Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: Text(
                                minutesLabel(h * 60),
                                style: mono(context, size: 10).copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                for (var d = 0; d < nDays; d++)
                  Expanded(
                    child: Container(
                      height: hours * hourHeight,
                      decoration: BoxDecoration(
                        color: isToday(days[d])
                            ? scheme.primaryContainer.withValues(alpha: 0.2)
                            : null,
                        border: Border(
                          left: BorderSide(
                            color: scheme.outlineVariant.withValues(alpha: 0.65),
                          ),
                        ),
                      ),
                      child: Stack(
                        children: [
                          for (var h = 0; h < hours; h++)
                            Positioned(
                              top: h * hourHeight,
                              left: 0,
                              right: 0,
                              child: Divider(
                                height: 1,
                                color: scheme.outlineVariant
                                    .withValues(alpha: 0.55),
                              ),
                            ),
                          if (isToday(days[d]) &&
                              nowMin >= from * 60 &&
                              nowMin < to * 60)
                            Positioned(
                              top: (nowMin - from * 60) / 60 * hourHeight,
                              left: 0,
                              right: 0,
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: scheme.primary,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1.5,
                                      color: scheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          for (final b in week.blocks.where((b) => b.day == d))
                            Builder(
                              builder: (_) {
                                final h =
                                    ((b.endMin - b.startMin) / 60 * hourHeight -
                                            2)
                                        .clamp(18.0, 24 * hourHeight);
                                return Positioned(
                                  top:
                                      (b.startMin - from * 60) / 60 * hourHeight,
                                  left: 2,
                                  right: 2,
                                  height: h,
                                  child: _BlockTile(
                                    block: b,
                                    wall: c.wall(week.grid.slotStart(0)),
                                    compact: h < 38,
                                  ),
                                );
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BlockTile extends StatelessWidget {
  const _BlockTile({
    required this.block,
    required this.wall,
    this.compact = false,
  });

  final WeekBlock block;
  final DateTime wall;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final fg = blockText(s, block.kind);
    final time =
        '${minutesLabel(block.startMin)}–${minutesLabel(block.endMin)}';
    return Semantics(
      label: '${kindLabel(block.kind)}: ${block.title}, $time',
      child: Tooltip(
        message:
            '${block.title}\n$time${block.pinned ? '\nPinned by you' : ''}',
        child: BlockSurface(
          kind: block.kind,
          radius: 6,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2, right: 4),
                    child: Icon(blockIcon(block.kind), size: 11, color: fg),
                  ),
                  Expanded(
                    child: Text(
                      block.title,
                      maxLines: compact ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: fg,
                        height: 1.2,
                        decoration: block.kind == BlockKind.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              if (!compact)
                Padding(
                  padding: const EdgeInsets.only(top: 2, left: 15),
                  child: Text(
                    time,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mono(context, size: 9.5).copyWith(
                      color: fg.withValues(alpha: 0.78),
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
