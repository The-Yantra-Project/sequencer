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
    final dark = Theme.of(context).brightness == Brightness.dark;
    final b = block;
    final base = [
      kindLabel(b.kind),
      if (b.subtitle != null) b.subtitle!,
    ].join(' · ');
    final details = b.pinned ? '$base · pinned' : base;
    final title = dark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
    final titleColor = switch (b.kind) {
      BlockKind.done => dark ? const Color(0xFF94A3B8) : const Color(0xFF475569),
      BlockKind.missed =>
        dark ? const Color(0xFFFECACA) : const Color(0xFF7F1D1D),
      _ => title,
    };
    final muted = dark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final timeStart = dark ? const Color(0xFFE2E8F0) : const Color(0xFF334155);
    final start = minutesLabel(b.startMin);
    final end = minutesLabel(b.endMin);
    return Semantics(
      container: true,
      label: '$start to $end, ${b.title}, $details',
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: BlockSurface(
          kind: b.kind,
          radius: 12,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 68,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: Text.rich(
                      TextSpan(
                        style: mono(
                          context,
                          size: 10.5,
                          weight: FontWeight.w600,
                        ).copyWith(color: timeStart, height: 1.15),
                        children: [
                          TextSpan(text: start),
                          TextSpan(
                            text: '–',
                            style: TextStyle(color: muted),
                          ),
                          TextSpan(
                            text: end,
                            style: TextStyle(color: muted),
                          ),
                        ],
                      ),
                      maxLines: 1,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          blockIcon(b.kind),
                          size: 11,
                          color: titleColor,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            b.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              height: 1.2,
                              fontWeight: FontWeight.w600,
                              color: titleColor,
                              decoration: b.kind == BlockKind.done
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        style: TextStyle(
                          fontSize: 10.5,
                          height: 1.25,
                          color: muted,
                        ),
                        children: [
                          TextSpan(text: base),
                          if (b.pinned) ...[
                            const TextSpan(text: ' · '),
                            TextSpan(
                              text: 'pinned',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: dark
                                    ? const Color(0xFF72C7B0)
                                    : const Color(0xFF095548),
                              ),
                            ),
                          ],
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
