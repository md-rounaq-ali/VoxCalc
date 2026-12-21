import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/screens/dashboard_screen.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';
import '../../../onboarding/presentation/screens/onboarding_screen.dart';

/// Branded splash screen featuring the VoxCalc app icon and smooth entrance animations.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(milliseconds: 1700));
    if (!mounted) return;

    final provider = Provider.of<CalcProvider>(context, listen: false);
    final Widget destination = provider.hasSeenOnboarding
        ? const DashboardScreen()
        : const OnboardingScreen();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => destination,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context, listen: false);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);

    return CustomScaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Branded App Icon with subtle breathing halo
            Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 146,
                  height: 146,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(38),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.22),
                      width: 1.5,
                    ),
                  ),
                )
                    .animate(onPlay: (controller) => controller.repeat())
                    .scale(
                      begin: const Offset(0.95, 0.95),
                      end: const Offset(1.22, 1.22),
                      duration: 1800.ms,
                      curve: Curves.easeOut,
                    )
                    .fadeOut(duration: 1800.ms),
                Container(
                  width: 112,
                  height: 112,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: accent.withValues(alpha: 0.35),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.25),
                        blurRadius: 28,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(26.5),
                    child: Image.asset(
                      'assets/icon/app_icon.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: AppTheme.getElevatedSurfaceColor(themeName),
                        child: Icon(Icons.calculate_rounded, size: 52, color: accent),
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scale(
                      begin: const Offset(0.84, 0.84),
                      end: const Offset(1.0, 1.0),
                      duration: 600.ms,
                      curve: Curves.easeOutBack,
                    )
                    .fadeIn(duration: 450.ms),
              ],
            ),
            const SizedBox(height: 28),

            // Wordmark
            Text(
              "VOXCALC",
              style: AppTextStyles.headerStyle(
                themeName,
                fontSize: 30,
                fontWeight: FontWeight.w800,
                letterSpacing: 4.5,
                glow: true,
              ),
            )
                .animate()
                .fadeIn(delay: 200.ms, duration: 500.ms)
                .slideY(begin: 0.15, end: 0, duration: 500.ms),
            const SizedBox(height: 8),

            // Tagline
            Text(
              "VOICE • GRAPH • OCR • SOLVER",
              style: AppTextStyles.labelStyle(
                themeName,
                fontSize: 10,
                letterSpacing: 2.2,
                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.65),
              ),
            ).animate().fadeIn(delay: 350.ms, duration: 500.ms),
            const SizedBox(height: 44),

            // Sleek Gradient Progress Shimmer Bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: Container(
                width: 140,
                height: 3,
                color: AppTheme.getDividerColor(themeName),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 64,
                    height: 3,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      gradient: LinearGradient(colors: [accent, secondary]),
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .slideX(begin: 0, end: 1.2, duration: 1000.ms, curve: Curves.easeInOut),
                ),
              ),
            ).animate().fadeIn(delay: 400.ms),
          ],
        ),
      ),
    );
  }
}
