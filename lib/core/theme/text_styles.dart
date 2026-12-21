import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_theme.dart';

/// Refined typographic system for VoxCalc.
/// Pairs Plus Jakarta Sans for clean UI chrome with JetBrains Mono for crisp tabular math.
class AppTextStyles {
  /// Monospace tabular display style for calculations and live readouts
  static TextStyle displayStyle(
    dynamic themeOrMode, {
    double fontSize = 36,
    FontWeight fontWeight = FontWeight.w700,
    bool glow = false,
    Color? customColor,
  }) {
    final baseColor = customColor ?? AppTheme.getTextColor(themeOrMode);
    final shadowColor = customColor ?? AppTheme.getAccentColor(themeOrMode);
    final light = AppTheme.isLight(themeOrMode);

    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: baseColor,
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
      shadows: glow && !light
          ? [
              Shadow(
                color: shadowColor.withValues(alpha: 0.18),
                blurRadius: 8,
              ),
            ]
          : null,
    );
  }

  /// Modern geometric sans-serif for screen headers and titles
  static TextStyle headerStyle(
    dynamic themeOrMode, {
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    bool glow = false,
    Color? customColor,
    double letterSpacing = 0.4,
  }) {
    final baseColor = customColor ?? AppTheme.getTextColor(themeOrMode);
    final shadowColor = customColor ?? AppTheme.getAccentColor(themeOrMode);
    final light = AppTheme.isLight(themeOrMode);

    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: baseColor,
      shadows: glow && !light
          ? [
              Shadow(
                color: shadowColor.withValues(alpha: 0.28),
                blurRadius: 8,
              ),
            ]
          : null,
    );
  }

  /// Body text for descriptions, list tiles, and action labels
  static TextStyle bodyStyle(
    dynamic themeOrMode, {
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.normal,
    Color? customColor,
    double? height,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: customColor ?? AppTheme.getTextColor(themeOrMode),
      height: height,
    );
  }

  /// Uppercase micro-label style for section headers and badges
  static TextStyle labelStyle(
    dynamic themeOrMode, {
    double fontSize = 10.5,
    FontWeight fontWeight = FontWeight.w700,
    Color? customColor,
    double letterSpacing = 1.2,
  }) {
    return GoogleFonts.plusJakartaSans(
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: customColor ?? AppTheme.getAccentColor(themeOrMode),
    );
  }

  /// Monospace style for formulas, derivations, and variable matrices
  static TextStyle monoStyle(
    dynamic themeOrMode, {
    double fontSize = 14,
    FontWeight fontWeight = FontWeight.w500,
    Color? customColor,
    double? height,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: customColor ?? AppTheme.getTextColor(themeOrMode),
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
