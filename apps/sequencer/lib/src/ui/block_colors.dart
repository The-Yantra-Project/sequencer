import 'package:material_ui/material_ui.dart';

import '../controller.dart';

bool _dark(ColorScheme s) => s.brightness == Brightness.dark;

Color blockFill(ColorScheme s, BlockKind k) {
  final d = _dark(s);
  return switch (k) {
    BlockKind.task => d ? const Color(0xFF123B33) : const Color(0xFFD4EFE7),
    BlockKind.event => d ? const Color(0xFF1E2926) : const Color(0xFFE8E5DC),
    BlockKind.travel => d ? const Color(0xFF3A2610) : const Color(0xFFF5DEBF),
    BlockKind.missed => d ? const Color(0xFF3A1717) : const Color(0xFFFADCDC),
    BlockKind.done => d ? const Color(0xFF1B2523) : const Color(0xFFE2E8E2),
  };
}

Color blockEdge(ColorScheme s, BlockKind k) {
  final d = _dark(s);
  return switch (k) {
    BlockKind.task => d ? const Color(0xFF4CC3A5) : const Color(0xFF0B6B5A),
    BlockKind.event => d ? const Color(0xFF94A3B8) : const Color(0xFF64748B),
    BlockKind.travel => d ? const Color(0xFFE08A3F) : const Color(0xFFC26D27),
    BlockKind.missed => d ? const Color(0xFFF87171) : const Color(0xFFC83737),
    BlockKind.done => d ? const Color(0xFF6B7A8F) : const Color(0xFF6B7A8F),
  };
}

Color blockText(ColorScheme s, BlockKind k) {
  final d = _dark(s);
  return switch (k) {
    BlockKind.task => d ? const Color(0xFFD4EFE7) : const Color(0xFF073830),
    BlockKind.event => d ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
    BlockKind.travel => d ? const Color(0xFFFDE6BE) : const Color(0xFF4A2A06),
    BlockKind.missed => d ? const Color(0xFFFECACA) : const Color(0xFF7F1D1D),
    BlockKind.done => d ? const Color(0xFF9AA8BA) : const Color(0xFF475569),
  };
}

/// Shape-coded as well as colour-coded, so the five kinds stay apart in grayscale.
IconData blockIcon(BlockKind k) => switch (k) {
  BlockKind.task => Icons.auto_awesome,
  BlockKind.event => Icons.lock_outline,
  BlockKind.travel => Icons.directions_bike,
  BlockKind.missed => Icons.warning_amber_rounded,
  BlockKind.done => Icons.check,
};

/// A calendar block: tonal fill, hairline border, and a 4px left edge that is
/// solid (task, event, done), hatched (travel) or dashed (missed).
class BlockSurface extends StatelessWidget {
  const BlockSurface({
    super.key,
    required this.kind,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(10, 8, 10, 8),
    this.radius = 10,
  });

  final BlockKind kind;
  final Widget child;
  final EdgeInsets padding;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final edge = blockEdge(s, kind);
    final r = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: blockFill(s, kind),
        borderRadius: r,
        border: Border.all(
          color: edge.withValues(alpha: 0.28),
          style: BorderStyle.solid,
        ),
      ),
      child: ClipRRect(
        borderRadius: r,
        child: CustomPaint(
          painter: _EdgePainter(kind, edge, _dark(s)),
          child: Padding(
            padding: padding.copyWith(left: padding.left + 4),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _EdgePainter extends CustomPainter {
  _EdgePainter(this.kind, this.color, this.dark);

  final BlockKind kind;
  final Color color;
  final bool dark;
  static const double w = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    switch (kind) {
      case BlockKind.travel:
        final alt = Paint()
          ..color = dark ? const Color(0xFF5C3A12) : const Color(0xFFFDE68A);
        for (var y = -w; y < size.height; y += 6) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 3), p);
          canvas.drawRect(Rect.fromLTWH(0, y + 3, w, 3), alt);
        }
      case BlockKind.missed:
        for (var y = 0.0; y < size.height; y += 8) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 5), p);
        }
      default:
        canvas.drawRect(Rect.fromLTWH(0, 0, w, size.height), p);
    }
  }

  @override
  bool shouldRepaint(_EdgePainter old) =>
      old.kind != kind || old.color != color || old.dark != dark;
}
