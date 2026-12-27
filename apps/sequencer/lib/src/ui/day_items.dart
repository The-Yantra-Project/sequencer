import 'package:material_ui/material_ui.dart';

import '../controller.dart';
import 'block_colors.dart';
import 'format.dart';
import 'theme.dart';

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
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: BlockSurface(
          kind: b.kind,
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 82,
                child: Padding(
                  padding: const EdgeInsets.only(top: 1, right: 8),
                  child: Text(
                    '${minutesLabel(b.startMin)}–${minutesLabel(b.endMin)}',
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: mono(
                      context,
                      size: 11,
                      weight: FontWeight.w700,
                    ).copyWith(color: blockText(s, b.kind)),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          blockIcon(b.kind),
                          size: 14,
                          color: blockText(s, b.kind),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            b.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: blockText(s, b.kind),
                              decoration: b.kind == BlockKind.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      details,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: blockText(s, b.kind).withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
