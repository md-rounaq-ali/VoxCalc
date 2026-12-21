import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/theme/app_theme.dart';
import '../providers/calc_provider.dart';

/// Atmospheric gradient scaffold with subtle ambient glow orb and centered responsive constraint.
class CustomScaffold extends StatelessWidget {
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? bottomNavigationBar;
  final Widget? drawer;
  final bool extendBody;

  const CustomScaffold({
    super.key,
    required this.body,
    this.appBar,
    this.bottomNavigationBar,
    this.drawer,
    this.extendBody = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CalcProvider>(
      builder: (context, provider, _) {
        final themeName = provider.activeTheme;
        final gradients = AppTheme.getBgGradient(themeName);
        final ambientGlow = AppTheme.getAmbientGlow(themeName);
        final secondaryGlow = AppTheme.getSecondaryAccent(themeName)
            .withValues(alpha: AppTheme.isLight(themeName) ? 0.05 : 0.08);

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradients,
            ),
          ),
          child: Stack(
            children: [
              // Subtle top-right ambient accent aura
              Positioned(
                top: -120,
                right: -90,
                child: IgnorePointer(
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [ambientGlow, Colors.transparent],
                      ),
                    ),
                  ),
                ),
              ),
              // Subtle bottom-left secondary aura
              Positioned(
                bottom: -140,
                left: -100,
                child: IgnorePointer(
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [secondaryGlow, Colors.transparent],
                      ),
                    ),
                  ),
                ),
              ),
              Scaffold(
                backgroundColor: Colors.transparent,
                extendBody: extendBody,
                appBar: appBar,
                body: SafeArea(
                  bottom: bottomNavigationBar == null,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: body,
                    ),
                  ),
                ),
                drawer: drawer,
                bottomNavigationBar: bottomNavigationBar,
              ),
            ],
          ),
        );
      },
    );
  }
}
