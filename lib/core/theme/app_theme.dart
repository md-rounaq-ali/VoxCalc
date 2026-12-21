import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Market-ready multi-theme visual token system for VoxCalc.
/// Provides Obsidian Pro (default dark), Velvet (midnight rose), and Daylight (clean light).
class AppTheme {
  static String currentTheme = "dark_fusion";

  static String _resolveTheme(dynamic themeNameOrMode) {
    if (themeNameOrMode is String &&
        (themeNameOrMode == "dark_fusion" ||
            themeNameOrMode == "cyberpunk" ||
            themeNameOrMode == "light_aurora")) {
      return themeNameOrMode;
    }
    if (themeNameOrMode is ThemeMode) {
      if (themeNameOrMode == ThemeMode.light) return "light_aurora";
      if (themeNameOrMode == ThemeMode.system) return "cyberpunk";
    }
    return currentTheme;
  }

  static bool isLight(dynamic themeNameOrMode) {
    return _resolveTheme(themeNameOrMode) == "light_aurora";
  }

  /// Human-readable display label for each theme ID.
  static String getThemeDisplayName(String themeId) {
    switch (themeId) {
      case "light_aurora":
        return "Daylight";
      case "cyberpunk":
        return "Velvet";
      default:
        return "Obsidian";
    }
  }

  // ==========================================
  // Custom Color Token Getters
  // ==========================================

  /// Clean, restrained native-grade background gradients
  static List<Color> getBgGradient(dynamic themeNameOrMode) {
    switch (_resolveTheme(themeNameOrMode)) {
      case "light_aurora":
        return const [
          Color(0xFFF3F5F9),
          Color(0xFFECEFF5),
          Color(0xFFE7ECF4),
        ];
      case "cyberpunk":
        return const [
          Color(0xFF0D0912),
          Color(0xFF150F1E),
          Color(0xFF0F0B16),
        ];
      default: // dark_fusion -> Obsidian Pro
        return const [
          Color(0xFF090B10),
          Color(0xFF0F1219),
          Color(0xFF0B0D14),
        ];
    }
  }

  /// Subtle ambient glow color layered behind top corner
  static Color getAmbientGlow(dynamic themeNameOrMode) {
    switch (_resolveTheme(themeNameOrMode)) {
      case "light_aurora":
        return const Color(0xFF2563EB).withValues(alpha: 0.045);
      case "cyberpunk":
        return const Color(0xFFF43F5E).withValues(alpha: 0.075);
      default:
        return const Color(0xFF38BDF8).withValues(alpha: 0.06);
    }
  }

  /// Primary accent color
  static Color getAccentColor(dynamic themeNameOrMode) {
    switch (_resolveTheme(themeNameOrMode)) {
      case "light_aurora":
        return const Color(0xFF2563EB); // Royal sapphire
      case "cyberpunk":
        return const Color(0xFFF43F5E); // Refined rose
      default:
        return const Color(0xFF38BDF8); // Crisp sky blue
    }
  }

  /// Secondary accent color
  static Color getSecondaryAccent(dynamic themeNameOrMode) {
    switch (_resolveTheme(themeNameOrMode)) {
      case "light_aurora":
        return const Color(0xFF0284C7); // Ocean blue
      case "cyberpunk":
        return const Color(0xFF34D399); // Clean emerald
      default:
        return const Color(0xFF818CF8); // Soft indigo
    }
  }

  /// Status semantic colors
  static Color getDangerColor(dynamic themeNameOrMode) {
    return isLight(themeNameOrMode)
        ? const Color(0xFFDC2626)
        : const Color(0xFFFB7185);
  }

  static Color getSuccessColor(dynamic themeNameOrMode) {
    return isLight(themeNameOrMode)
        ? const Color(0xFF059669)
        : const Color(0xFF34D399);
  }

  static Color getWarningColor(dynamic themeNameOrMode) {
    return isLight(themeNameOrMode)
        ? const Color(0xFFD97706)
        : const Color(0xFFFBBF24);
  }

  /// Elevated card surface fill
  static Color getSurfaceColor(dynamic themeNameOrMode, {double alpha = 1.0}) {
    final resolved = _resolveTheme(themeNameOrMode);
    if (resolved == "light_aurora") {
      return Colors.white.withValues(alpha: 0.94 * alpha);
    } else if (resolved == "cyberpunk") {
      return const Color(0xFF1D1627).withValues(alpha: 0.88 * alpha);
    } else {
      return const Color(0xFF151923).withValues(alpha: 0.92 * alpha);
    }
  }

  /// Opaque elevated surface for dialogs, dropdowns, and bottom sheets
  static Color getElevatedSurfaceColor(dynamic themeNameOrMode) {
    switch (_resolveTheme(themeNameOrMode)) {
      case "light_aurora":
        return const Color(0xFFFFFFFF);
      case "cyberpunk":
        return const Color(0xFF1C1426);
      default:
        return const Color(0xFF151A25);
    }
  }

  /// Tactile calculator key fill color
  static Color getKeyColor(
    dynamic themeNameOrMode, {
    bool isOperator = false,
    bool isAction = false,
  }) {
    final resolved = _resolveTheme(themeNameOrMode);
    if (isAction) {
      return getAccentColor(resolved);
    }
    if (isOperator) {
      if (resolved == "light_aurora") {
        return const Color(0xFFE5ECF6);
      } else if (resolved == "cyberpunk") {
        return const Color(0xFF281E37);
      } else {
        return const Color(0xFF1D2433);
      }
    }

    if (resolved == "light_aurora") {
      return const Color(0xFFFFFFFF);
    } else if (resolved == "cyberpunk") {
      return const Color(0xFF1A1424);
    } else {
      return const Color(0xFF141822);
    }
  }

  /// Primary text color
  static Color getTextColor(dynamic themeNameOrMode, {bool isAccent = false}) {
    final resolved = _resolveTheme(themeNameOrMode);
    if (isAccent) return getOnAccentColor(getAccentColor(resolved));

    switch (resolved) {
      case "light_aurora":
        return const Color(0xFF0F172A);
      case "cyberpunk":
        return const Color(0xFFF8FAFC);
      default:
        return const Color(0xFFF8FAFC);
    }
  }

  /// Secondary / muted text color
  static Color getSubtleTextColor(
    dynamic themeNameOrMode, {
    double alpha = 0.62,
  }) {
    return getTextColor(themeNameOrMode).withValues(alpha: alpha);
  }

  /// Hairline divider color legible across all themes
  static Color getDividerColor(dynamic themeNameOrMode) {
    return isLight(themeNameOrMode)
        ? const Color(0xFF0F172A).withValues(alpha: 0.08)
        : Colors.white.withValues(alpha: 0.075);
  }

  /// Computes readable dark/light text color over any solid accent fill
  static Color getOnAccentColor(Color background) {
    return ThemeData.estimateBrightnessForColor(background) == Brightness.dark
        ? Colors.white
        : const Color(0xFF060913);
  }

  /// Refined hairline border
  static BorderSide getBorderSide(
    dynamic themeNameOrMode, {
    bool active = false,
    double width = 1.0,
  }) {
    final resolved = _resolveTheme(themeNameOrMode);
    if (active) {
      return BorderSide(
        color: getAccentColor(resolved).withValues(alpha: isLight(resolved) ? 0.50 : 0.42),
        width: width,
      );
    }
    if (resolved == "light_aurora") {
      return BorderSide(
        color: const Color(0xFF0F172A).withValues(alpha: 0.07),
        width: width,
      );
    } else if (resolved == "cyberpunk") {
      return BorderSide(
        color: Colors.white.withValues(alpha: 0.08),
        width: width,
      );
    } else {
      return BorderSide(
        color: Colors.white.withValues(alpha: 0.07),
        width: width,
      );
    }
  }

  /// Status bar / navigation bar icon styling matching theme brightness
  static SystemUiOverlayStyle getSystemOverlayStyle(dynamic themeNameOrMode) {
    final light = isLight(themeNameOrMode);
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: light ? Brightness.dark : Brightness.light,
      statusBarBrightness: light ? Brightness.light : Brightness.dark,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: light ? Brightness.dark : Brightness.light,
    );
  }

  // ==========================================
  // Flutter ThemeData Generator
  // ==========================================

  static ThemeData getThemeData(dynamic themeNameOrMode) {
    final String resolvedTheme = _resolveTheme(themeNameOrMode);
    final bool light = resolvedTheme == "light_aurora";
    final accent = getAccentColor(resolvedTheme);
    final secondary = getSecondaryAccent(resolvedTheme);
    final elevated = getElevatedSurfaceColor(resolvedTheme);

    return ThemeData(
      useMaterial3: true,
      brightness: light ? Brightness.light : Brightness.dark,
      primaryColor: accent,
      scaffoldBackgroundColor: Colors.transparent,
      cardColor: getSurfaceColor(resolvedTheme),
      dividerColor: getDividerColor(resolvedTheme),
      splashColor: accent.withValues(alpha: 0.10),
      highlightColor: accent.withValues(alpha: 0.05),
      colorScheme: ColorScheme.fromSeed(
        seedColor: accent,
        brightness: light ? Brightness.light : Brightness.dark,
        primary: accent,
        secondary: secondary,
        surface: elevated,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        elevation: 6,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: elevated,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
    );
  }
}
