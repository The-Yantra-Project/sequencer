import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'add_task_bar.dart';
import 'preview_page.dart';
import 'theme.dart';
import 'todo_chips.dart';

class QueuePage extends StatelessWidget {
  const QueuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = Theme.of(context).colorScheme;
    final config = c.settings.mappingConfig(
      c.weekStart ?? const LocalDate(2026, 1, 5),
    );
    Widget card(int i, {required bool desktop}) {
      final t = c.queue[i];
      final m = toTask(t.todo, config);
      final issues = [
        ...m.problems,
        ...t.todo.warnings.map((w) => w.toString()),
      ];
      return _QueueCard(
        title: t.todo.text.isEmpty ? t.id : t.todo.text,
        todo: t.todo,
        issues: issues,
        desktop: desktop,
        onDone: () => c.completeTask(t.id),
        onDelete: () => c.deleteTask(t.id),
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        final desktop = box.maxWidth >= 840;
        final schedulable = c.queue
            .where((t) => t.todo.durationMinutes != null)
            .length;
        final empty = _QueueEmpty(desktop: desktop);
        if (desktop) {
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 896),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Queue · Waiting to be scheduled',
                                  style: displayFont(
                                    size: 20,
                                    weight: FontWeight.w800,
                                  ).copyWith(
                                    letterSpacing: -0.4,
                                    color: s.onSurface,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${c.queue.length} ${c.queue.length == 1 ? 'task' : 'tasks'} in local SQLite · Write plain todo.txt lines below.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: s.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (schedulable > 0) ...[
                            const SizedBox(width: 16),
                            FilledButton(
                              onPressed: () => openPreview(context),
                              style: FilledButton.styleFrom(
                                backgroundColor: spruce600,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                textStyle: displayFont(
                                  size: 12,
                                  weight: FontWeight.w700,
                                ),
                              ),
                              child: Text(
                                '✦ Schedule $schedulable ${schedulable == 1 ? 'task' : 'tasks'}',
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 20),
                      const TaskInputForm(variant: TaskInputVariant.queueDesktop),
                      const SizedBox(height: 20),
                      if (c.queue.isEmpty)
                        empty
                      else
                        LayoutBuilder(
                          builder: (context, inner) {
                            final columns = inner.maxWidth >= 720 ? 2 : 1;
                            if (columns == 1) {
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var i = 0; i < c.queue.length; i++) ...[
                                    if (i > 0) const SizedBox(height: 14),
                                    card(i, desktop: true),
                                  ],
                                ],
                              );
                            }
                            final rows = (c.queue.length + 1) ~/ 2;
                            return Column(
                              children: [
                                for (var r = 0; r < rows; r++) ...[
                                  if (r > 0) const SizedBox(height: 14),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: card(r * 2, desktop: true),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: r * 2 + 1 < c.queue.length
                                            ? card(r * 2 + 1, desktop: true)
                                            : const SizedBox.shrink(),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
              children: [
                const TaskInputForm(variant: TaskInputVariant.queuePhone),
                const SizedBox(height: 12),
                Text(
                  'Waiting to be scheduled · ${c.queue.length}',
                  style: displayFont(
                    size: 12,
                    weight: FontWeight.w700,
                  ).copyWith(
                    color: s.onSurfaceVariant,
                    letterSpacing: 0.6,
                  ),
                ),
                const SizedBox(height: 12),
                if (c.queue.isEmpty)
                  empty
                else
                  for (var i = 0; i < c.queue.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    card(i, desktop: false),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QueueCard extends StatelessWidget {
  const _QueueCard({
    required this.title,
    required this.todo,
    required this.issues,
    required this.desktop,
    required this.onDone,
    required this.onDelete,
  });

  final String title;
  final TodoTask todo;
  final List<String> issues;
  final bool desktop;
  final VoidCallback onDone;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = Theme.of(context).colorScheme;
    return Container(
      padding: EdgeInsets.all(desktop ? 16 : 14),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: desktop ? 14 : 12,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                    color: s.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ActionIcon(
                    tooltip: 'Mark done',
                    icon: Icons.check,
                    color: emerald600,
                    hoverColor: dark
                        ? const Color(0xFF052E22)
                        : const Color(0xFFECFDF5),
                    size: desktop ? 20 : 24,
                    iconSize: desktop ? 16 : 13,
                    onTap: onDone,
                  ),
                  const SizedBox(width: 4),
                  _ActionIcon(
                    tooltip: 'Delete',
                    icon: Icons.close,
                    color: dark ? slate400 : slate400,
                    hoverColor: dark
                        ? const Color(0xFF3A1414)
                        : const Color(0xFFFEF2F2),
                    size: desktop ? 20 : 24,
                    iconSize: desktop ? 15 : 13,
                    onTap: onDelete,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          TodoChips(todo),
          for (final p in issues)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: dark
                    ? amber950.withValues(alpha: 0.4)
                    : amber50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '⚠ $p',
                style: TextStyle(
                  fontSize: desktop ? 11 : 10.5,
                  color: dark ? amber300 : amber800,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  const _ActionIcon({
    required this.tooltip,
    required this.icon,
    required this.color,
    required this.hoverColor,
    required this.size,
    required this.iconSize,
    required this.onTap,
  });

  final String tooltip;
  final IconData icon;
  final Color color;
  final Color hoverColor;
  final double size;
  final double iconSize;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          hoverColor: hoverColor,
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Icon(
              icon,
              size: iconSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }
}

class _QueueEmpty extends StatelessWidget {
  const _QueueEmpty({required this.desktop});

  final bool desktop;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final s = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(desktop ? 32 : 28),
      decoration: BoxDecoration(
        color: (dark ? obsidian900 : Colors.white).withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: dark ? obsidian700 : paper300,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('✨', style: TextStyle(fontSize: 24)),
          const SizedBox(height: 8),
          Text(
            'Queue is clear',
            style: displayFont(size: 14, weight: FontWeight.w700).copyWith(
              color: s.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Nothing is waiting. New todo.txt tasks appear here until you schedule them.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: s.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
