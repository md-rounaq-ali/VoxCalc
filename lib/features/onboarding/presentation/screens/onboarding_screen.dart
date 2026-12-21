import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/screens/dashboard_screen.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';

/// Gesture-driven onboarding presenting VoxCalc's flagship capabilities on first launch.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<_OnboardingSlide> _slides = const [
    _OnboardingSlide(
      badge: "PRECISION ENGINE",
      title: "Scientific Workspace",
      description:
          "Tactile keypad with instant live previews, DEG/RAD trigonometry, smart post-result chaining, and three crafted themes.",
      icon: Icons.calculate_rounded,
    ),
    _OnboardingSlide(
      badge: "SPEAK NATURALLY",
      title: "Voice-to-Math AI",
      description:
          "Skip tedious typing. Speak equations or smart commands like \"vox show history\" with instant symbol translation and readouts.",
      icon: Icons.mic_rounded,
    ),
    _OnboardingSlide(
      badge: "SCAN & DRAW",
      title: "Smart Lens & Canvas",
      description:
          "Snap printed equations using offline Google ML Kit OCR, or sketch math directly onto the neon handwriting canvas.",
      icon: Icons.center_focus_strong_rounded,
    ),
    _OnboardingSlide(
      badge: "COMPLETE SUITE",
      title: "Grapher, Solvers & Live FX",
      description:
          "Plot interactive 2D curves, solve quadratics and matrices step-by-step, browse 30+ formulas, and convert 150+ currencies offline.",
      icon: Icons.show_chart_rounded,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onNext() {
    HapticHelper.triggerLightImpact();
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _finishOnboarding() {
    HapticHelper.triggerMediumImpact();
    Provider.of<CalcProvider>(context, listen: false).completeOnboarding();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const DashboardScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    return CustomScaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 24,
          vertical: isLandscape ? 8 : 16,
        ),
        child: Column(
          children: [
            // Top bar with brand & skip
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "VOXCALC",
                  style: AppTextStyles.labelStyle(
                    themeName,
                    fontSize: 11,
                    letterSpacing: 2.5,
                    customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                  ),
                ),
                TextButton(
                  onPressed: _finishOnboarding,
                  child: Text(
                    "Skip",
                    style: AppTextStyles.bodyStyle(
                      themeName,
                      fontSize: isLandscape ? 12 : 14,
                      fontWeight: FontWeight.w600,
                      customColor: accent,
                    ),
                  ),
                ),
              ],
            ),

            // Slide deck
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (idx) {
                  setState(() => _currentIndex = idx);
                  HapticHelper.triggerLightImpact();
                },
                itemCount: _slides.length,
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Center(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Icon Hero Medallion
                          Container(
                            width: isLandscape ? 78 : 136,
                            height: isLandscape ? 78 : 136,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  accent.withValues(alpha: 0.20),
                                  secondary.withValues(alpha: 0.10),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.35),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.18),
                                  blurRadius: 30,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Icon(
                              slide.icon,
                              size: isLandscape ? 34 : 56,
                              color: accent,
                            ),
                          ).animate().scale(
                                begin: const Offset(0.88, 0.88),
                                end: const Offset(1.0, 1.0),
                                duration: 450.ms,
                                curve: Curves.easeOutBack,
                              ),
                          SizedBox(height: isLandscape ? 12 : 34),

                          // Feature Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: accent.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Text(
                              slide.badge,
                              style: AppTextStyles.labelStyle(
                                themeName,
                                fontSize: 10,
                                customColor: accent,
                              ),
                            ),
                          ),
                          SizedBox(height: isLandscape ? 10 : 16),

                          // Title
                          Text(
                            slide.title,
                            style: AppTextStyles.headerStyle(
                              themeName,
                              fontSize: isLandscape ? 20 : 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: isLandscape ? 8 : 12),

                          // Description
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              slide.description,
                              style: AppTextStyles.bodyStyle(
                                themeName,
                                fontSize: isLandscape ? 12.5 : 15,
                                height: 1.5,
                                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.72),
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Animated Pill Dots Indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _slides.length,
                (index) {
                  final active = _currentIndex == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    width: active ? 28 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(4),
                      color: active ? accent : accent.withValues(alpha: 0.22),
                    ),
                  );
                },
              ),
            ),
            SizedBox(height: isLandscape ? 12 : 28),

            // Primary Gradient CTA Button
            SizedBox(
              width: double.infinity,
              height: isLandscape ? 44 : 54,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [accent, secondary],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.28),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ElevatedButton(
                  onPressed: _onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _currentIndex == _slides.length - 1
                            ? "Get Started"
                            : "Continue",
                        style: AppTextStyles.headerStyle(
                          themeName,
                          fontSize: isLandscape ? 14 : 16,
                          fontWeight: FontWeight.w700,
                          customColor: AppTheme.getOnAccentColor(accent),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: AppTheme.getOnAccentColor(accent),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: isLandscape ? 8 : 16),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide {
  final String badge;
  final String title;
  final String description;
  final IconData icon;

  const _OnboardingSlide({
    required this.badge,
    required this.title,
    required this.description,
    required this.icon,
  });
}
