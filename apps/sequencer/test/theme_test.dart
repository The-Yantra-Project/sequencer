import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sequencer/src/controller.dart';
import 'package:sequencer/src/ui/block_colors.dart';
import 'package:sequencer/src/ui/theme.dart';

double _lum(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
}

void main() {
  for (final b in Brightness.values) {
    final s = sequencerTheme(b).colorScheme;
    group('contrast in ${b.name} mode', () {
      for (final k in BlockKind.values) {
        test('${k.name} text is readable on its fill (4.5:1)', () {
          expect(
            contrast(blockText(s, k), blockFill(s, k)),
            greaterThanOrEqualTo(4.5),
          );
        });
        test('${k.name} edge stands out from the page (3:1)', () {
          expect(
            contrast(blockEdge(s, k), s.surface),
            greaterThanOrEqualTo(3.0),
          );
        });
        test('${k.name} fill is distinct from the page (1.15:1)', () {
          expect(
            contrast(blockFill(s, k), s.surface),
            greaterThanOrEqualTo(1.15),
          );
        });
      }
      test('secondary text on the page is readable', () {
        expect(
          contrast(s.onSurfaceVariant, s.surface),
          greaterThanOrEqualTo(4.5),
        );
      });
      test('today circle text is readable', () {
        expect(contrast(s.onPrimary, s.primary), greaterThanOrEqualTo(4.5));
      });
    });
  }
}
