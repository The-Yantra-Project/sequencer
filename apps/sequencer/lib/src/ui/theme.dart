import 'package:material_ui/material_ui.dart';

const spruce = Color(0xFF0B6B5A);
const spruce50 = Color(0xFFEEF8F5);
const spruce100 = Color(0xFFD4EFE7);
const spruce200 = Color(0xFFA9DFCF);
const spruce300 = Color(0xFF72C7B0);
const spruce400 = Color(0xFF3CA98E);
const spruce500 = Color(0xFF1D8A72);
const spruce600 = Color(0xFF0B6B5A);
const spruce700 = Color(0xFF095548);
const spruce800 = Color(0xFF09443A);
const spruce900 = Color(0xFF073830);

const paper50 = Color(0xFFFAF9F6);
const paper100 = Color(0xFFF4F2EC);
const paper200 = Color(0xFFE8E5DC);
const paper300 = Color(0xFFD6D2C6);

const obsidian950 = Color(0xFF0C1110);
const obsidian900 = Color(0xFF121917);
const obsidian850 = Color(0xFF17201E);
const obsidian800 = Color(0xFF1E2926);
const obsidian700 = Color(0xFF2A3734);

const slate100 = Color(0xFFF1F5F9);
const slate200 = Color(0xFFE2E8F0);
const slate300 = Color(0xFFCBD5E1);
const slate400 = Color(0xFF94A3B8);
const slate500 = Color(0xFF64748B);
const slate600 = Color(0xFF475569);
const slate700 = Color(0xFF334155);
const slate900 = Color(0xFF0F172A);

const amber50 = Color(0xFFFFFBEB);
const amber100 = Color(0xFFFEF3C7);
const amber200 = Color(0xFFFDE68A);
const amber300 = Color(0xFFFCD34D);
const amber500 = Color(0xFFF59E0B);
const amber600 = Color(0xFFD97706);
const amber700 = Color(0xFFB45309);
const amber800 = Color(0xFF92400E);
const amber900 = Color(0xFF78350F);
const amber950 = Color(0xFF451A03);

const indigo100 = Color(0xFFE0E7FF);
const indigo300 = Color(0xFFA5B4FC);
const indigo700 = Color(0xFF4338CA);
const indigo800 = Color(0xFF3730A3);
const indigo900 = Color(0xFF312E81);
const indigo950 = Color(0xFF1E1B4B);

const rose100 = Color(0xFFFFE4E6);
const rose800 = Color(0xFF9F1239);
const rose900 = Color(0xFF881337);
const sky100 = Color(0xFFE0F2FE);
const sky800 = Color(0xFF075985);
const teal100 = Color(0xFFCCFBF1);
const teal800 = Color(0xFF115E59);
const orange100 = Color(0xFFFFEDD5);
const orange800 = Color(0xFF9A3412);
const emerald600 = Color(0xFF059669);

/// Spruce on warm paper (light) or obsidian pine (dark).
ThemeData sequencerTheme(Brightness b) {
  final dark = b == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: spruce, brightness: b);
  final s = base.copyWith(
    primary: spruce600,
    onPrimary: Colors.white,
    primaryContainer: dark ? const Color(0xFF0B352E) : spruce100,
    onPrimaryContainer: dark ? spruce200 : spruce800,
    secondary: dark ? const Color(0xFFD97706) : amber700,
    onSecondary: Colors.white,
    secondaryContainer: dark ? amber950 : amber50,
    onSecondaryContainer: dark ? amber100 : amber900,
    tertiary: dark ? amber500 : amber700,
    onTertiary: Colors.white,
    tertiaryContainer: dark ? amber950 : amber50,
    onTertiaryContainer: dark ? amber200 : amber900,
    error: dark ? const Color(0xFFF87171) : const Color(0xFFC83737),
    onError: dark ? const Color(0xFF3A0B0B) : Colors.white,
    errorContainer: dark ? const Color(0xFF451A1A) : const Color(0xFFFCE4E4),
    onErrorContainer: dark ? const Color(0xFFFECACA) : const Color(0xFF7F1D1D),
    surface: dark ? obsidian950 : paper50,
    onSurface: dark ? slate100 : slate900,
    onSurfaceVariant: dark ? slate400 : slate500,
    surfaceContainerLowest: dark ? obsidian900 : Colors.white,
    surfaceContainerLow: dark ? obsidian900 : Colors.white,
    surfaceContainer: dark ? obsidian900 : paper100,
    surfaceContainerHigh: dark ? obsidian800 : paper200,
    surfaceContainerHighest: dark ? obsidian800 : paper200,
    outline: dark ? slate500 : slate400,
    outlineVariant: dark ? obsidian800 : paper200,
  );
  final display = 'Plus Jakarta Sans';
  final textTheme =
      ThemeData(brightness: b, useMaterial3: true, fontFamily: 'Inter')
          .textTheme
          .apply(bodyColor: s.onSurface, displayColor: s.onSurface)
          .copyWith(
            headlineLarge: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w800,
              fontSize: 24,
              letterSpacing: -0.5,
              color: s.onSurface,
            ),
            headlineMedium: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w800,
              fontSize: 20,
              letterSpacing: -0.4,
              color: s.onSurface,
            ),
            headlineSmall: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: -0.3,
              color: s.onSurface,
            ),
            titleLarge: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w800,
              fontSize: 20,
              letterSpacing: -0.3,
              color: s.onSurface,
            ),
            titleMedium: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: s.onSurface,
            ),
            titleSmall: TextStyle(
              fontFamily: display,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: s.onSurface,
            ),
            labelLarge: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
            labelMedium: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            labelSmall: const TextStyle(
              fontFamily: 'Inter',
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
          );
  final cardBorder = dark ? obsidian800 : paper200;
  final fieldBorder = dark ? obsidian700 : paper300;
  return ThemeData(
    colorScheme: s,
    useMaterial3: true,
    fontFamily: 'Inter',
    textTheme: textTheme,
    scaffoldBackgroundColor: s.surface,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: AppBarTheme(
      backgroundColor: s.surface,
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: s.onSurface,
        fontFamily: display,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: dark ? obsidian900 : Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cardBorder),
      ),
    ),
    dividerTheme: DividerThemeData(color: s.outlineVariant, space: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: dark ? obsidian900 : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: fieldBorder),
      ),
      titleTextStyle: TextStyle(
        color: s.onSurface,
        fontFamily: display,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
      contentTextStyle: TextStyle(color: s.onSurface, fontSize: 12),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: dark ? obsidian900 : paper50,
      surfaceTintColor: Colors.transparent,
      modalBackgroundColor: dark ? obsidian900 : paper50,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      showDragHandle: true,
      dragHandleColor: dark ? obsidian700 : slate300,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: dark ? obsidian900 : paper100,
      surfaceTintColor: Colors.transparent,
      indicatorColor: s.primaryContainer,
      labelTextStyle: const WidgetStatePropertyAll(
        TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600),
      ),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: dark ? obsidian900 : paper100,
      indicatorColor: s.primaryContainer,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: spruce600,
      foregroundColor: Colors.white,
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      extendedTextStyle: const TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: spruce600,
        foregroundColor: Colors.white,
        disabledBackgroundColor: spruce600.withValues(alpha: 0.4),
        disabledForegroundColor: Colors.white.withValues(alpha: 0.8),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        minimumSize: const Size(0, 38),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: s.onSurface,
        side: BorderSide(color: fieldBorder),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        minimumSize: const Size(0, 38),
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: dark ? spruce300 : spruce700,
        textStyle: const TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: s.onSurfaceVariant),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStatePropertyAll(BorderSide(color: fieldBorder)),
        shape: const WidgetStatePropertyAll(StadiumBorder()),
        textStyle: const WidgetStatePropertyAll(
          TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (dark ? obsidian700 : Colors.white)
              : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? (dark ? spruce200 : spruce700)
              : (dark ? slate400 : slate500),
        ),
        iconColor: WidgetStatePropertyAll(dark ? slate400 : slate500),
      ),
    ),
    switchTheme: SwitchThemeData(
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? spruce600
            : (dark ? obsidian700 : paper300),
      ),
      trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      thumbColor: const WidgetStatePropertyAll(Colors.white),
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? spruce600
            : Colors.transparent,
      ),
      checkColor: const WidgetStatePropertyAll(Colors.white),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      side: BorderSide(color: dark ? slate600 : slate300, width: 1.5),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: dark ? obsidian850 : paper50,
      selectedColor: s.primaryContainer,
      disabledColor: s.surfaceContainerHigh,
      side: BorderSide(color: fieldBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: s.onSurface,
      ),
      secondaryLabelStyle: TextStyle(
        fontFamily: 'Inter',
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: s.onPrimaryContainer,
      ),
      checkmarkColor: dark ? spruce200 : spruce700,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? obsidian950 : Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      labelStyle: TextStyle(
        fontFamily: 'Inter',
        color: s.onSurfaceVariant,
        fontSize: 12,
      ),
      floatingLabelStyle: TextStyle(
        fontFamily: 'Inter',
        color: dark ? slate300 : slate600,
        fontSize: 11,
      ),
      hintStyle: TextStyle(
        fontFamily: 'Inter',
        color: dark ? slate500 : slate400,
        fontSize: 12,
      ),
      helperStyle: TextStyle(
        fontFamily: 'Inter',
        color: s.onSurfaceVariant,
        fontSize: 11,
      ),
      errorStyle: TextStyle(color: s.error, fontSize: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: fieldBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: fieldBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: spruce600, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: s.error),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: s.error, width: 1.5),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: dark ? paper100 : slate900,
      contentTextStyle: TextStyle(
        color: dark ? slate900 : Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
  );
}

/// Timecodes and todo.txt tokens.
TextStyle mono(BuildContext context, {double size = 12, FontWeight? weight}) =>
    TextStyle(
      fontFamily: 'JetBrains Mono',
      fontSize: size,
      fontWeight: weight ?? FontWeight.w500,
    );

TextStyle displayFont({
  double size = 14,
  FontWeight weight = FontWeight.w700,
}) => TextStyle(
  fontFamily: 'Plus Jakarta Sans',
  fontSize: size,
  fontWeight: weight,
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
        letterSpacing: 0.9,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}
