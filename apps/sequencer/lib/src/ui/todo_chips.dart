import 'package:material_ui/material_ui.dart';
import 'package:sequencer_core/sequencer_core.dart';

import 'format.dart';
import 'theme.dart';

/// The parts of a todo.txt line, shown as color-coded monospaced chips.
class TodoChips extends StatelessWidget {
  const TodoChips(this.todo, {super.key});

  final TodoTask todo;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final items = <_ChipSpec>[
      if (todo.priority != null)
        _ChipSpec(
          '(${todo.priority})',
          bg: dark ? const Color(0xFF452D0B) : const Color(0xFFFEF3C7),
          fg: dark ? const Color(0xFFFDE68A) : const Color(0xFF78350F),
          border: dark ? const Color(0xFF92400E) : const Color(0xFFFCD34D),
          bold: true,
        ),
      if (todo.durationMinutes != null)
        _ChipSpec(
          durationLabel(todo.durationMinutes!),
          bg: dark ? const Color(0xFF24302D) : const Color(0xFFE8E5DC),
          fg: dark ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
          bold: true,
        ),
      for (final p in todo.projects)
        _ChipSpec(
          '+$p',
          bg: dark ? const Color(0xFF0F3D34) : const Color(0xFFD4EFE7),
          fg: dark ? const Color(0xFFA9DFCF) : const Color(0xFF09443A),
        ),
      for (final c in todo.contexts)
        _ChipSpec(
          '@$c',
          bg: dark ? const Color(0xFF23254A) : const Color(0xFFE0E7FF),
          fg: dark ? const Color(0xFFC7D2FE) : const Color(0xFF312E81),
        ),
      if (todo.due != null)
        _ChipSpec(
          'due ${todo.due}',
          bg: dark ? const Color(0xFF431823) : const Color(0xFFFFE4E6),
          fg: dark ? const Color(0xFFFECDD3) : const Color(0xFF9F1239),
        ),
      if (todo.window != null)
        _ChipSpec(
          '${minutesLabel(todo.window!.$1)}–${minutesLabel(todo.window!.$2)}',
          bg: dark ? const Color(0xFF103247) : const Color(0xFFE0F2FE),
          fg: dark ? const Color(0xFFBAE6FD) : const Color(0xFF075985),
        ),
      if (todo.place != null)
        _ChipSpec(
          'at ${todo.place}',
          bg: dark ? const Color(0xFF0F3937) : const Color(0xFFCCFBF1),
          fg: dark ? const Color(0xFF99F6E4) : const Color(0xFF115E59),
        ),
      if (todo.mode != null)
        _ChipSpec(
          'by ${travelModes[todo.mode!]}',
          bg: dark ? const Color(0xFF43210D) : const Color(0xFFFFEDD5),
          fg: dark ? const Color(0xFFFED7AA) : const Color(0xFF9A3412),
        ),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 5,
      children: [
        for (final item in items)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: item.bg,
              borderRadius: BorderRadius.circular(6),
              border: item.border == null
                  ? null
                  : Border.all(color: item.border!),
            ),
            child: Text(
              item.label,
              style: mono(
                context,
                size: 11,
                weight: item.bold ? FontWeight.w700 : FontWeight.w500,
              ).copyWith(color: item.fg),
            ),
          ),
      ],
    );
  }
}

class _ChipSpec {
  const _ChipSpec(
    this.label, {
    required this.bg,
    required this.fg,
    this.border,
    this.bold = false,
  });

  final String label;
  final Color bg;
  final Color fg;
  final Color? border;
  final bool bold;
}
