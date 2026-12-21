import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../converter/presentation/screens/converter_screen.dart';
import '../../../formulas/presentation/screens/formula_catalog_screen.dart';
import '../../../grapher/presentation/screens/grapher_screen.dart';
import '../../../lens/presentation/screens/camera_lens_screen.dart';
import '../../../solver/presentation/screens/solver_screen.dart';
import '../../../stats/presentation/screens/stats_dashboard.dart';
import '../providers/calc_provider.dart';
import '../widgets/custom_scaffold.dart';
import '../widgets/handwriting_panel.dart';
import '../widgets/history_panel.dart';
import '../widgets/manual_panel.dart';
import '../widgets/settings_panel.dart';
import '../widgets/voice_panel.dart';

/// Main application shell housing the frosted floating navigation bar and tools drawer.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _getTabTitle(int index) {
    switch (index) {
      case 0:
        return "VOXCALC";
      case 1:
        return "VOICE AI";
      case 2:
        return "2D GRAPHER";
      case 3:
        return "HISTORY";
      default:
        return "VOXCALC";
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);

    return CustomScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) {
            return IconButton(
              icon: Icon(Icons.grid_view_rounded, color: accent),
              tooltip: "Open Tools Menu",
              onPressed: () {
                HapticHelper.triggerLightImpact();
                Scaffold.of(context).openDrawer();
              },
            );
          },
        ),
        title: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            _getTabTitle(provider.currentTab),
            style: AppTextStyles.headerStyle(
              themeName,
              fontSize: 15,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
            ),
          ),
        ),
        actions: [
          // Handwriting Canvas shortcut
          if (provider.currentTab == 0)
            IconButton(
              icon: Icon(Icons.gesture_rounded, color: accent),
              tooltip: "Handwriting Canvas",
              onPressed: () {
                HapticHelper.triggerMediumImpact();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const HandwritingScreen(),
                  ),
                );
              },
            ),
          // Smart Camera OCR Scanner trigger
          IconButton(
            icon: Icon(Icons.center_focus_strong_rounded, color: accent),
            tooltip: "Smart Camera OCR Lens",
            onPressed: () {
              HapticHelper.triggerMediumImpact();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const CameraLensScreen(),
                ),
              );
            },
          ),
          // Scientific Panel Toggle
          if (provider.currentTab == 0)
            IconButton(
              icon: Icon(
                provider.showScientific
                    ? Icons.science_rounded
                    : Icons.science_outlined,
                color: provider.showScientific
                    ? accent
                    : AppTheme.getSubtleTextColor(themeName, alpha: 0.72),
              ),
              tooltip: provider.showScientific
                  ? "Hide Scientific Keys"
                  : "Show Scientific Keys",
              onPressed: provider.toggleScientific,
            ),
        ],
      ),
      drawer: _buildWizardsDrawer(context, provider, themeName, accent),
      body: IndexedStack(
        index: provider.currentTab,
        children: const [
          ManualPanel(),
          VoicePanel(),
          GrapherScreen(),
          HistoryPanel(),
        ],
      ),
      bottomNavigationBar: _buildFloatingNavBar(context, provider, themeName, accent),
    );
  }

  /// Glassmorphic navigation drawer housing the complete VoxCalc tools suite.
  Widget _buildWizardsDrawer(
    BuildContext context,
    CalcProvider provider,
    String themeName,
    Color accent,
  ) {
    final bgGradients = AppTheme.getBgGradient(themeName);
    final light = AppTheme.isLight(themeName);

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 16,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: bgGradients,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border(
            right: AppTheme.getBorderSide(themeName),
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Branded Header
              Container(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppTheme.getDividerColor(themeName))),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: accent.withValues(alpha: 0.35),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.2),
                            blurRadius: 14,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(13),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Icon(Icons.calculate_rounded, color: accent, size: 28),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "VOXCALC",
                            style: AppTextStyles.headerStyle(
                              themeName,
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Smart Mathematical Suite",
                            style: AppTextStyles.bodyStyle(
                              themeName,
                              fontSize: 11.5,
                              customColor: AppTheme.getSubtleTextColor(themeName),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Section Label
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Text(
                  "MATHEMATICAL TOOLS",
                  style: AppTextStyles.labelStyle(
                    themeName,
                    fontSize: 10,
                    customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                  ),
                ),
              ),

              // Menu List
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  children: [
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.gesture_rounded,
                      title: "Handwriting Canvas",
                      subtitle: "Sketch and solve equations",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const HandwritingScreen()),
                        );
                      },
                    ),
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.center_focus_strong_rounded,
                      title: "Smart OCR Scanner",
                      subtitle: "Scan math with camera",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const CameraLensScreen()),
                        );
                      },
                    ),
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.functions_rounded,
                      title: "Formula Reference",
                      subtitle: "30+ searchable formulas",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FormulaCatalogScreen()),
                        );
                      },
                    ),
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.square_foot_rounded,
                      title: "Equation Solver",
                      subtitle: "Quadratic, linear & matrix",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SolverScreen()),
                        );
                      },
                    ),
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.sync_alt_rounded,
                      title: "Unit & Currency Converter",
                      subtitle: "5 unit types & 156 currencies",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ConverterScreen()),
                        );
                      },
                    ),
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.insights_rounded,
                      title: "Analytics & Variables",
                      subtitle: "Streaks, stats & memory",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const StatsDashboard()),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                      child: Divider(color: AppTheme.getDividerColor(themeName), height: 1),
                    ),
                    _buildDrawerTile(
                      themeName: themeName,
                      icon: Icons.tune_rounded,
                      title: "System Settings",
                      subtitle: "Themes, voice & haptics",
                      accent: accent,
                      onTap: () {
                        Navigator.pop(context);
                        showDialog(
                          context: context,
                          builder: (_) => const Dialog(
                            backgroundColor: Colors.transparent,
                            insetPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                            child: SettingsPanel(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              // Footer
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: AppTheme.getDividerColor(themeName))),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "VOXCALC v1.1.0",
                      style: AppTextStyles.labelStyle(
                        themeName,
                        fontSize: 10,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.5),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: light
                            ? accent.withValues(alpha: 0.1)
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        AppTheme.getThemeDisplayName(provider.activeTheme).toUpperCase(),
                        style: AppTextStyles.labelStyle(
                          themeName,
                          fontSize: 8.5,
                          customColor: accent,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerTile({
    required String themeName,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final light = AppTheme.isLight(themeName);
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        color: light
            ? Colors.white.withValues(alpha: 0.55)
            : Colors.white.withValues(alpha: 0.03),
        border: Border.all(
          color: AppTheme.getDividerColor(themeName).withValues(alpha: 0.6),
          width: 0.8,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: ListTile(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: accent, size: 20),
          ),
          title: Text(
            title,
            style: AppTextStyles.bodyStyle(
              themeName,
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            subtitle,
            style: AppTextStyles.bodyStyle(
              themeName,
              fontSize: 11,
              customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
            ),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: AppTheme.getSubtleTextColor(themeName, alpha: 0.45),
          ),
          onTap: () {
            HapticHelper.triggerLightImpact();
            onTap();
          },
        ),
      ),
    );
  }

  /// Floating labeled glassmorphic navigation pill bar with safe-area padding.
  Widget _buildFloatingNavBar(
    BuildContext context,
    CalcProvider provider,
    String themeName,
    Color accent,
  ) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    final light = AppTheme.isLight(themeName);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 4, 16, bottomInset > 0 ? bottomInset + 6 : 14),
      child: Center(
        heightFactor: 1.0,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Container(
            height: 68,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: AppTheme.getSurfaceColor(themeName, alpha: light ? 0.96 : 0.92),
              borderRadius: BorderRadius.circular(24),
              border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: light ? 0.08 : 0.35),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.keyboard_rounded, "Keypad", provider, themeName, accent),
                _buildNavItem(1, Icons.mic_rounded, "Voice", provider, themeName, accent),
                _buildNavItem(2, Icons.show_chart_rounded, "Graph", provider, themeName, accent),
                _buildNavItem(3, Icons.history_rounded, "History", provider, themeName, accent),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    String label,
    CalcProvider provider,
    String themeName,
    Color accent,
  ) {
    final bool isSelected = provider.currentTab == index;
    final Color fg = isSelected
        ? accent
        : AppTheme.getSubtleTextColor(themeName, alpha: 0.56);

    return Expanded(
      child: GestureDetector(
        onTap: () => provider.setTab(index),
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: isSelected
                ? accent.withValues(alpha: 0.14)
                : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: isSelected ? 22 : 21),
              const SizedBox(height: 3),
              Text(
                label,
                style: AppTextStyles.bodyStyle(
                  themeName,
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  customColor: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
