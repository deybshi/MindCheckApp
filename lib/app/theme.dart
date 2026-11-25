part of '../main.dart';

// ─────────────────────────────────────────────────────────────────────────────
// DESIGN TOKENS (MindCheck Wellness App Stitch Design System)
// ─────────────────────────────────────────────────────────────────────────────

class C {
  // Primary Forest Greens
  static const primary = Color(0xFF1B4332);
  static const primaryContainer = Color(0xFF245540);
  static const onPrimary = Color(0xFFFFFFFF);
  static const onPrimaryContainer = Color(0xFFEFFEF6);
  static const primaryFixed = Color(0xFFC1ECD4);
  static const primaryFixedDim = Color(0xFFA5D0B9);

  // Secondary Teals & Muted Greens
  static const secondary = Color(0xFF256956);
  static const secondaryContainer = Color(0xFFA9EED4);
  static const onSecondary = Color(0xFFFFFFFF);
  static const onSecondaryContainer = Color(0xFF183E33);
  static const secondaryFixed = Color(0xFFACF0D7);
  static const secondaryFixedDim = Color(0xFF91D4BC);

  // Tertiary
  static const tertiary = Color(0xFF042C1F);
  static const tertiaryContainer = Color(0xFF1E4234);
  static const onTertiary = Color(0xFFFFFFFF);
  static const onTertiaryContainer = Color(0xFF88AE9C);

  // Surfaces & Backgrounds (Eye-soothing warm botanical pale tints)
  static const background = Color(0xFFF7F9F8);
  static const surface = Color(0xFFFBFBFB);
  static const surfaceBright = Color(0xFFFBFBFB);
  static const surfaceDim = Color(0xFFE8ECEA);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF2F5F3);
  static const surfaceContainer = Color(0xFFE8EEE9);
  static const surfaceContainerHigh = Color(0xFFDFE5E0);
  static const surfaceContainerHighest = Color(0xFFD6DED8);
  static const surfaceVariant = Color(0xFFE2E8E5);

  // Ink / Text
  static const onSurface = Color(0xFF14221B);
  static const onSurfaceVariant = Color(0xFF3C4F46);
  static const onBackground = Color(0xFF14221B);
  static const inverseSurface = Color(0xFF28332D);
  static const inverseOnSurface = Color(0xFFE7F4EC);

  // Outlines & Borders
  static const outline = Color(0xFF708278);
  static const outlineVariant = Color(0xFFE2E7E4);

  // Status & Accents
  static const error = Color(0xFFBA1A1A);
  static const errorContainer = Color(0xFFFFDAD6);
  static const onError = Color(0xFFFFFFFF);
  static const onErrorContainer = Color(0xFF93000A);
  static const amber = Color(0xFFF59E0B);
  static const white = Color(0xFFFFFFFF);
}

extension ColorOpacity on Color {
  Color o(double v) => withAlpha((v * 255).round());
}

const double rSm = 8.0;
const double rMd = 12.0;
const double rLg = 16.0;
const double rXl = 20.0;
const double r2Xl = 24.0;
const double rFull = 999.0;

final List<BoxShadow> cardShadow = [
  BoxShadow(
    color: const Color(0xFF14221B).withAlpha(10), // ~4% opacity
    blurRadius: 18,
    spreadRadius: -2,
    offset: const Offset(0, 4),
  ),
];

final List<BoxShadow> floatingNavShadow = [
  BoxShadow(
    color: const Color(0xFF14221B).withAlpha(22), // ~9% opacity
    blurRadius: 30,
    spreadRadius: -4,
    offset: const Offset(0, 10),
  ),
  BoxShadow(
    color: const Color(0xFF14221B).withAlpha(10),
    blurRadius: 8,
    offset: const Offset(0, 2),
  ),
];

class T {
  // Newsreader (Editorial Serif) for prominent headings
  static TextStyle display([Color c = C.onSurface]) =>
      GoogleFonts.newsreader(
        fontSize: 34,
        height: 42 / 34,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.68,
        color: c,
      );

  static TextStyle newsreaderTitle([Color c = C.onSurface, double size = 26]) =>
      GoogleFonts.newsreader(
        fontSize: size,
        height: 1.25,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        color: c,
      );

  // Plus Jakarta Sans for UI elements & body copy
  static TextStyle h1([Color c = C.onSurface]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 26,
        height: 34 / 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: c,
      );

  static TextStyle h2([Color c = C.onSurface]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 20,
        height: 28 / 20,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: c,
      );

  static TextStyle h3([Color c = C.onSurface]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 17,
        height: 24 / 17,
        fontWeight: FontWeight.w600,
        color: c,
      );

  static TextStyle body([Color c = C.onSurface]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        color: c,
      );

  static TextStyle bodySm([Color c = C.onSurfaceVariant]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 19 / 13,
        fontWeight: FontWeight.w400,
        color: c,
      );

  static TextStyle labelLg([Color c = C.onSurface]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: c,
      );

  static TextStyle labelMd([Color c = C.onSurface]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: c,
      );

  static TextStyle labelSm([Color c = C.onSurfaceVariant]) =>
      GoogleFonts.plusJakartaSans(
        fontSize: 11,
        height: 15 / 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.35,
        color: c,
      );
}
