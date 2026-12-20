import 'package:flutter/material.dart';

/// ChatFlow identity: indigo/violet-led, lavender-mist canvas, soft
/// rounded surfaces and a floating gradient nav — deliberately distinct
/// from WhatsApp's teal/green look. (Field names kept for compatibility:
/// emerald = primary indigo, mint = own-bubble lavender, etc.)
class FlowColors {
  static const emerald = Color(0xFF5B5BFF);
  static const emeraldDeep = Color(0xFF4A3AFF);
  static const tealDark = Color(0xFF0F0B1F);
  static const mint = Color(0xFFE9E4FF);
  static const mintSoft = Color(0xFFF6F4FF);
  static const warmCanvas = Color(0xFFF6F4FF);
  static const warmCanvasDark = Color(0xFF0F0B1F);
  static const ink = Color(0xFF17172B);
  static const inkSoft = Color(0xFF45455E);
  static const muted = Color(0xFF71708A);
  static const tickBlue = Color(0xFF8B5CF6);
  static const danger = Color(0xFFE5484D);
  static const amber = Color(0xFFF5A623);
  static const violet = Color(0xFF9B6BFF);
  static const coral = Color(0xFFFF8A7A);

  static const flowGradient = LinearGradient(
    colors: [Color(0xFF5B5BFF), Color(0xFF9B6BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const avatarPalette = <Color>[
    Color(0xFF6366F1),
    Color(0xFF7C5CFC),
    Color(0xFFFF6B6B),
    Color(0xFFF5A623),
    Color(0xFF2D9CDB),
    Color(0xFFEB5757),
    Color(0xFF6366F1),
    Color(0xFF9B51E0),
  ];

  static Color avatarColor(String seed) {
    var h = 0;
    for (final c in seed.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return avatarPalette[h % avatarPalette.length];
  }
}

ThemeData flowTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: FlowColors.emerald,
        brightness: brightness,
      ).copyWith(
        primary: FlowColors.emerald,
        onPrimary: Colors.white,
        secondary: FlowColors.emeraldDeep,
        surface: dark ? const Color(0xFF1B1433) : Colors.white,
        onSurface: dark ? const Color(0xFFECECF7) : FlowColors.ink,
        surfaceContainerHighest: dark
            ? const Color(0xFF251B45)
            : const Color(0xFFF1ECFF),
        outlineVariant: dark
            ? const Color(0xFF3A2C66)
            : const Color(0xFFE4DCFF),
        error: FlowColors.danger,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? FlowColors.warmCanvasDark
        : FlowColors.warmCanvas,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF17102B) : const Color(0xFFF6F4FF),
      foregroundColor: scheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0.5,
      titleTextStyle: TextStyle(
        color: scheme.onSurface,
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
      ),
    ),
    cardTheme: CardThemeData(
      color: scheme.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(26),
        borderSide: const BorderSide(color: FlowColors.emerald, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FlowColors.emerald,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: FlowColors.emerald,
      foregroundColor: Colors.white,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide.none,
      backgroundColor: scheme.surfaceContainerHighest,
      selectedColor: FlowColors.mint,
      labelStyle: TextStyle(
        color: scheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: scheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dividerTheme: DividerThemeData(
      color: scheme.outlineVariant,
      thickness: 0.7,
    ),
  );
}

/// Chat wallpapers (preset gradients). Stored per chat locally.
class Wallpapers {
  static const names = [
    'Lavender Mist',
    'Indigo',
    'Sky',
    'Lavender',
    'Peach',
    'Night',
  ];
  static List<Color> colors(int i, bool dark) {
    switch (i) {
      case 1:
        return dark
            ? const [Color(0xFF141433), Color(0xFF1B1B45)]
            : const [Color(0xFFE6E9FF), Color(0xFFD6DBFF)];
      case 2:
        return dark
            ? const [Color(0xFF0B1B26), Color(0xFF102733)]
            : const [Color(0xFFE1F0FA), Color(0xFFCFE7F7)];
      case 3:
        return dark
            ? const [Color(0xFF1B1430), Color(0xFF241A40)]
            : const [Color(0xFFEEE8FC), Color(0xFFDFD2FA)];
      case 4:
        return dark
            ? const [Color(0xFF2A1A12), Color(0xFF38221A)]
            : const [Color(0xFFFDEBDD), Color(0xFFFADDC4)];
      case 5:
        return const [Color(0xFF0F1020), Color(0xFF1B1B45)];
      default:
        return dark
            ? const [Color(0xFF0F0B1F), Color(0xFF1B1433)]
            : const [Color(0xFFF6F4FF), Color(0xFFEEE8FF)];
    }
  }
}
