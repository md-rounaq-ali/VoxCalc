import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../providers/calc_provider.dart';

/// Voice-to-Math AI panel with structured live readouts, quick-try chips, and animated mic control.
class VoicePanel extends StatelessWidget {
  const VoicePanel({super.key});

  static const List<String> _quickPhrases = [
    "45 plus 10 divided by 5",
    "square root of 144",
    "12 times 8 minus 6",
    "25 percent of 400",
    "vox show history",
    "vox set theme to velvet",
  ];

  void _copyValue(BuildContext context, String value, String themeName) {
    if (value.isEmpty || value.startsWith("Error")) return;
    HapticHelper.triggerLightImpact();
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
          duration: const Duration(milliseconds: 1400),
          content: Text(
            "Copied $value",
            style: AppTextStyles.bodyStyle(themeName, fontSize: 13, fontWeight: FontWeight.w600),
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
    final isLandscape = MediaQuery.of(context).orientation == Orientation.landscape;

    final Widget headerSection = Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: (provider.isListening ? accent : secondary).withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: (provider.isListening ? accent : secondary).withValues(alpha: 0.28),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: provider.isListening ? accent : AppTheme.getSuccessColor(themeName),
                ),
              ),
              const SizedBox(width: 7),
              Text(
                provider.isListening ? "LISTENING LIVE" : "VOICE AI READY",
                style: AppTextStyles.labelStyle(
                  themeName,
                  fontSize: 9.5,
                  customColor: provider.isListening ? accent : secondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          provider.isListening
              ? "Speak your equation naturally"
              : "Tap the mic and skip manual typing",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: isLandscape ? 14 : 18,
            fontWeight: FontWeight.w700,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );

    final Widget readoutsSection = SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Transcript + Translated Math + Result Card
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppTheme.getSurfaceColor(themeName, alpha: 0.90),
              borderRadius: BorderRadius.circular(22),
              border: Border.fromBorderSide(
                AppTheme.getBorderSide(themeName, active: provider.isListening),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Spoken transcript
                Row(
                  children: [
                    Icon(Icons.graphic_eq_rounded, size: 14, color: accent),
                    const SizedBox(width: 6),
                    Text(
                      "SPOKEN TRANSCRIPT",
                      style: AppTextStyles.labelStyle(themeName, fontSize: 9.5, customColor: accent),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  provider.recognizedSpeechText.isEmpty
                      ? "Your spoken words will stream here in real time..."
                      : "\"${provider.recognizedSpeechText}\"",
                  style: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 13.5,
                    height: 1.4,
                    customColor: provider.recognizedSpeechText.isEmpty
                        ? AppTheme.getSubtleTextColor(themeName, alpha: 0.48)
                        : AppTheme.getTextColor(themeName),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: AppTheme.getDividerColor(themeName), height: 1),
                ),

                // Translated expression
                Text(
                  "TRANSLATED MATH",
                  style: AppTextStyles.labelStyle(
                    themeName,
                    fontSize: 9.5,
                    customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  provider.expression.isEmpty ? "—" : provider.expression,
                  style: AppTextStyles.displayStyle(
                    themeName,
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    customColor: AppTheme.getTextColor(themeName),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Divider(color: AppTheme.getDividerColor(themeName), height: 1),
                ),

                // Computed Result with actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "RESULT",
                            style: AppTextStyles.labelStyle(
                              themeName,
                              fontSize: 9.5,
                              customColor: provider.hasError ? danger : secondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            provider.result.isEmpty ? "0" : provider.result,
                            style: AppTextStyles.displayStyle(
                              themeName,
                              fontSize: provider.result.length > 14 ? 26 : 36,
                              fontWeight: FontWeight.w800,
                              glow: !provider.hasError && provider.result != "0",
                              customColor: provider.hasError ? danger : accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!provider.hasError && provider.result != "0")
                          IconButton(
                            onPressed: () => _copyValue(context, provider.result, themeName),
                            tooltip: "Copy Result",
                            icon: Icon(Icons.copy_rounded, size: 19, color: accent),
                            style: IconButton.styleFrom(
                              backgroundColor: accent.withValues(alpha: 0.12),
                            ),
                          ),
                        const SizedBox(width: 6),
                        if (provider.expression.isNotEmpty)
                          IconButton(
                            onPressed: () => provider.setTab(0),
                            tooltip: "Open in Keypad",
                            icon: Icon(Icons.open_in_new_rounded, size: 19, color: secondary),
                            style: IconButton.styleFrom(
                              backgroundColor: secondary.withValues(alpha: 0.12),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Status / Error Tip Banner
          if (provider.voiceStatusMessage != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.getWarningColor(themeName).withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.getWarningColor(themeName).withValues(alpha: 0.28),
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: AppTheme.getWarningColor(themeName),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      provider.voiceStatusMessage!,
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 16),

          // 2. Interactive Quick-Try Voice Commands / Equations
          Text(
            "TRY SAYING OR TAP TO RUN",
            style: AppTextStyles.labelStyle(
              themeName,
              fontSize: 10,
              customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickPhrases.map((phrase) {
              final isCmd = phrase.startsWith("vox ");
              final chipColor = isCmd ? secondary : accent;
              return ActionChip(
                onPressed: () {
                  HapticHelper.triggerLightImpact();
                  provider.processVoiceQuery(phrase);
                },
                backgroundColor: chipColor.withValues(alpha: 0.10),
                side: BorderSide(color: chipColor.withValues(alpha: 0.24)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                avatar: Icon(
                  isCmd ? Icons.auto_awesome_rounded : Icons.record_voice_over_rounded,
                  size: 14,
                  color: chipColor,
                ),
                label: Text(
                  phrase,
                  style: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );

    final Widget micControl = SizedBox(
      height: isLandscape ? 140 : 126,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (provider.isListening && !isLandscape)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(18, (index) {
                final int dist = (index - 8.5).abs().round();
                final double waveHeight = dist == 0
                    ? 46
                    : (dist == 1 ? 36 : (dist == 2 ? 26 : (dist == 3 ? 18 : 10)));
                return Container(
                  width: 3,
                  height: waveHeight,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      colors: [accent, secondary],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                )
                    .animate(onPlay: (controller) => controller.repeat(reverse: true))
                    .scaleY(
                      begin: 0.45,
                      end: 1.25,
                      duration: (420 + index * 28).ms,
                      curve: Curves.easeInOut,
                    );
              }),
            ),
          if (provider.isListening) ...[
            _buildRipple(isLandscape ? 88 : 112, accent, 1200.ms),
            _buildRipple(isLandscape ? 108 : 138, secondary, 1750.ms),
          ],
          GestureDetector(
            onTap: provider.toggleVoiceListening,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: isLandscape ? 68 : 76,
              height: isLandscape ? 68 : 76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: provider.isListening
                      ? [accent, secondary]
                      : [
                          AppTheme.getElevatedSurfaceColor(themeName),
                          AppTheme.getKeyColor(themeName, isOperator: true),
                        ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: accent.withValues(alpha: provider.isListening ? 0.9 : 0.65),
                  width: 2.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accent.withValues(alpha: provider.isListening ? 0.45 : 0.22),
                    blurRadius: provider.isListening ? 24 : 16,
                    spreadRadius: provider.isListening ? 2 : 0,
                  ),
                ],
              ),
              child: Icon(
                provider.isListening ? Icons.stop_rounded : Icons.mic_rounded,
                size: isLandscape ? 28 : 32,
                color: provider.isListening
                    ? AppTheme.getOnAccentColor(accent)
                    : accent,
              ),
            ),
          ),
        ],
      ),
    );

    if (isLandscape) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                children: [
                  headerSection,
                  const SizedBox(height: 10),
                  Expanded(child: readoutsSection),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              flex: 2,
              child: Center(child: micControl),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Column(
        children: [
          headerSection,
          const SizedBox(height: 16),
          Expanded(child: readoutsSection),
          micControl,
        ],
      ),
    );
  }

  Widget _buildRipple(double size, Color color, Duration duration) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .scale(
          begin: const Offset(0.72, 0.72),
          end: const Offset(1.28, 1.28),
          duration: duration,
        )
        .fadeOut(duration: duration);
  }
}
