import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import '../controller.dart';
import 'add_task_bar.dart';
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AddTaskBar(),
          const SizedBox(height: 12),
          Text(
            'Waiting to be scheduled · ${c.queue.length}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Expanded(
            child: c.queue.isEmpty
                ? Center(
                    child: Text(
                      'Nothing is waiting. New tasks appear here until you schedule them.',
                      style: TextStyle(color: s.onSurfaceVariant),
                    ),
                  )
                : ListView.separated(
                    itemCount: c.queue.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final t = c.queue[i];
                      final m = toTask(t.todo, config);
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(t.todo.text.isEmpty ? t.id : t.todo.text),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            TodoChips(t.todo),
                            for (final p in m.problems)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  p,
                                  style: TextStyle(color: s.error),
                                ),
                              ),
                            for (final w in t.todo.warnings)
                              Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Text(
                                  w.toString(),
                                  style: TextStyle(color: s.error),
                                ),
                              ),
                          ],
                        ),
                        isThreeLine: true,
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Mark done',
                              onPressed: () => c.completeTask(t.id),
                              icon: const Icon(Icons.check),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () => c.deleteTask(t.id),
                              icon: const Icon(Icons.delete_outline),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
