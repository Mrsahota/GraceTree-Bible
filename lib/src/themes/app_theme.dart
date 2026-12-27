import 'package:flutter/material.dart';

/// 9:16 Dark Mode Design System Tokens & Glassmorphism Helpers
class DarkModeDesignSystem {
  static const Color bgMidnightStart = Color(0xFF0D0B1D);
  static const Color midnightBackground = Color(0xFF0D0B1D);
  static const Color bgMidnightMid = Color(0xFF1A1635);
  static const Color bgMidnightEnd = Color(0xFF231C47);

  static const LinearGradient backgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgMidnightStart, bgMidnightMid, bgMidnightEnd],
  );

  static const Color goldPrimary = Color(0xFFFFD700);
  static const Color goldSecondary = Color(0xE6B800);
  static const Color goldSubtle = Color(0x26FFD700);
  static const Color goldGlow = Color(0x40FFD700);

  static const Color glassBg = Color(0x0AFFFFFF);
  static const Color glassBorder = Color(0x14FFFFFF);

  // OT / NT Book Card Colors & Borders
  static const Color otCardBg = Color(0x38B45309);
  static const Color otCardBorder = Color(0x59F59E0B);

  static const Color ntCardBg = Color(0x401E3A8A);
  static const Color ntCardBorder = Color(0x5960A5FA);

  // Glassmorphism Card Decoration
  static BoxDecoration glassDecoration({
    Color? bg,
    Color? borderColor,
    double borderRadius = 16,
    bool isGoldGlow = false,
  }) {
    return BoxDecoration(
      color: bg ?? glassBg,
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? (isGoldGlow ? goldSubtle : glassBorder),
        width: 1,
      ),
      boxShadow: isGoldGlow
          ? [
              BoxShadow(
                color: goldGlow.withValues(alpha: 0.15),
                blurRadius: 16,
                spreadRadius: 1,
              )
            ]
          : null,
    );
  }
}

/// A color theme of the app (light/dark variants with a seed color).
class AppThemeDef {
  final String id;
  final String nameKey; // key into ui_strings.json
  final Color seed;
  final bool dark;
  final Color scaffold;

  const AppThemeDef({
    required this.id,
    required this.nameKey,
    required this.seed,
    required this.dark,
    required this.scaffold,
  });
}

const List<AppThemeDef> appThemes = [
  AppThemeDef(
      id: 'grace',
      nameKey: 'themeGrace',
      seed: Color(0xFF2E7D32),
      dark: false,
      scaffold: Color(0xFFF1F8E9)),
  AppThemeDef(
      id: 'forest',
      nameKey: 'themeForest',
      seed: Color(0xFF1B5E20),
      dark: true,
      scaffold: Color(0xFF0B1F10)),
  AppThemeDef(
      id: 'sunrise',
      nameKey: 'themeSunrise',
      seed: Color(0xFFE65100),
      dark: false,
      scaffold: Color(0xFFFFF3E0)),
  AppThemeDef(
      id: 'sunset',
      nameKey: 'themeSunset',
      seed: Color(0xFF6A1B9A),
      dark: true,
      scaffold: Color(0xFF1A0B2E)),
  AppThemeDef(
      id: 'ocean',
      nameKey: 'themeOcean',
      seed: Color(0xFF0277BD),
      dark: false,
      scaffold: Color(0xFFE1F5FE)),
  AppThemeDef(
      id: 'night',
      nameKey: 'themeNight',
      seed: Color(0xFF283593),
      dark: true,
      scaffold: Color(0xFF0A0E27)),
  AppThemeDef(
      id: 'sepia',
      nameKey: 'themeSepia',
      seed: Color(0xFF6D4C41),
      dark: false,
      scaffold: Color(0xFFEFEBE9)),
  AppThemeDef(
      id: 'royal',
      nameKey: 'themeRoyal',
      seed: Color(0xFF8E24AA),
      dark: false,
      scaffold: Color(0xFFF3E5F5)),
];

AppThemeDef themeById(String id) =>
    appThemes.firstWhere((t) => t.id == id, orElse: () => appThemes.first);

/// A procedural wallpaper: gradient sky + the grace tree (see tree_art.dart).
class WallpaperDef {
  final String id;
  final String nameKey;
  final List<Color> gradient;
  final Color trunk;
  final List<Color> leaves;
  final bool stars;
  final bool hills;

  const WallpaperDef({
    required this.id,
    required this.nameKey,
    required this.gradient,
    required this.trunk,
    required this.leaves,
    this.stars = false,
    this.hills = false,
  });
}

const List<WallpaperDef> wallpapers = [
  WallpaperDef(
    id: 'orchard',
    nameKey: 'wpOrchard',
    gradient: [Color(0xFFB3E5FC), Color(0xFFE8F5E9)],
    trunk: Color(0xFF5D4037),
    leaves: [Color(0xFF66BB6A), Color(0xFF43A047), Color(0xFF81C784)],
    hills: true,
  ),
  WallpaperDef(
    id: 'stars',
    nameKey: 'wpStars',
    gradient: [Color(0xFF0D1B2A), Color(0xFF1B263B), Color(0xFF415A77)],
    trunk: Color(0xFF3E2723),
    leaves: [Color(0xFF2E7D32), Color(0xFF1B5E20), Color(0xFF4CAF50)],
    stars: true,
  ),
  WallpaperDef(
    id: 'hills',
    nameKey: 'wpHills',
    gradient: [Color(0xFFDCEDC8), Color(0xFFC8E6C9)],
    trunk: Color(0xFF6D4C41),
    leaves: [Color(0xFF558B2F), Color(0xFF7CB342), Color(0xFF9CCC65)],
    hills: true,
  ),
  WallpaperDef(
    id: 'river',
    nameKey: 'wpRiver',
    gradient: [Color(0xFFB2EBF2), Color(0xFF80DEEA), Color(0xFF4DD0E1)],
    trunk: Color(0xFF4E342E),
    leaves: [Color(0xFF00897B), Color(0xFF26A69A), Color(0xFF4DB6AC)],
    hills: true,
  ),
  WallpaperDef(
    id: 'desert',
    nameKey: 'wpDesert',
    gradient: [Color(0xFFFFECB3), Color(0xFFFFE082), Color(0xFFFFCC80)],
    trunk: Color(0xFF795548),
    leaves: [Color(0xFFC0CA33), Color(0xFFAED581), Color(0xFFD4E157)],
  ),
  WallpaperDef(
    id: 'snow',
    nameKey: 'wpSnow',
    gradient: [Color(0xFFECEFF1), Color(0xFFFFFFFF), Color(0xFFCFD8DC)],
    trunk: Color(0xFF546E7A),
    leaves: [Color(0xFF78909C), Color(0xFF90A4AE), Color(0xFFB0BEC5)],
    stars: true,
  ),
  WallpaperDef(
    id: 'sunset',
    nameKey: 'wpSunset',
    gradient: [Color(0xFF3E2723), Color(0xFFBF360C), Color(0xFFFF7043), Color(0xFFFFAB40)],
    trunk: Color(0xFF212121),
    leaves: [Color(0xFFD84315), Color(0xFFE64A19), Color(0xFFFF5722)],
  ),
  WallpaperDef(
    id: 'plain',
    nameKey: 'wpPlain',
    gradient: [Color(0xFFF5F5F5), Color(0xFFEEEEEE)],
    trunk: Color(0xFF616161),
    leaves: [Color(0xFF9E9E9E), Color(0xFFBDBDBD), Color(0xFF757575)],
  ),
];

WallpaperDef wallpaperById(String id) => wallpapers.firstWhere(
      (w) => w.id == id,
      orElse: () => wallpapers.first,
    );

/// Brightness override for the light/dark mode switch: null = follow the
/// theme's own brightness, otherwise force light or dark.
ThemeData buildTheme(AppThemeDef def, {Brightness? brightnessOverride}) {
  final brightness = brightnessOverride ?? (def.dark ? Brightness.dark : Brightness.light);
  final scheme = ColorScheme.fromSeed(seedColor: def.seed, brightness: brightness);
  // Use scheme.surface for scaffold to properly respect brightness (light/dark mode)
  // def.scaffold was a fixed color per theme; scheme.surface adapts to brightness
  final isDark = brightness == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: isDark
          ? scheme.surface.withValues(alpha: 0.82)
          : Colors.white.withValues(alpha: 0.88),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    textTheme: TextTheme(
      titleLarge: TextStyle(
          fontWeight: FontWeight.bold, color: scheme.onSurface, fontFamily: 'GT Sans'),
      bodyLarge: TextStyle(color: scheme.onSurface, fontFamily: 'GT Sans'),
      bodyMedium: TextStyle(color: scheme.onSurface, fontFamily: 'GT Sans'),
    ),
  );
}
