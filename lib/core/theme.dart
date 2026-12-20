import 'package:flutter/material.dart';

/// ChatFlow identity: emerald/teal-led, warm chat canvas, rounded surfaces.
/// Original palette inspired by modern messenger UI kits (not a WhatsApp copy).
class FlowColors {
  static const emerald = Color(0xFF00A884);
  static const emeraldDeep = Color(0xFF008069);
  static const tealDark = Color(0xFF0B3B39);
  static const mint = Color(0xFFD9FDD3);
  static const mintSoft = Color(0xFFE7F8F0);
  static const warmCanvas = Color(0xFFECE5DD);
  static const warmCanvasDark = Color(0xFF0B141A);
  static const ink = Color(0xFF111B21);
  static const inkSoft = Color(0xFF3B4A54);
  static const muted = Color(0xFF667781);
  static const tickBlue = Color(0xFF53BDEB);
  static const danger = Color(0xFFE5484D);
  static const amber = Color(0xFFF5A623);
  static const violet = Color(0xFF7C5CFC);
  static const coral = Color(0xFFFF6B6B);

  static const flowGradient = LinearGradient(
    colors: [Color(0xFF00C896), Color(0xFF008069), Color(0xFF0B7285)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const avatarPalette = <Color>[
    Color(0xFF00A884), Color(0xFF7C5CFC), Color(0xFFFF6B6B),
    Color(0xFFF5A623), Color(0xFF2D9CDB), Color(0xFFEB5757),
    Color(0xFF27AE60), Color(0xFF9B51E0),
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
  final scheme = ColorScheme.fromSeed(
    seedColor: FlowColors.emerald,
    brightness: brightness,
  ).copyWith(
    primary: FlowColors.emerald,
    onPrimary: Colors.white,
    secondary: FlowColors.emeraldDeep,
    surface: dark ? const Color(0xFF111B21) : Colors.white,
    onSurface: dark ? const Color(0xFFE9EDEF) : FlowColors.ink,
    surfaceContainerHighest:
        dark ? const Color(0xFF1F2C34) : const Color(0xFFF0F2F5),
    outlineVariant: dark ? const Color(0xFF2A3942) : const Color(0xFFE3E8EB),
    error: FlowColors.danger,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor:
        dark ? FlowColors.warmCanvasDark : const Color(0xFFF7F8F7),
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? const Color(0xFF1F2C34) : Colors.white,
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
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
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
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide.none,
      backgroundColor: scheme.surfaceContainerHighest,
      selectedColor: FlowColors.mint,
      labelStyle: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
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
    dividerTheme: DividerThemeData(color: scheme.outlineVariant, thickness: 0.7),
  );
}

/// Chat wallpapers (preset gradients). Stored per chat locally.
class Wallpapers {
  static const names = ['Flow Warm', 'Mint', 'Sky', 'Lavender', 'Peach', 'Night'];
  static List<Color> colors(int i, bool dark) {
    switch (i) {
      case 1:
        return dark
            ? const [Color(0xFF0C1F1A), Color(0xFF10281F)]
            : const [Color(0xFFE3F6EC), Color(0xFFD2EFE0)];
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
        return const [Color(0xFF0B141A), Color(0xFF12222E)];
      default:
        return dark
            ? const [Color(0xFF0B141A), Color(0xFF0E1B22)]
            : const [Color(0xFFECE5DD), Color(0xFFE6DDD2)];
    }
  }
}
