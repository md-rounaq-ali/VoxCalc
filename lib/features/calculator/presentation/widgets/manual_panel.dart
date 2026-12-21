import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../providers/calc_provider.dart';

/// Market-ready scientific calculator keypad featuring 2nd-function shift,
/// memory registers (MC/MR/M+/M-), Ans recall, DEG/RAD mode, and live preview.
class ManualPanel extends StatelessWidget {
  const ManualPanel({super.key});

  static const List<String> _standardKeys = [
    "C", "(", ")", "DEL",
    "7", "8", "9", "÷",
    "4", "5", "6", "×",
    "1", "2", "3", "-",
    "0", ".", "=", "+",
  ];

  static const List<String> _scientificPrimary = [
    "2nd", "sin", "cos", "tan",
    "ln", "log", "√", "xʸ",
    "π", "n!", "mod", "%",
    "MC", "MR", "M+", "M-",
  ];

  static const List<String> _scientificSecondary = [
    "2nd", "sin⁻¹", "cos⁻¹", "tan⁻¹",
    "eˣ", "10ˣ", "x²", "∛",
    "e", "|x|", "1/x", "x³",
    "MC", "MR", "M+", "M-",
  ];

  void _copyResult(BuildContext context, CalcProvider provider, String themeName) {
    final valueToCopy = provider.justEvaluated
        ? provider.result
        : (provider.previewResult ?? provider.result);
    if (valueToCopy.startsWith("Error")) return;
    HapticHelper.triggerLightImpact();
    Clipboard.setData(ClipboardData(text: valueToCopy));
    final accent = AppTheme.getAccentColor(themeName);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
          duration: const Duration(milliseconds: 1400),
          content: Row(
            children: [
              Icon(Icons.check_circle_rounded, color: accent, size: 18),
              const SizedBox(width: 8),
              Text(
                "Copied $valueToCopy",
                style: AppTextStyles.bodyStyle(
                  themeName,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);
    final danger = AppTheme.getDangerColor(themeName);
    final light = AppTheme.isLight(themeName);

    final List<String> sciKeys =
        provider.isSecondMode ? _scientificSecondary : _scientificPrimary;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isCompactHeight = constraints.maxHeight < 580;
        final double displayHeight = (constraints.maxHeight *
                (provider.showScientific ? 0.22 : 0.28))
            .clamp(108.0, 204.0);
        final double gap = provider.showScientific
            ? (isCompactHeight ? 5.5 : 7.0)
            : (isCompactHeight ? 7.0 : 9.5);

        final double keypadHeight =
            (constraints.maxHeight - displayHeight - 20.0).clamp(260.0, 900.0);
        final double totalUnits = provider.showScientific ? 8.1 : 5.0;
        final double totalSpacing =
            gap * (provider.showScientific ? 9.0 : 4.0);
        final double rawStdRowHeight =
            (keypadHeight - totalSpacing) / totalUnits;
        final double stdRowHeight =
            rawStdRowHeight.clamp(provider.showScientific ? 42.0 : 50.0, 74.0);
        final double sciRowHeight =
            (rawStdRowHeight * 0.77).clamp(33.0, 48.0);
        final double keyWidth =
            ((constraints.maxWidth - 32.0 - (gap * 3)) / 4).clamp(50.0, 200.0);

        final double stdAspect = (keyWidth / stdRowHeight).clamp(0.95, 2.8);
        final double sciAspect = (keyWidth / sciRowHeight).clamp(1.35, 3.8);

        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: Column(
            children: [
              // 1. Clean Flagship Display Card
              SizedBox(
                height: displayHeight,
                child: _buildDisplayCard(
                  context: context,
                  provider: provider,
                  themeName: themeName,
                  accent: accent,
                  secondary: secondary,
                  danger: danger,
                  light: light,
                ),
              ),
              SizedBox(height: isCompactHeight ? 7 : 10),

              // 2. Responsive Standard + Scientific Keypad
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOutCubic,
                        child: provider.showScientific
                            ? Padding(
                                padding: EdgeInsets.only(bottom: gap),
                                child: GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 4,
                                    childAspectRatio: sciAspect,
                                    crossAxisSpacing: gap,
                                    mainAxisSpacing: gap,
                                  ),
                                  itemCount: sciKeys.length,
                                  itemBuilder: (context, idx) {
                                    final key = sciKeys[idx];
                                    return _TactileCalcKey(
                                      label: key,
                                      themeName: themeName,
                                      accent: accent,
                                      secondary: secondary,
                                      danger: danger,
                                      isScientific: true,
                                      isActiveToggle:
                                          key == "2nd" && provider.isSecondMode,
                                      onTap: () => provider.inputKey(key),
                                    );
                                  },
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: stdAspect,
                          crossAxisSpacing: gap,
                          mainAxisSpacing: gap,
                        ),
                        itemCount: _standardKeys.length,
                        itemBuilder: (context, idx) {
                          final key = _standardKeys[idx];
                          return _TactileCalcKey(
                            label: key,
                            themeName: themeName,
                            accent: accent,
                            secondary: secondary,
                            danger: danger,
                            isScientific: false,
                            onTap: () => provider.inputKey(key),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDisplayCard({
    required BuildContext context,
    required CalcProvider provider,
    required String themeName,
    required Color accent,
    required Color secondary,
    required Color danger,
    required bool light,
  }) {
    final bool hasExpression = provider.expression.isNotEmpty;
    final bool showFinalResult = provider.justEvaluated && hasExpression;
    final String displayResult = showFinalResult
        ? provider.result
        : (provider.previewResult ?? "");

    final double exprFontSize = provider.expression.length > 22
        ? 20
        : provider.expression.length > 14
            ? 26
            : 34;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(themeName),
        borderRadius: BorderRadius.circular(22),
        border: Border.fromBorderSide(
          AppTheme.getBorderSide(
            themeName,
            active: provider.justEvaluated && !provider.hasError,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: light ? 0.045 : 0.22),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Top Controls Strip: DEG/RAD • SCI/STD • M • Ans • COPY
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minWidth: 260),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  _statusPill(
                    label: provider.isDegreeMode ? "DEG" : "RAD",
                    themeName: themeName,
                    color: accent,
                    filled: false,
                    onTap: provider.toggleAngleMode,
                  ),
                  const SizedBox(width: 6),
                  _statusPill(
                    label: provider.showScientific ? "SCI" : "STD",
                    themeName: themeName,
                    color: provider.showScientific ? accent : secondary,
                    filled: provider.showScientific,
                    onTap: provider.toggleScientific,
                  ),
                  if (provider.hasMemory) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onLongPress: provider.memoryClear,
                      child: _statusPill(
                        label: "M",
                        themeName: themeName,
                        color: secondary,
                        filled: true,
                        onTap: provider.memoryRecall,
                      ),
                    ),
                  ],
                  if (provider.lastAnswer != "0" && !provider.lastAnswer.startsWith("Error")) ...[
                    const SizedBox(width: 6),
                    _statusPill(
                      label: "Ans",
                      themeName: themeName,
                      color: AppTheme.getSubtleTextColor(themeName, alpha: 0.78),
                      filled: false,
                      onTap: provider.insertLastAnswer,
                    ),
                  ],
                  if (displayResult.isNotEmpty && !displayResult.startsWith("Error")) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () => _copyResult(context, provider, themeName),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.copy_rounded,
                              size: 13,
                              color: AppTheme.getSubtleTextColor(themeName, alpha: 0.58),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              "COPY",
                              style: AppTextStyles.labelStyle(
                                themeName,
                                fontSize: 9,
                                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.58),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Main Expression Display
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: hasExpression
                  ? SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      reverse: true,
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 120),
                        style: AppTextStyles.displayStyle(
                          themeName,
                          fontSize: showFinalResult ? 19 : exprFontSize,
                          fontWeight: showFinalResult ? FontWeight.w500 : FontWeight.w700,
                          customColor: showFinalResult
                              ? AppTheme.getSubtleTextColor(themeName, alpha: 0.60)
                              : AppTheme.getTextColor(themeName),
                        ),
                        child: Text(provider.expression),
                      ),
                    )
                  : Text(
                      "0",
                      style: AppTextStyles.displayStyle(
                        themeName,
                        fontSize: 42,
                        fontWeight: FontWeight.w600,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.88),
                      ),
                    ),
            ),
          ),

          // Live Preview / Final Result Row
          if (hasExpression && displayResult.isNotEmpty)
            GestureDetector(
              onTap: () => _copyResult(context, provider, themeName),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!showFinalResult)
                      Text(
                        "= ",
                        style: AppTextStyles.displayStyle(
                          themeName,
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                          customColor: accent.withValues(alpha: 0.7),
                        ),
                      ),
                    Text(
                      displayResult,
                      style: AppTextStyles.displayStyle(
                        themeName,
                        fontSize: showFinalResult
                            ? (displayResult.length > 14 ? 25 : 33)
                            : 20,
                        fontWeight: showFinalResult ? FontWeight.w800 : FontWeight.w600,
                        glow: false,
                        customColor: provider.hasError
                            ? danger
                            : showFinalResult
                                ? accent
                                : AppTheme.getSubtleTextColor(themeName, alpha: 0.70),
                      ),
                    )
                        .animate(key: ValueKey('$displayResult-$showFinalResult'))
                        .fadeIn(duration: 120.ms),
                  ],
                ),
              ),
            )
          else
            const SizedBox(height: 4),
        ],
      ),
    );
  }

  Widget _statusPill({
    required String label,
    required String themeName,
    required Color color,
    required bool filled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
        decoration: BoxDecoration(
          color: filled
              ? color.withValues(alpha: 0.16)
              : AppTheme.getKeyColor(themeName, isOperator: true).withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: filled
                ? color.withValues(alpha: 0.45)
                : AppTheme.getBorderSide(themeName).color,
            width: 0.9,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.labelStyle(
            themeName,
            fontSize: 9.5,
            customColor: color,
          ),
        ),
      ),
    );
  }
}

/// Tactile press-animated key cap styled like a flagship native calculator.
class _TactileCalcKey extends StatefulWidget {
  final String label;
  final String themeName;
  final Color accent;
  final Color secondary;
  final Color danger;
  final bool isScientific;
  final bool isActiveToggle;
  final VoidCallback onTap;

  const _TactileCalcKey({
    required this.label,
    required this.themeName,
    required this.accent,
    required this.secondary,
    required this.danger,
    required this.isScientific,
    required this.onTap,
    this.isActiveToggle = false,
  });

  @override
  State<_TactileCalcKey> createState() => _TactileCalcKeyState();
}

class _TactileCalcKeyState extends State<_TactileCalcKey> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    final themeName = widget.themeName;
    final light = AppTheme.isLight(themeName);

    final bool isAction = label == "=";
    final bool isClearDel = label == "C" || label == "DEL";
    final bool isArithmetic = label == "÷" || label == "×" || label == "-" || label == "+";
    final bool isParen = label == "(" || label == ")";
    final bool isMemory = label == "MC" || label == "MR" || label == "M+" || label == "M-";
    final double radius = widget.isScientific ? 13 : 16;

    Color fgColor;
    BoxDecoration decoration;

    if (isAction) {
      fgColor = AppTheme.getOnAccentColor(widget.accent);
      decoration = BoxDecoration(
        color: widget.accent,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: widget.accent.withValues(alpha: light ? 0.24 : 0.22),
            blurRadius: _pressed ? 4 : 10,
            offset: const Offset(0, 3),
          ),
        ],
      );
    } else if (widget.isActiveToggle) {
      fgColor = AppTheme.getOnAccentColor(widget.accent);
      decoration = BoxDecoration(
        color: widget.accent,
        borderRadius: BorderRadius.circular(radius),
      );
    } else if (isClearDel) {
      fgColor = widget.danger;
      decoration = BoxDecoration(
        color: widget.danger.withValues(alpha: light ? 0.10 : 0.14),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: widget.danger.withValues(alpha: light ? 0.20 : 0.22),
          width: 0.9,
        ),
      );
    } else if (isArithmetic) {
      fgColor = widget.accent;
      decoration = BoxDecoration(
        color: AppTheme.getKeyColor(themeName, isOperator: true),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppTheme.getBorderSide(themeName).color,
          width: 0.9,
        ),
      );
    } else if (isMemory) {
      fgColor = widget.secondary;
      decoration = BoxDecoration(
        color: AppTheme.getKeyColor(themeName, isOperator: true)
            .withValues(alpha: light ? 0.72 : 0.65),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppTheme.getBorderSide(themeName).color,
          width: 0.8,
        ),
      );
    } else if (widget.isScientific || isParen) {
      fgColor = AppTheme.getTextColor(themeName).withValues(alpha: 0.88);
      decoration = BoxDecoration(
        color: AppTheme.getKeyColor(themeName, isOperator: true)
            .withValues(alpha: light ? 0.85 : 0.78),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppTheme.getBorderSide(themeName).color,
          width: 0.8,
        ),
      );
    } else {
      // Standard numeric keys
      fgColor = AppTheme.getTextColor(themeName);
      decoration = BoxDecoration(
        color: AppTheme.getKeyColor(themeName),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: AppTheme.getBorderSide(themeName).color,
          width: 0.9,
        ),
        boxShadow: light
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.035),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      );
    }

    return AnimatedScale(
      scale: _pressed ? 0.94 : 1.0,
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOut,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: decoration,
          child: InkWell(
            onTap: widget.onTap,
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: label == "DEL"
                  ? Icon(Icons.backspace_outlined, size: 20, color: fgColor)
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          label,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: widget.isScientific
                                ? 13.5
                                : (isArithmetic || isAction
                                    ? 24
                                    : (isClearDel || isParen ? 17.5 : 22)),
                            fontWeight: widget.isScientific && !isMemory
                                ? FontWeight.w600
                                : FontWeight.w700,
                            color: fgColor,
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
