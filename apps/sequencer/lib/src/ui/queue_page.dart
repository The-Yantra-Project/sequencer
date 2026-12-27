import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'add_task_bar.dart';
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
    Widget buildCard(int i) {
      final t = c.queue[i];
      final m = toTask(t.todo, config);
      final issues = [
        ...m.problems,
        ...t.todo.warnings.map((w) => w.toString()),
      ];
      return Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 6, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(
                        t.todo.text.isEmpty ? t.id : t.todo.text,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Mark done',
                    visualDensity: VisualDensity.compact,
                    color: const Color(0xFF059669),
                    onPressed: () => c.completeTask(t.id),
                    icon: const Icon(Icons.check),
                  ),
                  IconButton(
                    tooltip: 'Delete',
                    visualDensity: VisualDensity.compact,
                    onPressed: () => c.deleteTask(t.id),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              TodoChips(t.todo),
              for (final p in issues)
                Padding(
                  padding: const EdgeInsets.only(top: 8, right: 8),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: s.tertiaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1, right: 6),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 14,
                            color: s.onTertiaryContainer,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            p,
                            style: TextStyle(
                              color: s.onTertiaryContainer,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1000),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AddTaskBar(),
              const SizedBox(height: 12),
              Text(
                'Waiting to be scheduled · ${c.queue.length}',
                style: mono(
                  context,
                  size: 11.5,
                  weight: FontWeight.w700,
                ).copyWith(letterSpacing: 0.6, color: s.onSurfaceVariant),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: c.queue.isEmpty
                    ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(28),
                          decoration: BoxDecoration(
                            color: s.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: s.outlineVariant),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome, color: s.primary),
                              const SizedBox(height: 8),
                              Text(
                                'Queue is clear',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Nothing is waiting. New tasks appear here until you schedule them.',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: s.onSurfaceVariant),
                              ),
                            ],
                          ),
                        ),
                      )
                    : LayoutBuilder(
                        builder: (context, box) {
                          if (box.maxWidth >= 720) {
                            final rows = (c.queue.length + 1) ~/ 2;
                            return ListView.separated(
                              padding: const EdgeInsets.only(bottom: 88),
                              itemCount: rows,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, r) {
                                final left = r * 2;
                                final right = left + 1;
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: buildCard(left)),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: right < c.queue.length
                                          ? buildCard(right)
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                          return ListView.separated(
                            padding: const EdgeInsets.only(bottom: 88),
                            itemCount: c.queue.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (_, i) => buildCard(i),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
