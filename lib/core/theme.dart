import 'package:flutter/material.dart';

/// ChatFlow colour themes. Default identity: Deep Ocean (fresh sky-blue,
/// deliberately distinct from WhatsApp green). Users can switch in
/// Settings -> Appearance; choice persists locally via GetStorage.
class FlowPalette {
  final String id;
  final String name;
  final Color primary; // buttons, FAB, active states
  final Color primaryDeep; // darker primary / icons
  final Color gradientEnd; // header / sent-bubble gradient end
  final Color headerStart;
  final Color lightBg;
  final Color darkBg;
  final Color darkSurface;
  final Color darkSurfaceHigh;
  final Color lightSurfaceHigh;
  final Color outlineLight;
  final Color outlineDark;
  final Color nav; // bottom nav / icon rail base
  final Color navDark;
  final Color soft; // soft tint (mintSoft)
  final Color softBubble; // own-bubble soft tint (mint)
  final Color tick;
  final Color onPrimary;
  const FlowPalette({
    required this.id,
    required this.name,
    required this.primary,
    required this.primaryDeep,
    required this.gradientEnd,
    required this.headerStart,
    required this.lightBg,
    required this.darkBg,
    required this.darkSurface,
    required this.darkSurfaceHigh,
    required this.lightSurfaceHigh,
    required this.outlineLight,
    required this.outlineDark,
    required this.nav,
    required this.navDark,
    required this.soft,
    required this.softBubble,
    required this.tick,
    this.onPrimary = Colors.white,
  });
  LinearGradient get gradient => LinearGradient(
    colors: [headerStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  LinearGradient get sentGradient => LinearGradient(
    colors: [primary, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class FlowThemes {
  static const deepOcean = FlowPalette(
    id: 'deep_ocean',
    name: 'Deep Ocean',
    primary: Color(0xFF0284C7),
    primaryDeep: Color(0xFF0369A1),
    gradientEnd: Color(0xFF06B6D4),
    headerStart: Color(0xFF0369A1),
    lightBg: Color(0xFFF0F9FF),
    darkBg: Color(0xFF04121F),
    darkSurface: Color(0xFF0A2233),
    darkSurfaceHigh: Color(0xFF0F3049),
    lightSurfaceHigh: Color(0xFFE0F2FE),
    outlineLight: Color(0xFFBAE6FD),
    outlineDark: Color(0xFF164E63),
    nav: Color(0xFF082F49),
    navDark: Color(0xFF041E33),
    soft: Color(0xFFE0F2FE),
    softBubble: Color(0xFFBAE6FD),
    tick: Color(0xFF0284C7),
  );
  static const tealWave = FlowPalette(
    id: 'teal_wave',
    name: 'Teal Wave',
    primary: Color(0xFF0D9488),
    primaryDeep: Color(0xFF0F766E),
    gradientEnd: Color(0xFF14B8A6),
    headerStart: Color(0xFF134E4A),
    lightBg: Color(0xFFF0FDFA),
    darkBg: Color(0xFF02181A),
    darkSurface: Color(0xFF0A2A2C),
    darkSurfaceHigh: Color(0xFF0F3A3D),
    lightSurfaceHigh: Color(0xFFCCFBF1),
    outlineLight: Color(0xFF99F6E4),
    outlineDark: Color(0xFF115E59),
    nav: Color(0xFF042F2E),
    navDark: Color(0xFF021F1E),
    soft: Color(0xFFCCFBF1),
    softBubble: Color(0xFF99F6E4),
    tick: Color(0xFF0D9488),
  );
  static const moltenGold = FlowPalette(
    id: 'molten_gold',
    name: 'Molten Gold',
    primary: Color(0xFFD97706),
    primaryDeep: Color(0xFFB45309),
    gradientEnd: Color(0xFFFACC15),
    headerStart: Color(0xFF92400E),
    lightBg: Color(0xFFFFFBEB),
    darkBg: Color(0xFF0B0F19),
    darkSurface: Color(0xFF151B2A),
    darkSurfaceHigh: Color(0xFF1F2937),
    lightSurfaceHigh: Color(0xFFFEF3C7),
    outlineLight: Color(0xFFFDE68A),
    outlineDark: Color(0xFF78350F),
    nav: Color(0xFF111827),
    navDark: Color(0xFF030712),
    soft: Color(0xFFFEF3C7),
    softBubble: Color(0xFFFDE68A),
    tick: Color(0xFFD97706),
    onPrimary: Color(0xFF111827),
  );
  static const royalBlueViolet = FlowPalette(
    id: 'royal_blue_violet',
    name: 'Royal Blue-Violet',
    primary: Color(0xFF2563EB),
    primaryDeep: Color(0xFF1E3A8A),
    gradientEnd: Color(0xFF7C3AED),
    headerStart: Color(0xFF1E3A8A),
    lightBg: Color(0xFFEEF2FF),
    darkBg: Color(0xFF0A0F24),
    darkSurface: Color(0xFF141B3D),
    darkSurfaceHigh: Color(0xFF1E2A5A),
    lightSurfaceHigh: Color(0xFFE0E7FF),
    outlineLight: Color(0xFFC7D2FE),
    outlineDark: Color(0xFF3730A3),
    nav: Color(0xFF172554),
    navDark: Color(0xFF0B1233),
    soft: Color(0xFFE0E7FF),
    softBubble: Color(0xFFC7D2FE),
    tick: Color(0xFF4F46E5),
  );
  static const coralSunset = FlowPalette(
    id: 'coral_sunset',
    name: 'Coral Sunset',
    primary: Color(0xFFDB2777),
    primaryDeep: Color(0xFF9D174D),
    gradientEnd: Color(0xFFF97316),
    headerStart: Color(0xFFEC4899),
    lightBg: Color(0xFFFFF7ED),
    darkBg: Color(0xFF1F0A12),
    darkSurface: Color(0xFF33121F),
    darkSurfaceHigh: Color(0xFF471A2B),
    lightSurfaceHigh: Color(0xFFFFE4E6),
    outlineLight: Color(0xFFFECDD3),
    outlineDark: Color(0xFF881337),
    nav: Color(0xFF9D174D),
    navDark: Color(0xFF4A0E2E),
    soft: Color(0xFFFFE4E6),
    softBubble: Color(0xFFFECDD3),
    tick: Color(0xFFDB2777),
  );
  static const monoMinimal = FlowPalette(
    id: 'mono_minimal',
    name: 'Mono Minimal',
    primary: Color(0xFF111827),
    primaryDeep: Color(0xFF030712),
    gradientEnd: Color(0xFF374151),
    headerStart: Color(0xFF111827),
    lightBg: Color(0xFFFAFAFA),
    darkBg: Color(0xFF09090B),
    darkSurface: Color(0xFF18181B),
    darkSurfaceHigh: Color(0xFF27272A),
    lightSurfaceHigh: Color(0xFFF4F4F5),
    outlineLight: Color(0xFFE5E7EB),
    outlineDark: Color(0xFF3F3F46),
    nav: Color(0xFF111827),
    navDark: Color(0xFF000000),
    soft: Color(0xFFF4F4F5),
    softBubble: Color(0xFFE5E7EB),
    tick: Color(0xFF111827),
  );
  static const lavenderFlow = FlowPalette(
    id: 'lavender_flow',
    name: 'Lavender Flow',
    primary: Color(0xFF5B5BFF),
    primaryDeep: Color(0xFF4A3AFF),
    gradientEnd: Color(0xFF9B6BFF),
    headerStart: Color(0xFF5B5BFF),
    lightBg: Color(0xFFF6F4FF),
    darkBg: Color(0xFF0F0B1F),
    darkSurface: Color(0xFF1B1433),
    darkSurfaceHigh: Color(0xFF251B45),
    lightSurfaceHigh: Color(0xFFF1ECFF),
    outlineLight: Color(0xFFE4DCFF),
    outlineDark: Color(0xFF3A2C66),
    nav: Color(0xFF251B45),
    navDark: Color(0xFF17102B),
    soft: Color(0xFFF6F4FF),
    softBubble: Color(0xFFE9E4FF),
    tick: Color(0xFF8B5CF6),
  );

  static const all = [
    deepOcean,
    tealWave,
    moltenGold,
    royalBlueViolet,
    coralSunset,
    monoMinimal,
    lavenderFlow,
  ];

  /// Currently applied palette (set by SessionController before runApp
  /// and on every picker change; app rebuilds via Obx in main).
  static FlowPalette current = deepOcean;

  static FlowPalette byId(String? id) =>
      all.firstWhere((t) => t.id == id, orElse: () => deepOcean);
}

/// Legacy field names kept for compatibility across screens; values now
/// follow the selected [FlowThemes.current] palette.
class FlowColors {
  static Color get emerald => FlowThemes.current.primary;
  static Color get emeraldDeep => FlowThemes.current.primaryDeep;
  static Color get tealDark => FlowThemes.current.nav;
  static Color get mint => FlowThemes.current.softBubble;
  static Color get mintSoft => FlowThemes.current.soft;
  static Color get warmCanvas => FlowThemes.current.lightBg;
  static Color get warmCanvasDark => FlowThemes.current.darkBg;
  static const ink = Color(0xFF17172B);
  static const inkSoft = Color(0xFF45455E);
  static const muted = Color(0xFF71708A);
  static Color get tickBlue => FlowThemes.current.tick;
  static const danger = Color(0xFFE5484D);
  static const amber = Color(0xFFF5A623);
  static Color get violet => FlowThemes.current.gradientEnd;
  static const coral = Color(0xFFFF8A7A);

  static LinearGradient get flowGradient => FlowThemes.current.gradient;
  static LinearGradient get sentGradient => FlowThemes.current.sentGradient;

  static const avatarPalette = <Color>[
    Color(0xFF0284C7),
    Color(0xFF0D9488),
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
  final t = FlowThemes.current;
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(
        seedColor: t.primary,
        brightness: brightness,
      ).copyWith(
        primary: t.primary,
        onPrimary: t.onPrimary,
        secondary: t.primaryDeep,
        surface: dark ? t.darkSurface : Colors.white,
        onSurface: dark ? const Color(0xFFECECF7) : FlowColors.ink,
        surfaceContainerHighest: dark ? t.darkSurfaceHigh : t.lightSurfaceHigh,
        outlineVariant: dark ? t.outlineDark : t.outlineLight,
        error: FlowColors.danger,
      );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark ? t.darkBg : t.lightBg,
    appBarTheme: AppBarTheme(
      backgroundColor: dark ? t.darkSurface : t.lightBg,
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
        borderSide: BorderSide(color: t.primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: t.primary,
        foregroundColor: t.onPrimary,
        minimumSize: const Size(0, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: t.primary,
      foregroundColor: t.onPrimary,
    ),
    chipTheme: ChipThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide.none,
      backgroundColor: scheme.surfaceContainerHighest,
      selectedColor: t.softBubble,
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

/// Chat wallpapers: 12 premium designs (Claude-consulted), each a
/// different family, colours always from the selected theme.
/// Stored per chat by index.
class Wallpapers {
  static const names = [
    'Abyssal Silk',
    'Gatsby Fan',
    'Survey Lines',
    'Cut Crystal',
    'Gilded Vein',
    'Hanami Drift',
    'Horizon Grid',
    'Pressroom',
    'Kumiko Lattice',
    'Star Atlas',
    'Folded Satin',
    'Pocket Doodles',
    'Starry Night',
    'Speed Cars',
    'Cricket Fever',
    'Football Arena',
    'Space Trip',
    'Music Beats',
    'Gaming Zone',
    'Love Hearts',
    'Mountain 4K',
    'Forest Light',
    'City Night',
    'Sports Car',
    'Cricket Stadium',
    'Football Pitch',
    'Deep Space',
    'Ocean Dive',
    'Neon Retro',
    'Flower Bloom',
    'Abstract Flow',
    'Foggy Hills',
  ];

  /// Premium photo wallpapers (patterns 40+): real 4K-style photos.
  static const photoUrls = [
    'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1514565131-fce0801e5785?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1503376780353-7e6692767b70?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1579952363873-27f3bade9f55?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1462331940025-496dfbfc7564?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1505118380757-91f5f5632de0?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1550745165-9bc0b252726f?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1490750967868-88aa4486c946?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1557672172-298e090bd0f1?w=1200&q=80&auto=format&fit=crop',
    'https://images.unsplash.com/photo-1470071459604-3b5ec3a7fe05?w=1200&q=80&auto=format&fit=crop',
  ];

  static String? photoUrl(int i) {
    final p = patterns[i % patterns.length];
    if (p < 40) return null;
    return photoUrls[(p - 40) % photoUrls.length];
  }

  /// Premium pattern ids in widgets.dart (11-22).
  static const patterns = [
    11,
    12,
    13,
    14,
    15,
    16,
    17,
    18,
    19,
    20,
    21,
    22,
    23,
    24,
    25,
    26,
    27,
    28,
    29,
    30,
  ];

  static List<Color> colors(int i, bool dark) {
    final t = FlowThemes.current;
    return dark ? [t.darkBg, t.darkSurface] : [t.lightBg, t.soft];
  }

  static Color accent(int i, bool dark) => FlowThemes.current.primary;
}
