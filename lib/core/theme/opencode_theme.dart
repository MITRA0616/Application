import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Apple Design System Palette & Typography
/// Specification Source: DESIGN-opencode.ai.md
class OpenCodeColors {
  // Brand & Interactive Accent
  static const Color primary = Color(0xFF0066CC); // Apple Action Blue
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryFocus = Color(0xFF0071E3);
  static const Color primaryOnDark = Color(0xFF2997FF); // Sky Link Blue

  // Text
  static const Color ink = Color(0xFF1D1D1F); // Near-Black Ink
  static const Color body = Color(0xFF1D1D1F);
  static const Color bodyMuted = Color(0xFF86868B);
  static const Color mute = Color(0xFF86868B);
  static const Color stone = Color(0xFF6E6E73);
  static const Color ash = Color(0xFFA1A1A6);
  static const Color disabled = Color(0xFF7A7A7A);

  // Surfaces & Backgrounds
  static const Color canvas = Color(0xFFFFFFFF); // Pure White dominant canvas
  static const Color canvasParchment = Color(0xFFF5F5F7); // Apple Parchment off-white
  static const Color surfaceSoft = Color(0xFFF5F5F7);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfacePearl = Color(0xFFFAFAFC);
  static const Color surfaceDark = Color(0xFF1D1D1F);
  static const Color surfaceDarkTile1 = Color(0xFF272729); // Primary dark tile
  static const Color surfaceDarkTile2 = Color(0xFF2A2A2C); // Elevated dark tile
  static const Color surfaceDarkTile3 = Color(0xFF252527);
  static const Color surfaceDarkElevated = Color(0xFF272729);
  static const Color surfaceBlack = Color(0xFF000000);
  static const Color surfaceChipTranslucent = Color(0xA3D2D2D7); // rgba(210, 210, 215, 0.64)

  // Hairlines & Dividers
  static const Color hairline = Color(0x14000000); // 1px rgba(0, 0, 0, 0.08)
  static const Color hairlineStrong = Color(0x28000000); // rgba(0, 0, 0, 0.16)
  static const Color hairlineDark = Color(0x24FFFFFF); // rgba(255, 255, 255, 0.14)
  static const Color dividerSoft = Color(0x0A000000); // rgba(0, 0, 0, 0.04)

  // Dark Mode Text
  static const Color onDark = Color(0xFFFFFFFF);
  static const Color onDarkMute = Color(0xFFA1A1A6);

  // Semantic
  static const Color accent = Color(0xFF0066CC);
  static const Color danger = Color(0xFFFF3B30);
  static const Color warning = Color(0xFFFF9F0A);
  static const Color success = Color(0xFF34C759);
}

class OpenCodeSpacing {
  static const double xxs = 4.0;
  static const double xs = 8.0;
  static const double sm = 12.0;
  static const double md = 17.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
  static const double section = 80.0;
}

class OpenCodeTheme {
  // Apple Radius Scale
  static const double roundedPill = 9999.0; // Capsule pill CTAs and search
  static const double roundedFull = 9999.0;
  static const double roundedLg = 18.0; // Utility cards and modal dialogs
  static const double roundedMd = 12.0; // Chat bubbles and containers
  static const double roundedSm = 8.0; // Utility buttons and badges
  static const double roundedXs = 5.0; // Small chips
  static const double roundedNone = 0.0;

  // Primary font family: Inter (SF Pro equivalent)
  static String get fontFamily => GoogleFonts.inter().fontFamily!;

  // ── Apple Typography Ladder ─────────────────────
  static TextStyle get heroDisplay => GoogleFonts.inter(
        fontSize: 40,
        fontWeight: FontWeight.w600,
        height: 1.07,
        letterSpacing: -0.5,
        color: OpenCodeColors.ink,
      );

  static TextStyle get displayLg => GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        height: 1.10,
        letterSpacing: -0.4,
        color: OpenCodeColors.ink,
      );

  static TextStyle get displayMd => GoogleFonts.inter(
        fontSize: 26,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: -0.374,
        color: OpenCodeColors.ink,
      );

  static TextStyle get lead => GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w400,
        height: 1.25,
        letterSpacing: 0.196,
        color: OpenCodeColors.mute,
      );

  static TextStyle get tagline => GoogleFonts.inter(
        fontSize: 19,
        fontWeight: FontWeight.w600,
        height: 1.2,
        letterSpacing: 0.231,
        color: OpenCodeColors.ink,
      );

  static TextStyle get bodyStrong => GoogleFonts.inter(
        fontSize: 16.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.374,
        color: OpenCodeColors.ink,
      );

  static TextStyle get body => GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: -0.2,
        color: OpenCodeColors.ink,
      );

  static TextStyle get caption => GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        height: 1.35,
        letterSpacing: -0.224,
        color: OpenCodeColors.mute,
      );

  static TextStyle get captionStrong => GoogleFonts.inter(
        fontSize: 13.5,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: -0.224,
        color: OpenCodeColors.ink,
      );

  static TextStyle get buttonPill => GoogleFonts.inter(
        fontSize: 15.5,
        fontWeight: FontWeight.w500,
        height: 1.1,
        color: OpenCodeColors.onPrimary,
      );

  // Backward-compatible alias styles
  static TextStyle get displayXl => displayLg;
  static TextStyle get headingMd => tagline;
  static TextStyle get bodyMd => body;
  static TextStyle get bodyTight => bodyStrong;
  static TextStyle get linkMd => GoogleFonts.inter(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: OpenCodeColors.primary,
      );
  static TextStyle get buttonMd => buttonPill;
  static TextStyle get captionMd => caption;

  // ── Light Theme ─────────────────────────────────
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: OpenCodeColors.canvas,
      primaryColor: OpenCodeColors.primary,
      fontFamily: fontFamily,
      colorScheme: const ColorScheme.light(
        primary: OpenCodeColors.primary,
        onPrimary: OpenCodeColors.onPrimary,
        surface: OpenCodeColors.canvas,
        onSurface: OpenCodeColors.ink,
        surfaceContainerHighest: OpenCodeColors.canvasParchment,
        error: OpenCodeColors.danger,
      ),
      textTheme: GoogleFonts.interTextTheme().copyWith(
        displayLarge: heroDisplay,
        displayMedium: displayLg,
        titleLarge: tagline,
        titleMedium: bodyStrong,
        bodyLarge: bodyStrong,
        bodyMedium: body,
        bodySmall: caption,
        labelLarge: buttonPill,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: OpenCodeColors.canvas,
        foregroundColor: OpenCodeColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        shape: const Border(
          bottom: BorderSide(color: OpenCodeColors.hairline, width: 0.8),
        ),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: OpenCodeColors.ink,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OpenCodeColors.canvasParchment,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.inter(
          fontSize: 15,
          color: OpenCodeColors.mute,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          borderSide: const BorderSide(color: OpenCodeColors.primary, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: OpenCodeColors.primary,
          foregroundColor: OpenCodeColors.onPrimary,
          textStyle: buttonPill,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(roundedPill),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: OpenCodeColors.primary,
          textStyle: buttonPill.copyWith(color: OpenCodeColors.primary),
          side: const BorderSide(color: OpenCodeColors.primary, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(roundedPill),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: OpenCodeColors.canvas,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          side: const BorderSide(color: OpenCodeColors.hairline, width: 1.0),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: OpenCodeColors.hairline,
        thickness: 0.8,
        space: 1.0,
      ),
    );
  }

  // ── Dark Theme ──────────────────────────────────
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: OpenCodeColors.surfaceDark,
      primaryColor: OpenCodeColors.primaryOnDark,
      fontFamily: fontFamily,
      colorScheme: const ColorScheme.dark(
        primary: OpenCodeColors.primaryOnDark,
        onPrimary: OpenCodeColors.surfaceDark,
        surface: OpenCodeColors.surfaceDarkTile1,
        onSurface: OpenCodeColors.onDark,
        surfaceContainerHighest: OpenCodeColors.surfaceDarkTile2,
        error: OpenCodeColors.danger,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: heroDisplay.copyWith(color: OpenCodeColors.onDark),
        displayMedium: displayLg.copyWith(color: OpenCodeColors.onDark),
        titleLarge: tagline.copyWith(color: OpenCodeColors.onDark),
        titleMedium: bodyStrong.copyWith(color: OpenCodeColors.onDark),
        bodyLarge: bodyStrong.copyWith(color: OpenCodeColors.onDark),
        bodyMedium: body.copyWith(color: OpenCodeColors.onDark),
        bodySmall: caption.copyWith(color: OpenCodeColors.onDarkMute),
        labelLarge: buttonPill.copyWith(color: OpenCodeColors.onDark),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: OpenCodeColors.surfaceDark,
        foregroundColor: OpenCodeColors.onDark,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: true,
        shape: const Border(
          bottom: BorderSide(color: OpenCodeColors.hairlineDark, width: 0.8),
        ),
        titleTextStyle: GoogleFonts.inter(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
          color: OpenCodeColors.onDark,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: OpenCodeColors.surfaceDarkTile2,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: GoogleFonts.inter(
          fontSize: 15,
          color: OpenCodeColors.onDarkMute,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          borderSide: const BorderSide(color: OpenCodeColors.primaryOnDark, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: OpenCodeColors.primaryOnDark,
          foregroundColor: OpenCodeColors.surfaceBlack,
          textStyle: buttonPill.copyWith(
            color: OpenCodeColors.surfaceBlack,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(roundedPill),
          ),
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.transparent,
          foregroundColor: OpenCodeColors.primaryOnDark,
          textStyle: buttonPill.copyWith(color: OpenCodeColors.primaryOnDark),
          side: const BorderSide(color: OpenCodeColors.primaryOnDark, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 13),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(roundedPill),
          ),
        ),
      ),
      cardTheme: CardThemeData(
        color: OpenCodeColors.surfaceDarkTile1,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(roundedLg),
          side: const BorderSide(color: OpenCodeColors.hairlineDark, width: 1.0),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: OpenCodeColors.hairlineDark,
        thickness: 0.8,
        space: 1.0,
      ),
    );
  }
}
