import 'package:material_ui/material_ui.dart';

const spruce = Color(0xFF0B6B5A);
const _paper50 = Color(0xFFFAF9F6);
const _paper100 = Color(0xFFF4F2EC);
const _paper200 = Color(0xFFE8E5DC);
const _paper300 = Color(0xFFD6D2C6);
const _obsidian950 = Color(0xFF0C1110);
const _obsidian900 = Color(0xFF121917);
const _obsidian800 = Color(0xFF1E2926);
const _obsidian700 = Color(0xFF2A3734);

/// Spruce on warm paper (light) or obsidian pine (dark).
ThemeData sequencerTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: spruce, brightness: b);
  final s = base.copyWith(
    primary: dark ? const Color(0xFF4CC3A5) : spruce,
    onPrimary: dark ? const Color(0xFF062B24) : Colors.white,
    primaryContainer: dark ? const Color(0xFF0F3D34) : const Color(0xFFD4EFE7),
    onPrimaryContainer: dark
        ? const Color(0xFFD4EFE7)
        : const Color(0xFF073830),
    tertiary: dark ? const Color(0xFFE08A3F) : const Color(0xFFC26D27),
    tertiaryContainer: dark ? const Color(0xFF3A2610) : const Color(0xFFFFF1CC),
    onTertiaryContainer: dark
        ? const Color(0xFFFDE6BE)
        : const Color(0xFF4A2A06),
    error: dark ? const Color(0xFFF87171) : const Color(0xFFC83737),
    surface: dark ? _obsidian950 : _paper50,
    onSurface: dark ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A),
    onSurfaceVariant: dark ? const Color(0xFFA7B4C4) : const Color(0xFF55606F),
    surfaceContainerLowest: dark ? _obsidian900 : Colors.white,
    surfaceContainerLow: dark ? _obsidian900 : Colors.white,
    surfaceContainer: dark ? _obsidian900 : _paper100,
    surfaceContainerHigh: dark ? _obsidian800 : _paper200,
    surfaceContainerHighest: dark ? _obsidian800 : _paper200,
    outline: dark ? const Color(0xFF64748B) : const Color(0xFF6B7280),
    outlineVariant: dark ? _obsidian700 : _paper300,
  );
  final radius = BorderRadius.circular(16);
  return ThemeData(
    colorScheme: s,
    useMaterial3: true,
    scaffoldBackgroundColor: s.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: s.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: s.onSurface,
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
      ),
    ),
    cardTheme: CardThemeData(
      color: dark ? _obsidian900 : Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: s.outlineVariant),
      ),
    ),
    dividerTheme: DividerThemeData(color: s.outlineVariant, space: 1),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? _obsidian900 : _paper100,
      surfaceTintColor: Colors.transparent,
      indicatorColor: s.primaryContainer,
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: dark ? _obsidian900 : _paper100,
      indicatorColor: s.primaryContainer,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: s.primary,
      foregroundColor: s.onPrimary,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedTextStyle: const TextStyle(
        fontWeight: FontWeight.w700,
        fontSize: 13,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: const StadiumBorder(),
        textStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: s.outlineVariant),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        shape: const StadiumBorder(),
        side: BorderSide(color: s.outlineVariant),
        selectedBackgroundColor: s.primaryContainer,
        selectedForegroundColor: s.onPrimaryContainer,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? _obsidian900 : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: s.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: s.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: s.primary, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? _paper100 : const Color(0xFF0F172A),
      contentTextStyle: TextStyle(
        color: dark ? const Color(0xFF0F172A) : Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Timecodes and todo.txt tokens.
TextStyle mono(BuildContext context, {double size = 12, FontWeight? weight}) =>
    TextStyle(
      fontFamily: 'monospace',
      fontSize: size,
      fontWeight: weight ?? FontWeight.w500,
    );

/// A small uppercase group label, as above a settings card.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
    child: Text(
      text.toUpperCase(),
      style: mono(context, size: 10.5).copyWith(
        letterSpacing: 0.8,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
