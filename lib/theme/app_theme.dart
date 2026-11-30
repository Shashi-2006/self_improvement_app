// ─────────────────────────────────────────────────────────────────────────────
// THEME — the mockup's exact tokens, as code.
//
// Source of truth: the v9 mockup (self-improvement-app-ui.html). Every
// colour, radius and shadow below is copied from that file's .screen tokens
// (dark = default, light = [data-theme="light"]). Do not "improve" these
// values — if the app looks different from the mockup, the tokens are the
// first place to check.
//
// Fonts: Manrope for UI/body, IBM Plex Mono for numbers and small labels
// (bundled in fonts/, declared in pubspec.yaml).
//
// Meaning of the colours (one accent per meaning, no purple gradients):
//   emerald = done / productive / "go"
//   amber   = warning / wasted time / XP / streak
//   sky blue = water / information
//   orange-red = blocked / over the limit
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';

/// All colours of one theme, straight from the mockup's CSS variables.
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.bg,
    required this.bgGlow,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.line,
    required this.lineStrong,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.accent,
    required this.accentBright,
    required this.accentText,
    required this.accentInk,
    required this.accentSoft,
    required this.accentLine,
    required this.accentShadow,
    required this.badgeInk,
    required this.heroA,
    required this.heroB,
    required this.amber,
    required this.amberStrong,
    required this.amberBg,
    required this.amberLine,
    required this.amberInk,
    required this.amberDeep,
    required this.danger,
    required this.dangerText,
    required this.dangerBg,
    required this.dangerLine,
    required this.dangerInk,
    required this.blue,
    required this.blueText,
    required this.blueBg,
    required this.blueLine,
    required this.blueInkbtn,
    required this.track,
    required this.trackBlue,
    required this.ghostBg,
    required this.ghostBgActive,
    required this.fieldBg,
    required this.tabbarBg,
    required this.toastBg,
    required this.toastInk,
    required this.orbitBgCenter,
    required this.orbitBgEdge,
    required this.orbitPanel,
    required this.orbitChip,
    required this.orbitRing,
    required this.orbitRing2,
    required this.oiBorder,
    required this.rkBg,
    required this.rkInk,
    required this.tintAmber,
    required this.tintGreen,
    required this.tintBlue,
    required this.tintViolet,
    required this.tintSky,
    required this.pillProdBg,
    required this.pillProdInk,
    required this.pillNonBg,
    required this.pillNonInk,
    required this.pillUndBg,
    required this.pillUndInk,
    required this.deltaUpBg,
    required this.deltaUpInk,
    required this.deltaDownBg,
    required this.deltaDownInk,
    required this.bubbleMe,
    required this.toggleBg,
    required this.knobBg,
    required this.cardShadow,
    required this.popShadow,
  });

  final Brightness brightness;
  final Color bg;
  final Color bgGlow;
  final Color surface;
  final Color surface2;
  final Color surface3;
  final Color line;
  final Color lineStrong;
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color accent;
  final Color accentBright;
  final Color accentText;
  final Color accentInk;
  final Color accentSoft;
  final Color accentLine;
  final Color accentShadow;
  final Color badgeInk;
  final Color heroA;
  final Color heroB;
  final Color amber;
  final Color amberStrong;
  final Color amberBg;
  final Color amberLine;
  final Color amberInk;
  final Color amberDeep;
  final Color danger;
  final Color dangerText;
  final Color dangerBg;
  final Color dangerLine;
  final Color dangerInk;
  final Color blue;
  final Color blueText;
  final Color blueBg;
  final Color blueLine;
  final Color blueInkbtn;
  final Color track;
  final Color trackBlue;
  final Color ghostBg;
  final Color ghostBgActive;
  final Color fieldBg;
  final Color tabbarBg;
  final Color toastBg;
  final Color toastInk;
  final Color orbitBgCenter;
  final Color orbitBgEdge;
  final Color orbitPanel;
  final Color orbitChip;
  final Color orbitRing;
  final Color orbitRing2;
  final Color oiBorder;
  final Color rkBg;
  final Color rkInk;
  final Color tintAmber;
  final Color tintGreen;
  final Color tintBlue;
  final Color tintViolet;
  final Color tintSky;
  final Color pillProdBg;
  final Color pillProdInk;
  final Color pillNonBg;
  final Color pillNonInk;
  final Color pillUndBg;
  final Color pillUndInk;
  final Color deltaUpBg;
  final Color deltaUpInk;
  final Color deltaDownBg;
  final Color deltaDownInk;
  final Color bubbleMe;
  final Color toggleBg;
  final Color knobBg;
  final List<BoxShadow> cardShadow;
  final List<BoxShadow> popShadow;

  bool get isDark => brightness == Brightness.dark;
}

class AppTheme {
  // ── Legacy short-hands (kept so older widgets still compile) ─────────
  // New code should use AppTheme.paletteOf(context) instead.
  static const emerald = Color(0xFF2FBF71);
  static const emeraldSoft = Color(0xFF0F2417);
  static const amber = Color(0xFFF2B33D);
  static const amberSoft = Color(0xFF2A2113);
  static const sky = Color(0xFF38BDF8);
  static const skySoft = Color(0xFF0A1620);
  static const rose = Color(0xFFE2703A);
  static const roseSoft = Color(0xFF2A1713);

  static const _radius = 20.0;

  /// The mockup's dark theme (the default).
  static const darkPalette = AppPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF090D0A),
    bgGlow: Color(0x212FBF71),
    surface: Color(0xFF131A14),
    surface2: Color(0xFF0C110D),
    surface3: Color(0xFF1A231B),
    line: Color(0xFF223028),
    lineStrong: Color(0xFF2E4233),
    ink: Color(0xFFEDF4EE),
    ink2: Color(0xFFA3B8A4),
    ink3: Color(0xFF7E937F),
    accent: Color(0xFF2FBF71),
    accentBright: Color(0xFF3ECF7E),
    accentText: Color(0xFF3ECF7E),
    accentInk: Color(0xFF04150B),
    accentSoft: Color(0xFF0F2417),
    accentLine: Color(0xFF2C5C3D),
    accentShadow: Color(0x382FBF71),
    badgeInk: Color(0xFFB9E6C8),
    heroA: Color(0xFF17301F),
    heroB: Color(0xFF101A12),
    amber: Color(0xFFF2B33D),
    amberStrong: Color(0xFFF2B33D),
    amberBg: Color(0xFF2A2113),
    amberLine: Color(0xFF57431C),
    amberInk: Color(0xFFEADFC2),
    amberDeep: Color(0xFF57431C),
    danger: Color(0xFFE2703A),
    dangerText: Color(0xFFFF9D7A),
    dangerBg: Color(0xFF2A1713),
    dangerLine: Color(0xFF5C332A),
    dangerInk: Color(0xFFFFD9C9),
    blue: Color(0xFF38BDF8),
    blueText: Color(0xFF7CC4FF),
    blueBg: Color(0xFF0A1620),
    blueLine: Color(0xFF1E3A4A),
    blueInkbtn: Color(0xFF041A26),
    track: Color(0xFF223528),
    trackBlue: Color(0xFF1D2C33),
    ghostBg: Color(0x12FFFFFF),
    ghostBgActive: Color(0x26FFFFFF),
    fieldBg: Color(0xFF0A0F0B),
    tabbarBg: Color(0xF0090D0A),
    toastBg: Color(0xFFEAF3EC),
    toastInk: Color(0xFF0C120E),
    orbitBgCenter: Color(0xFF162A1B),
    orbitBgEdge: Color(0xFF0A0F0B),
    orbitPanel: Color(0xED050807),
    orbitChip: Color(0xD1050807),
    orbitRing: Color(0xFF2C4A34),
    orbitRing2: Color(0xFF1E3324),
    oiBorder: Color(0x38FFFFFF),
    rkBg: Color(0xFFEAF3EC),
    rkInk: Color(0xFF0C120E),
    tintAmber: Color(0xFF3A2C10),
    tintGreen: Color(0xFF123324),
    tintBlue: Color(0xFF0E2A3A),
    tintViolet: Color(0xFF2C1E3E),
    tintSky: Color(0xFF14273D),
    pillProdBg: Color(0xFF14532D),
    pillProdInk: Color(0xFF7DDBA3),
    pillNonBg: Color(0xFF4A2415),
    pillNonInk: Color(0xFFFF9D7A),
    pillUndBg: Color(0xFF3A2C10),
    pillUndInk: Color(0xFFF2B33D),
    deltaUpBg: Color(0xFF4A2415),
    deltaUpInk: Color(0xFFFF9D7A),
    deltaDownBg: Color(0xFF14532D),
    deltaDownInk: Color(0xFF7DDBA3),
    bubbleMe: Color(0xFF14532D),
    toggleBg: Color(0xFF1A231B),
    knobBg: Color(0xFF2A362C),
    cardShadow: [
      BoxShadow(
        color: Color(0x40000000),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x33000000),
        blurRadius: 28,
        offset: Offset(0, 10),
      ),
    ],
    popShadow: [
      BoxShadow(
        color: Color(0x73000000),
        blurRadius: 32,
        offset: Offset(0, 12),
      ),
    ],
  );

  /// The mockup's light theme.
  static const lightPalette = AppPalette(
    brightness: Brightness.light,
    bg: Color(0xFFF2F5EF),
    bgGlow: Color(0x1A1D9E57),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFEEF3EC),
    surface3: Color(0xFFE9F0E6),
    line: Color(0xFFDDE5DA),
    lineStrong: Color(0xFFC7D5C3),
    ink: Color(0xFF152219),
    ink2: Color(0xFF4C5F52),
    ink3: Color(0xFF66796A),
    accent: Color(0xFF1D9E57),
    accentBright: Color(0xFF1D9E57),
    accentText: Color(0xFF0E7A3F),
    accentInk: Color(0xFFFFFFFF),
    accentSoft: Color(0xFFE7F6EC),
    accentLine: Color(0xFFA9DCBC),
    accentShadow: Color(0x331D9E57),
    badgeInk: Color(0xFF0E7A3F),
    heroA: Color(0xFFE2F4E8),
    heroB: Color(0xFFF8FCF9),
    amber: Color(0xFFD99A16),
    amberStrong: Color(0xFFA96F06),
    amberBg: Color(0xFFFDF3DA),
    amberLine: Color(0xFFECD9A4),
    amberInk: Color(0xFF6D5310),
    amberDeep: Color(0xFFD9B45C),
    danger: Color(0xFFD95D27),
    dangerText: Color(0xFFC2501F),
    dangerBg: Color(0xFFFDEEE6),
    dangerLine: Color(0xFFF2C4AE),
    dangerInk: Color(0xFF7C2D12),
    blue: Color(0xFF0E9BD8),
    blueText: Color(0xFF0B6EA8),
    blueBg: Color(0xFFE9F5FD),
    blueLine: Color(0xFFBFE2F6),
    blueInkbtn: Color(0xFFFFFFFF),
    track: Color(0xFFDDE8DC),
    trackBlue: Color(0xFFD7E9F2),
    ghostBg: Color(0x0F152219),
    ghostBgActive: Color(0x1F152219),
    fieldBg: Color(0xFFF6F9F4),
    tabbarBg: Color(0xF0FFFFFF),
    toastBg: Color(0xFF152219),
    toastInk: Color(0xFFFFFFFF),
    orbitBgCenter: Color(0xFFE4F3E7),
    orbitBgEdge: Color(0xFFF4F8F2),
    orbitPanel: Color(0xF5FFFFFF),
    orbitChip: Color(0xE6FFFFFF),
    orbitRing: Color(0xFFB9D8C0),
    orbitRing2: Color(0xFFD3E6D6),
    oiBorder: Color(0x1A152219),
    rkBg: Color(0xFF152219),
    rkInk: Color(0xFFFFFFFF),
    tintAmber: Color(0xFFFBEECD),
    tintGreen: Color(0xFFE0F4E6),
    tintBlue: Color(0xFFE2F2FB),
    tintViolet: Color(0xFFEFE9FB),
    tintSky: Color(0xFFE4EFFC),
    pillProdBg: Color(0xFFDCF2E3),
    pillProdInk: Color(0xFF0E7A3F),
    pillNonBg: Color(0xFFFBE3D3),
    pillNonInk: Color(0xFFB34A17),
    pillUndBg: Color(0xFFF7EAD0),
    pillUndInk: Color(0xFF96690A),
    deltaUpBg: Color(0xFFFBE3D3),
    deltaUpInk: Color(0xFFB34A17),
    deltaDownBg: Color(0xFFDCF2E3),
    deltaDownInk: Color(0xFF0E7A3F),
    bubbleMe: Color(0xFFD9F1E1),
    toggleBg: Color(0xFFE7EEE4),
    knobBg: Color(0xFFFFFFFF),
    cardShadow: [
      BoxShadow(
        color: Color(0x0D172B1C),
        blurRadius: 2,
        offset: Offset(0, 1),
      ),
      BoxShadow(
        color: Color(0x12172B1C),
        blurRadius: 28,
        offset: Offset(0, 10),
      ),
    ],
    popShadow: [
      BoxShadow(
        color: Color(0x2E172B1C),
        blurRadius: 32,
        offset: Offset(0, 12),
      ),
    ],
  );

  /// The palette for the theme currently in use.
  static AppPalette paletteOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? darkPalette
          : lightPalette;

  static ThemeData light() => _build(lightPalette);
  static ThemeData dark() => _build(darkPalette);

  static ThemeData _build(AppPalette p) {
    final base = ThemeData(
      brightness: p.brightness,
      useMaterial3: true,
      fontFamily: 'Manrope',
    );
    return base.copyWith(
      colorScheme: ColorScheme.fromSeed(
        seedColor: p.accent,
        brightness: p.brightness,
        primary: p.accent,
        secondary: p.blue,
        tertiary: p.amber,
        surface: p.surface,
      ),
      scaffoldBackgroundColor: p.bg,
      cardColor: p.surface,
      textTheme: _textTheme(p),
      appBarTheme: AppBarTheme(
        backgroundColor: p.bg,
        foregroundColor: p.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Manrope',
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: p.ink,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_radius),
          side: BorderSide(color: p.line),
        ),
      ),
      // Buttons are built by hand (GlassButton / GhostButton in
      // widgets/glass.dart) so the app matches the mockup's .btn exactly:
      // 13px radius, 13.5px, weight 700, 42px min height, scale 0.98.
      // These themes only cover the few stock buttons left (dialogs).
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: p.accentInk,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(13),
          ),
          side: BorderSide(color: p.lineStrong),
          textStyle: const TextStyle(
            fontFamily: 'Manrope',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: p.accentText),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.fieldBg,
        hintStyle: TextStyle(color: p.ink3),
        labelStyle: TextStyle(color: p.ink2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.lineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.accent, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.line),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.accentInk
              : p.ink3,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.accent
              : p.track,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.amber,
        inactiveTrackColor: p.track,
        thumbColor: p.amber,
        overlayColor: p.amber.withValues(alpha: 0.15),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.surface2,
        labelStyle: TextStyle(color: p.ink2, fontSize: 12),
        side: BorderSide(color: p.line),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: p.toastBg,
        contentTextStyle: TextStyle(
          fontFamily: 'Manrope',
          color: p.toastInk,
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
    );
  }

  static TextTheme _textTheme(AppPalette p) {
    TextStyle base({
      double size = 14,
      FontWeight weight = FontWeight.w400,
      Color? color,
      double? letterSpacing,
      double? height,
    }) =>
        TextStyle(
          fontFamily: 'Manrope',
          fontSize: size,
          fontWeight: weight,
          color: color ?? p.ink,
          letterSpacing: letterSpacing,
          height: height,
        );
    return TextTheme(
      headlineMedium: base(size: 23, weight: FontWeight.w800,
          letterSpacing: -0.5),
      titleLarge: base(size: 20, weight: FontWeight.w700),
      titleMedium: base(size: 15.5, weight: FontWeight.w800),
      titleSmall: base(size: 14, weight: FontWeight.w700),
      bodyLarge: base(size: 15),
      bodyMedium: base(size: 14),
      bodySmall: base(size: 12.5, color: p.ink2),
      labelLarge: base(size: 13.5, weight: FontWeight.w700),
      labelMedium: base(size: 12, weight: FontWeight.w700),
      labelSmall: base(size: 11.5, weight: FontWeight.w800, color: p.ink3),
    );
  }

  /// Mono text (IBM Plex Mono) — numbers, XP, times, small labels.
  static TextStyle mono(
    BuildContext context, {
    double size = 12.5,
    FontWeight weight = FontWeight.w600,
    Color? color,
  }) {
    final p = paletteOf(context);
    return TextStyle(
      fontFamily: 'IBMPlexMono',
      fontSize: size,
      fontWeight: weight,
      color: color ?? p.ink2,
    );
  }

  /// Soft shadow used under cards for the "lifted" premium feel.
  static List<BoxShadow> cardShadow(BuildContext context) =>
      paletteOf(context).cardShadow;

  /// Bigger shadow for popovers, the orbit detail card and the toast.
  static List<BoxShadow> popShadow(BuildContext context) =>
      paletteOf(context).popShadow;

  /// The page background: soft green glow at the top over the base colour,
  /// exactly like the mockup's --bg-glow.
  static BoxDecoration pageBackground(BuildContext context) {
    final p = paletteOf(context);
    return BoxDecoration(
      color: p.bg,
      gradient: RadialGradient(
        center: const Alignment(0, -1.4),
        radius: 1.3,
        colors: [p.bgGlow, p.bg.withValues(alpha: 0)],
        stops: const [0.0, 0.62],
      ),
    );
  }
}
