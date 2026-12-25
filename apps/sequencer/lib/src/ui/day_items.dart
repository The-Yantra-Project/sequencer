import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import 'block_colors.dart';
import 'format.dart';

/// One calendar item as a row: its times, its title and what kind it is.
class DayItemTile extends StatelessWidget {
  const DayItemTile(this.block, {super.key});

  final WeekBlock block;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final b = block;
    final details = [
      kindLabel(b.kind),
      if (b.subtitle != null) b.subtitle!,
      if (b.pinned) 'pinned by you',
    ].join(' · ');
    return Semantics(
      container: true,
      label:
          '${minutesLabel(b.startMin)} to ${minutesLabel(b.endMin)}, ${b.title}, $details',
      child: Container(
        margin: const EdgeInsets.only(bottom: 6),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: blockFill(s, b.kind),
          borderRadius: BorderRadius.circular(6),
          border: Border(
            left: BorderSide(color: blockEdge(s, b.kind), width: 4),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 88,
              child: Text(
                '${minutesLabel(b.startMin)}–${minutesLabel(b.endMin)}',
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: blockText(s, b.kind)),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    b.title,
                    style: TextStyle(
                      color: blockText(s, b.kind),
                      decoration: b.kind == BlockKind.done
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                  Text(
                    details,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(
                          color: blockText(s, b.kind).withValues(alpha: 0.8),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
