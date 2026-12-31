import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'add_task_bar.dart';
import 'agenda_pane.dart';
import 'block_colors.dart';
import 'compact_week.dart';
import 'format.dart';
import 'jump_dialog.dart';
import 'preview_page.dart';
import 'theme.dart';

class WeekPage extends StatelessWidget {
  const WeekPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final week = c.week;
    if (week == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return LayoutBuilder(
      builder: (context, box) => box.maxWidth >= 840
          ? _DesktopWeek(week: week)
          : PhoneWeek(week: week),
    );
  }
}

class _CalendarBanner extends StatelessWidget {
  const _CalendarBanner({
    required this.count,
    required this.onReview,
    this.compact = true,
  });

  final int count;
  final VoidCallback onReview;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final message = count == 1
        ? 'Your calendar changed. 1 planned task would have to move.'
        : 'Your calendar changed. $count planned tasks would have to move.';
    if (!compact) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: dark ? amber950.withValues(alpha: 0.6) : amber50,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: dark ? amber800.withValues(alpha: 0.7) : amber200,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                '⚡ Calendar changed · $count '
                '${count == 1 ? 'task' : 'tasks'} affected',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: dark ? amber200 : amber900,
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: onReview,
              child: Text(
                'Review',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  color: dark ? amber200 : amber900,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: BoxDecoration(
        color: dark ? amber950.withValues(alpha: 0.5) : amber50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? amber800.withValues(alpha: 0.7) : amber200,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⚡ Your calendar changed',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: dark ? amber100 : const Color(0xFF451A03),
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.25,
                    color: (dark ? amber200 : const Color(0xFF451A03))
                        .withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onReview,
            style: FilledButton.styleFrom(
              backgroundColor: amber700,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 28),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('Review'),
          ),
        ],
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
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showAddTaskSheet(context),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: dark ? obsidian900 : Colors.white,
                    foregroundColor: dark ? slate400 : slate500,
                    side: BorderSide(color: dark ? obsidian700 : paper300),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    minimumSize: const Size(0, 40),
                    alignment: Alignment.centerLeft,
                  ),
                  child: Row(
                    children: [
                      Text(
                        '+',
                        style: mono(context, size: 13).copyWith(
                          color: dark ? spruce400 : spruce600,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          'Add task',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: dark ? slate400 : slate500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Tooltip(
                message: 'Jump to date',
                child: Material(
                  color: dark
                      ? spruce900.withValues(alpha: 0.5)
                      : spruce100.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => showJumpToDate(context),
                    child: const SizedBox(
                      width: 42,
                      height: 40,
                      child: Center(
                        child: Text('📅', style: TextStyle(fontSize: 14)),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (c.reviewCount > 0) ...[
            const SizedBox(height: 12),
            _CalendarBanner(
              count: c.reviewCount,
              onReview: () => openPreview(context),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  monthLabel(DateTime(focus.year, focus.month, focus.day)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: displayFont(
                    size: 14,
                    weight: FontWeight.w700,
                  ).copyWith(color: dark ? slate100 : slate900),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: dark
                            ? obsidian800
                            : paper200.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: SegmentedButton<PhoneView>(
                        showSelectedIcon: false,
                        style: ButtonStyle(
                          side: const WidgetStatePropertyAll(BorderSide.none),
                          shape: const WidgetStatePropertyAll(StadiumBorder()),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          visualDensity: VisualDensity.compact,
                          minimumSize: const WidgetStatePropertyAll(
                            Size(0, 26),
                          ),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                          ),
                          textStyle: const WidgetStatePropertyAll(
                            TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          backgroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? (dark ? obsidian700 : Colors.white)
                                : Colors.transparent,
                          ),
                          foregroundColor: WidgetStateProperty.resolveWith(
                            (states) => states.contains(WidgetState.selected)
                                ? (dark ? spruce200 : spruce700)
                                : (dark ? slate400 : slate500),
                          ),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: PhoneView.agenda,
                            label: Text('Agenda'),
                          ),
                          ButtonSegment(
                            value: PhoneView.week,
                            label: Text('Week'),
                          ),
                        ],
                        selected: {c.phoneView},
                        onSelectionChanged: (v) => c.setPhoneView(v.first),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: agenda ? const AgendaPane() : CompactWeek(week: week),
          ),
        ],
      ),
    );
  }
}

class _DesktopWeek extends StatelessWidget {
  const _DesktopWeek({required this.week});

  final WeekData week;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? obsidian800 : paper200;
    final a = week.grid.start;
    final b = a.addDays(6);
    final schedulable = c.queue
        .where((t) => t.todo.durationMinutes != null)
        .length;
    final range =
        '${a.day} ${_shortMonths[a.month - 1]} ${a.year}'
        ' – ${b.day} ${_shortMonths[b.month - 1]} ${b.year}';
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          decoration: BoxDecoration(
            color: (dark ? obsidian900 : Colors.white).withValues(alpha: 0.75),
            border: Border(bottom: BorderSide(color: border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Expanded(child: AddTaskBar()),
                  if (schedulable > 0) ...[
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => openPreview(context),
                      style: FilledButton.styleFrom(
                        backgroundColor: spruce600,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        minimumSize: const Size(0, 40),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('✦'),
                          const SizedBox(width: 6),
                          Text(
                            schedulable == 1
                                ? 'Schedule 1 task'
                                : 'Schedule $schedulable tasks',
                            style: displayFont(
                              size: 12,
                              weight: FontWeight.w700,
                            ).copyWith(color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Text(
                          range,
                          style: displayFont(size: 16, weight: FontWeight.w800)
                              .copyWith(
                                letterSpacing: -0.3,
                                color: dark ? slate100 : slate900,
                              ),
                        ),
                        InkWell(
                          onTap: c.goToToday,
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: dark
                                  ? spruce900.withValues(alpha: 0.6)
                                  : spruce100.withValues(alpha: 0.8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Today',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: dark ? spruce200 : spruce800,
                              ),
                            ),
                          ),
                        ),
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
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    child: Text(
                                      '‹',
                                      style: TextStyle(fontSize: 14),
                                    ),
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
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    child: Text(
                                      '›',
                                      style: TextStyle(fontSize: 14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (c.reviewCount > 0) ...[
                    const SizedBox(width: 12),
                    Flexible(
                      child: _CalendarBanner(
                        count: c.reviewCount,
                        onReview: () => openPreview(context),
                        compact: false,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Expanded(child: WeekGridView(week: week)),
      ],
    );
  }
}

const _shortMonths = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Seven columns of hours, for wide screens.
class WeekGridView extends StatelessWidget {
  const WeekGridView({super.key, required this.week});

  final WeekData week;
  static const double hourHeight = 44;
  static const int startHour = 8;
  static const int endHour = 20;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final border = dark ? obsidian800 : paper200;
    var from = startHour;
    var to = endHour;
    for (final b in week.blocks) {
      from = math.min(from, b.startMin ~/ 60);
      to = math.max(to, (b.endMin + 59) ~/ 60);
    }
    from = from.clamp(0, 23);
    to = to.clamp(from + 1, 24);
    final hours = to - from;
    final today = c.wall(c.env.now());
    final days = [for (var d = 0; d < nDays; d++) week.grid.start.addDays(d)];
    bool isToday(LocalDate d) =>
        today.year == d.year && today.month == d.month && today.day == d.day;
    final nowMin = today.hour * 60 + today.minute;
    final totalHeight = hours * hourHeight;
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 48,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8, top: 10, bottom: 10),
                  child: Text(
                    'UTC+5',
                    textAlign: TextAlign.right,
                    style: mono(context, size: 9).copyWith(color: slate400),
                  ),
                ),
              ),
              Expanded(
                child: Row(
                  children: [
                    for (var d = 0; d < nDays; d++)
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          decoration: BoxDecoration(
                            color: isToday(days[d])
                                ? (dark
                                      ? spruce900.withValues(alpha: 0.2)
                                      : spruce50.withValues(alpha: 0.7))
                                : null,
                            border: d == 0
                                ? null
                                : Border(
                                    left: BorderSide(
                                      color: (dark ? obsidian800 : paper200)
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                          ),
                          child: Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: isToday(days[d]) ? spruce600 : null,
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                dayLabel(
                                  DateTime(
                                    days[d].year,
                                    days[d].month,
                                    days[d].day,
                                  ),
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isToday(days[d])
                                      ? Colors.white
                                      : (dark ? slate300 : slate700),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            child: SizedBox(
              height: totalHeight,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 48,
                    child: Stack(
                      children: [
                        for (var i = 0; i < hours; i++)
                          Positioned(
                            top: i == 0 ? 2 : i * hourHeight - 8,
                            right: 8,
                            child: Text(
                              '${(from + i).toString().padLeft(2, '0')}:00',
                              style: mono(
                                context,
                                size: 10,
                              ).copyWith(color: slate400),
                            ),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Stack(
                      children: [
                        for (var i = 0; i < hours; i++)
                          Positioned(
                            top: i * hourHeight,
                            left: 0,
                            right: 0,
                            child: Container(
                              height: 1,
                              color: (dark ? obsidian800 : paper200).withValues(
                                alpha: 0.55,
                              ),
                            ),
                          ),
                        Row(
                          children: [
                            for (var d = 0; d < nDays; d++)
                              Expanded(
                                child: Container(
                                  height: totalHeight,
                                  decoration: BoxDecoration(
                                    color: isToday(days[d])
                                        ? (dark
                                              ? spruce900.withValues(alpha: 0.1)
                                              : spruce50.withValues(
                                                  alpha: 0.25,
                                                ))
                                        : null,
                                    border: d == 0
                                        ? null
                                        : Border(
                                            left: BorderSide(
                                              color:
                                                  (dark
                                                          ? obsidian800
                                                          : paper200)
                                                      .withValues(alpha: 0.7),
                                            ),
                                          ),
                                  ),
                                  child: Stack(
                                    clipBehavior: Clip.hardEdge,
                                    children: [
                                      for (final b in week.blocks.where(
                                        (b) => b.day == d,
                                      ))
                                        Builder(
                                          builder: (_) {
                                            final h = math
                                                .max(
                                                  20.0,
                                                  (b.endMin - b.startMin) /
                                                          60 *
                                                          hourHeight -
                                                      2,
                                                )
                                                .toDouble();
                                            return Positioned(
                                              top:
                                                  (b.startMin - from * 60) /
                                                  60 *
                                                  hourHeight,
                                              left: 2,
                                              right: 2,
                                              height: h,
                                              child: _BlockTile(
                                                block: b,
                                                wall: c.wall(
                                                  week.grid.slotStart(0),
                                                ),
                                                compact: h < 34,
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
                        if (nowMin >= from * 60 && nowMin < to * 60)
                          Positioned(
                            top: (nowMin - from * 60) / 60 * hourHeight,
                            left: 0,
                            right: 0,
                            child: IgnorePointer(
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: dark ? spruce400 : spruce600,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  Expanded(
                                    child: Container(
                                      height: 1.5,
                                      color: (dark ? spruce400 : spruce600)
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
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
    final sub = block.subtitle ?? time;
    return Semantics(
      label: '${kindLabel(block.kind)}: ${block.title}, $time',
      child: Tooltip(
        message:
            '${block.title}\n$time${block.pinned ? '\nPinned by you' : ''}',
        child: BlockSurface(
          kind: block.kind,
          radius: 6,
          padding: const EdgeInsets.fromLTRB(6, 4, 4, 3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 1, right: 4),
                    child: Icon(blockIcon(block.kind), size: 9, color: fg),
                  ),
                  Expanded(
                    child: Text(
                      block.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.15,
                        fontWeight: FontWeight.w600,
                        color: fg,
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
                  padding: const EdgeInsets.only(top: 2, left: 13),
                  child: Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: mono(
                      context,
                      size: 9,
                    ).copyWith(color: fg.withValues(alpha: 0.75)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
