import 'package:flutter/material.dart';

/// The five signature accents that give Hana its mood.
enum AccentOption { violet, ocean, emerald, sunset, rose }

class AccentColors {
  final Color primary;
  final Color secondary;
  final Color tertiary;
  const AccentColors(this.primary, this.secondary, this.tertiary);
}

const Map<AccentOption, AccentColors> kAccents = {
  AccentOption.violet: AccentColors(Color(0xFF8B7CFF), Color(0xFFC084FC), Color(0xFF5EEAD4)),
  AccentOption.ocean: AccentColors(Color(0xFF38BDF8), Color(0xFF818CF8), Color(0xFF2DD4BF)),
  AccentOption.emerald: AccentColors(Color(0xFF34D399), Color(0xFFA3E635), Color(0xFF22D3EE)),
  AccentOption.sunset: AccentColors(Color(0xFFFB923C), Color(0xFFF472B6), Color(0xFFFACC15)),
  AccentOption.rose: AccentColors(Color(0xFFFB7185), Color(0xFFF472B6), Color(0xFFC084FC)),
};

AccentOption accentFromId(String? id) {
  return AccentOption.values.firstWhere(
    (a) => a.name == id,
    orElse: () => AccentOption.violet,
  );
}

extension AccentOptionX on AccentOption {
  String get label => switch (this) {
        AccentOption.violet => 'Violet',
        AccentOption.ocean => 'Ocean',
        AccentOption.emerald => 'Emerald',
        AccentOption.sunset => 'Sunset',
        AccentOption.rose => 'Rose',
      };

  AccentColors get colors => kAccents[this]!;
}

Color darken(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0)).toColor();
}

Color lighten(Color c, double amount) {
  final hsl = HSLColor.fromColor(c);
  return hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0)).toColor();
}

/// Colors that are shared by every widget but change with theme + accent.
class HanaColors extends ThemeExtension<HanaColors> {
  final Color bg;
  final Color bg2;
  final Color surface;
  final Color surfaceAlt;
  final Color surfaceHi;
  final Color border;
  final Color borderStrong;
  final Color text;
  final Color muted;
  final Color faint;
  final Color accent;
  final Color accent2;
  final Color accent3;
  final Color mint;
  final Color amber;
  final Color rose;
  final Color blue;
  final bool isDark;

  const HanaColors({
    required this.bg,
    required this.bg2,
    required this.surface,
    required this.surfaceAlt,
    required this.surfaceHi,
    required this.border,
    required this.borderStrong,
    required this.text,
    required this.muted,
    required this.faint,
    required this.accent,
    required this.accent2,
    required this.accent3,
    required this.mint,
    required this.amber,
    required this.rose,
    required this.blue,
    required this.isDark,
  });

  LinearGradient get cardGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: isDark
            ? [surface.withValues(alpha: 0.96), bg2.withValues(alpha: 0.72)]
            : [Colors.white, const Color(0xFFFBFAFE)],
      );

  LinearGradient get accentGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [accent, accent2],
      );

  LinearGradient get mintGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [mint, blue],
      );

  Color get navBackground => isDark
      ? const Color(0xFF0B0B11).withValues(alpha: 0.82)
      : Colors.white.withValues(alpha: 0.86);

  List<Color> get chartPalette => [accent, mint, amber, rose, blue, accent2, const Color(0xFFA3E635)];

  Color heat(double intensity) {
    if (intensity <= 0) return isDark ? Colors.white.withValues(alpha: 0.055) : const Color(0xFFE9E6F0);
    return Color.lerp(accent.withValues(alpha: 0.22), accent, intensity.clamp(0.0, 1.0))!;
  }

  @override
  HanaColors copyWith({
    Color? bg,
    Color? bg2,
    Color? surface,
    Color? surfaceAlt,
    Color? surfaceHi,
    Color? border,
    Color? borderStrong,
    Color? text,
    Color? muted,
    Color? faint,
    Color? accent,
    Color? accent2,
    Color? accent3,
    Color? mint,
    Color? amber,
    Color? rose,
    Color? blue,
    bool? isDark,
  }) {
    return HanaColors(
      bg: bg ?? this.bg,
      bg2: bg2 ?? this.bg2,
      surface: surface ?? this.surface,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      surfaceHi: surfaceHi ?? this.surfaceHi,
      border: border ?? this.border,
      borderStrong: borderStrong ?? this.borderStrong,
      text: text ?? this.text,
      muted: muted ?? this.muted,
      faint: faint ?? this.faint,
      accent: accent ?? this.accent,
      accent2: accent2 ?? this.accent2,
      accent3: accent3 ?? this.accent3,
      mint: mint ?? this.mint,
      amber: amber ?? this.amber,
      rose: rose ?? this.rose,
      blue: blue ?? this.blue,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  HanaColors lerp(ThemeExtension<HanaColors>? other, double t) {
    if (other is! HanaColors) return this;
    return HanaColors(
      bg: Color.lerp(bg, other.bg, t)!,
      bg2: Color.lerp(bg2, other.bg2, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      surfaceHi: Color.lerp(surfaceHi, other.surfaceHi, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      text: Color.lerp(text, other.text, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      faint: Color.lerp(faint, other.faint, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accent2: Color.lerp(accent2, other.accent2, t)!,
      accent3: Color.lerp(accent3, other.accent3, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      rose: Color.lerp(rose, other.rose, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

HanaColors hanaColors(Brightness brightness, AccentOption accentOption) {
  final dark = brightness == Brightness.dark;
  final accent = kAccents[accentOption]!;
  final primary = dark ? accent.primary : darken(accent.primary, 0.12);
  final primary2 = dark ? accent.secondary : darken(accent.secondary, 0.08);
  final mint = dark ? const Color(0xFF5EEAD4) : const Color(0xFF0D9488);
  final amber = dark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
  final rose = dark ? const Color(0xFFFB7185) : const Color(0xFFE11D48);
  final blue = dark ? const Color(0xFF60A5FA) : const Color(0xFF2563EB);

  if (dark) {
    return HanaColors(
      bg: const Color(0xFF07070B),
      bg2: const Color(0xFF0B0B11),
      surface: const Color(0xFF111118),
      surfaceAlt: const Color(0xFF16161F),
      surfaceHi: const Color(0xFF1D1C27),
      border: Colors.white.withValues(alpha: 0.075),
      borderStrong: Colors.white.withValues(alpha: 0.14),
      text: const Color(0xFFF4F2FA),
      muted: const Color(0xFF9B97AA),
      faint: const Color(0xFF6C687C),
      accent: primary,
      accent2: primary2,
      accent3: accent.tertiary,
      mint: mint,
      amber: amber,
      rose: rose,
      blue: blue,
      isDark: true,
    );
  }
  return HanaColors(
    bg: const Color(0xFFF3F1F7),
    bg2: const Color(0xFFEDEAF4),
    surface: Colors.white,
    surfaceAlt: const Color(0xFFF8F6FC),
    surfaceHi: const Color(0xFFF0EDF7),
    border: const Color(0xFF1B1726).withValues(alpha: 0.075),
    borderStrong: const Color(0xFF1B1726).withValues(alpha: 0.14),
    text: const Color(0xFF17141F),
    muted: const Color(0xFF6D6879),
    faint: const Color(0xFF9A95A6),
    accent: primary,
    accent2: primary2,
    accent3: darken(accent.tertiary, 0.12),
    mint: mint,
    amber: amber,
    rose: rose,
    blue: blue,
    isDark: false,
  );
}

TextTheme hanaTextTheme(HanaColors c) {
  TextStyle t(
    double size,
    FontWeight weight, {
    String? family,
    double? letterSpacing,
    double? height,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: family,
      fontSize: size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      height: height,
      color: color ?? c.text,
    );
  }

  return TextTheme(
    displayLarge: t(58, FontWeight.w700, family: 'InterDisplay', letterSpacing: -2.4, height: 1.02),
    displayMedium: t(46, FontWeight.w700, family: 'InterDisplay', letterSpacing: -1.8, height: 1.04),
    displaySmall: t(36, FontWeight.w700, family: 'InterDisplay', letterSpacing: -1.2, height: 1.08),
    headlineLarge: t(30, FontWeight.w600, family: 'InterDisplay', letterSpacing: -0.9, height: 1.12),
    headlineMedium: t(25, FontWeight.w600, family: 'InterDisplay', letterSpacing: -0.6, height: 1.16),
    headlineSmall: t(21, FontWeight.w600, family: 'InterDisplay', letterSpacing: -0.4, height: 1.2),
    titleLarge: t(18, FontWeight.w600, letterSpacing: -0.25),
    titleMedium: t(15.5, FontWeight.w600, letterSpacing: -0.15),
    titleSmall: t(13.5, FontWeight.w600, letterSpacing: -0.05),
    bodyLarge: t(15, FontWeight.w400, height: 1.5, color: c.muted),
    bodyMedium: t(13.5, FontWeight.w400, height: 1.45, color: c.muted),
    bodySmall: t(12, FontWeight.w400, height: 1.4, color: c.faint),
    labelLarge: t(13.5, FontWeight.w600, letterSpacing: 0.1),
    labelMedium: t(11.5, FontWeight.w600, letterSpacing: 0.35),
    labelSmall: t(10.5, FontWeight.w600, letterSpacing: 0.5, color: c.faint),
  );
}

ThemeData hanaTheme(Brightness brightness, AccentOption accentOption) {
  final c = hanaColors(brightness, accentOption);
  final scheme = ColorScheme.fromSeed(
    seedColor: c.accent,
    brightness: brightness,
  ).copyWith(
    primary: c.accent,
    onPrimary: Colors.white,
    secondary: c.mint,
    tertiary: c.amber,
    error: c.rose,
    surface: c.surface,
    onSurface: c.text,
    onSurfaceVariant: c.muted,
    outline: c.border,
    outlineVariant: c.border,
    surfaceContainerHighest: c.surfaceAlt,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    canvasColor: c.surface,
    fontFamily: 'Inter',
    textTheme: hanaTextTheme(c),
    splashFactory: InkRipple.splashFactory,
    dividerColor: c.border,
    extensions: [c],
    visualDensity: VisualDensity.standard,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
        TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );
}

extension HanaContext on BuildContext {
  HanaColors get hana => Theme.of(this).extension<HanaColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  double get width => MediaQuery.sizeOf(this).width;
  bool get isMobile => MediaQuery.sizeOf(this).width < 840;
  bool get isCompact => MediaQuery.sizeOf(this).width < 1100;
}
