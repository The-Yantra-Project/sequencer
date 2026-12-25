import 'package:material_ui/material_ui.dart';

import '../controller.dart';

Color blockFill(ColorScheme s, BlockKind k) => switch (k) {
  BlockKind.task => s.primaryContainer,
  BlockKind.event => s.surfaceContainerHighest,
  BlockKind.travel => s.tertiaryContainer,
  BlockKind.missed => s.errorContainer,
  BlockKind.done => s.secondaryContainer,
};

Color blockEdge(ColorScheme s, BlockKind k) => switch (k) {
  BlockKind.task => s.primary,
  BlockKind.event => s.outline,
  BlockKind.travel => s.tertiary,
  BlockKind.missed => s.error,
  BlockKind.done => s.secondary,
};

Color blockText(ColorScheme s, BlockKind k) => switch (k) {
  BlockKind.task => s.onPrimaryContainer,
  BlockKind.event => s.onSurface,
  BlockKind.travel => s.onTertiaryContainer,
  BlockKind.missed => s.onErrorContainer,
  BlockKind.done => s.onSecondaryContainer,
};
