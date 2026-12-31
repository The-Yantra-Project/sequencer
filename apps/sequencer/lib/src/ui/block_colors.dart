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

Color _borderColor(ColorScheme s, BlockKind k) {
  final d = _dark(s);
  return switch (k) {
    BlockKind.task => d ? const Color(0x9909443A) : const Color(0xB3A9DFCF),
    BlockKind.event => d ? const Color(0xFF2A3734) : const Color(0x99D6D2C6),
    BlockKind.travel => d ? const Color(0x99B45309) : const Color(0xCCFCD34D),
    BlockKind.missed => d ? const Color(0x997F1D1D) : const Color(0xCCFECACA),
    BlockKind.done => d ? const Color(0xFF1E2926) : const Color(0xFFE8E5DC),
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
    final r = BorderRadius.circular(radius);
    return Opacity(
      opacity: kind == BlockKind.done ? 0.75 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(color: blockFill(s, kind), borderRadius: r),
        child: ClipRRect(
          borderRadius: r,
          child: CustomPaint(
            painter: _BlockPainter(
              kind: kind,
              edge: blockEdge(s, kind),
              border: _borderColor(s, kind),
              radius: radius,
            ),
            child: Padding(
              padding: padding.copyWith(left: padding.left + 4),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _BlockPainter extends CustomPainter {
  _BlockPainter({
    required this.kind,
    required this.edge,
    required this.border,
    required this.radius,
  });

  final BlockKind kind;
  final Color edge;
  final Color border;
  final double radius;
  static const double w = 4;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = edge
      ..style = PaintingStyle.fill;
    switch (kind) {
      case BlockKind.travel:
        canvas.drawRect(Rect.fromLTWH(0, 0, w, size.height), p);
        final alt = Paint()
          ..color = const Color(0xFFFDE68A)
          ..strokeWidth = 3;
        for (var y = -4.0; y < size.height + 8; y += 8.5) {
          canvas.drawLine(
            const Offset(0, 0) + Offset(0, y),
            Offset(w, y - 4),
            alt,
          );
        }
      case BlockKind.missed:
        for (var y = 0.0; y < size.height; y += 8) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 5), p);
        }
      default:
        canvas.drawRect(Rect.fromLTWH(0, 0, w, size.height), p);
    }

    final rr = RRect.fromRectAndRadius(
      Rect.fromLTWH(0.5, 0.5, size.width - 1, size.height - 1),
      Radius.circular(radius <= 0.5 ? 0 : radius - 0.5),
    );
    final bp = Paint()
      ..color = border
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    if (kind == BlockKind.travel) {
      _dash(canvas, Path()..addRRect(rr), bp, 4, 3);
    } else {
      canvas.drawRRect(rr, bp);
    }
  }

  void _dash(Canvas canvas, Path path, Paint paint, double on, double off) {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(
          metric.extractPath(d, (d + on).clamp(0, metric.length)),
          paint,
        );
        d += on + off;
      }
    }
  }

  @override
  bool shouldRepaint(_BlockPainter old) =>
      old.kind != kind ||
      old.edge != edge ||
      old.border != border ||
      old.radius != radius;
}
