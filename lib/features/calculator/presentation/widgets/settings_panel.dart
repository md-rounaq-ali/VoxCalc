import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../providers/calc_provider.dart';

/// Polished settings modal configuring visual themes, angle mode, haptics, and TTS readout.
class SettingsPanel extends StatelessWidget {
  const SettingsPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final danger = AppTheme.getDangerColor(themeName);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.getElevatedSurfaceColor(themeName).withValues(alpha: 0.98),
        borderRadius: BorderRadius.circular(28),
        border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: AppTheme.isLight(themeName) ? 0.14 : 0.45),
            blurRadius: 24,
            spreadRadius: 2,
          ),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.tune_rounded, color: accent, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    "System Settings",
                    style: AppTextStyles.headerStyle(themeName, fontSize: 17),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: AppTheme.getSubtleTextColor(themeName),
                  ),
                  onPressed: () {
                    HapticHelper.triggerLightImpact();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
            Divider(color: AppTheme.getDividerColor(themeName)),
            const SizedBox(height: 14),

            // 1. Visual Themes Selector with Color Swatches
            Text(
              "VISUAL THEME",
              style: AppTextStyles.labelStyle(themeName, fontSize: 10, customColor: accent),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildThemeCard(
                  themeName: "dark_fusion",
                  activeTheme: themeName,
                  label: "Obsidian",
                  swatch: const Color(0xFF38BDF8),
                  provider: provider,
                ),
                const SizedBox(width: 8),
                _buildThemeCard(
                  themeName: "cyberpunk",
                  activeTheme: themeName,
                  label: "Velvet",
                  swatch: const Color(0xFFF43F5E),
                  provider: provider,
                ),
                const SizedBox(width: 8),
                _buildThemeCard(
                  themeName: "light_aurora",
                  activeTheme: themeName,
                  label: "Daylight",
                  swatch: const Color(0xFF2563EB),
                  provider: provider,
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 2. Angle Mode
            Text(
              "TRIGONOMETRY MODE",
              style: AppTextStyles.labelStyle(themeName, fontSize: 10, customColor: accent),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                _buildAnglePill(
                  label: "Radians (RAD)",
                  selected: !provider.isDegreeMode,
                  themeName: themeName,
                  accent: accent,
                  onTap: () {
                    if (provider.isDegreeMode) provider.toggleAngleMode();
                  },
                ),
                const SizedBox(width: 8),
                _buildAnglePill(
                  label: "Degrees (DEG)",
                  selected: provider.isDegreeMode,
                  themeName: themeName,
                  accent: accent,
                  onTap: () {
                    if (!provider.isDegreeMode) provider.toggleAngleMode();
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 3. Sensory Feedback Configs
            Text(
              "SENSORY SYSTEMS",
              style: AppTextStyles.labelStyle(themeName, fontSize: 10, customColor: accent),
            ),
            _buildSwitchTile(
              "Haptic Feedback",
              provider.hapticsEnabled,
              themeName,
              accent,
              (val) => provider.updateSettings(
                haptics: val,
                sounds: provider.soundsEnabled,
                tts: provider.ttsEnabled,
                rate: provider.speechRate,
                volume: provider.speechVolume,
              ),
            ),
            _buildSwitchTile(
              "Key Click Sounds",
              provider.soundsEnabled,
              themeName,
              accent,
              (val) => provider.updateSettings(
                haptics: provider.hapticsEnabled,
                sounds: val,
                tts: provider.ttsEnabled,
                rate: provider.speechRate,
                volume: provider.speechVolume,
              ),
            ),
            _buildSwitchTile(
              "Voice Readout (TTS)",
              provider.ttsEnabled,
              themeName,
              accent,
              (val) => provider.updateSettings(
                haptics: provider.hapticsEnabled,
                sounds: provider.soundsEnabled,
                tts: val,
                rate: provider.speechRate,
                volume: provider.speechVolume,
              ),
            ),

            // 4. TTS Audio Sliders
            if (provider.ttsEnabled) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "VOICE VOLUME",
                    style: AppTextStyles.labelStyle(
                      themeName,
                      fontSize: 9.5,
                      customColor: AppTheme.getSubtleTextColor(themeName),
                    ),
                  ),
                  Text(
                    "${(provider.speechVolume * 100).round()}%",
                    style: AppTextStyles.monoStyle(themeName, fontSize: 11.5, customColor: accent),
                  ),
                ],
              ),
              Slider(
                value: provider.speechVolume,
                onChanged: (val) => provider.updateSettings(
                  haptics: provider.hapticsEnabled,
                  sounds: provider.soundsEnabled,
                  tts: provider.ttsEnabled,
                  rate: provider.speechRate,
                  volume: val,
                ),
                activeColor: accent,
                inactiveColor: accent.withValues(alpha: 0.18),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "VOICE SPEED",
                    style: AppTextStyles.labelStyle(
                      themeName,
                      fontSize: 9.5,
                      customColor: AppTheme.getSubtleTextColor(themeName),
                    ),
                  ),
                  Text(
                    "${(provider.speechRate * 100).round()}%",
                    style: AppTextStyles.monoStyle(themeName, fontSize: 11.5, customColor: accent),
                  ),
                ],
              ),
              Slider(
                value: provider.speechRate,
                onChanged: (val) => provider.updateSettings(
                  haptics: provider.hapticsEnabled,
                  sounds: provider.soundsEnabled,
                  tts: provider.ttsEnabled,
                  rate: val,
                  volume: provider.speechVolume,
                ),
                activeColor: accent,
                inactiveColor: accent.withValues(alpha: 0.18),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: provider.testVoice,
                  icon: Icon(Icons.volume_up_rounded, size: 17, color: accent),
                  label: Text(
                    "Test Voice",
                    style: AppTextStyles.bodyStyle(
                      themeName,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      customColor: accent,
                    ),
                  ),
                ),
              ),
            ],

            Divider(color: AppTheme.getDividerColor(themeName)),
            const SizedBox(height: 4),
            Center(
              child: TextButton.icon(
                onPressed: () {
                  HapticHelper.triggerMediumImpact();
                  showDialog(
                    context: context,
                    builder: (dialogCtx) => AlertDialog(
                      backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
                      title: Text("Reset Settings?", style: AppTextStyles.headerStyle(themeName)),
                      content: Text(
                        "Restore default theme, audio, and angle mode preferences? Your calculation history will be preserved.",
                        style: AppTextStyles.bodyStyle(
                          themeName,
                          customColor: AppTheme.getSubtleTextColor(themeName),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogCtx),
                          child: Text("Cancel", style: TextStyle(color: AppTheme.getTextColor(themeName))),
                        ),
                        TextButton(
                          onPressed: () {
                            provider.resetPreferences();
                            Navigator.pop(dialogCtx);
                          },
                          child: Text("Reset", style: TextStyle(color: danger)),
                        ),
                      ],
                    ),
                  );
                },
                icon: Icon(Icons.restart_alt_rounded, size: 17, color: danger),
                label: Text(
                  "Reset Defaults",
                  style: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    customColor: danger,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeCard({
    required String themeName,
    required String activeTheme,
    required String label,
    required Color swatch,
    required CalcProvider provider,
  }) {
    final bool isSelected = activeTheme == themeName;
    final bool light = AppTheme.isLight(activeTheme);
    final Color cardBg = isSelected
        ? swatch
        : (light
            ? Colors.black.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.05));
    final Color textColor = isSelected
        ? AppTheme.getOnAccentColor(swatch)
        : AppTheme.getSubtleTextColor(activeTheme, alpha: 0.78);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticHelper.triggerMediumImpact();
          provider.setTheme(themeName);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 6),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? swatch
                  : AppTheme.getBorderSide(activeTheme).color,
              width: 1.2,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected ? textColor : swatch,
                ),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: AppTextStyles.bodyStyle(
                    activeTheme,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    customColor: textColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAnglePill({
    required String label,
    required bool selected,
    required String themeName,
    required Color accent,
    required VoidCallback onTap,
  }) {
    final light = AppTheme.isLight(themeName);
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? accent.withValues(alpha: 0.16)
                : (light
                    ? Colors.black.withValues(alpha: 0.04)
                    : Colors.white.withValues(alpha: 0.04)),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? accent : AppTheme.getBorderSide(themeName).color,
              width: 1.0,
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyStyle(
              themeName,
              fontSize: 11.5,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              customColor: selected ? accent : AppTheme.getSubtleTextColor(themeName),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
    String title,
    bool val,
    String themeName,
    Color accent,
    ValueChanged<bool> onChanged,
  ) {
    return ListTile(
      dense: true,
      visualDensity: VisualDensity.compact,
      contentPadding: EdgeInsets.zero,
      title: Text(
        title,
        style: AppTextStyles.bodyStyle(
          themeName,
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Switch(
        value: val,
        onChanged: (next) {
          HapticHelper.triggerLightImpact();
          onChanged(next);
        },
        activeThumbColor: accent,
        activeTrackColor: accent.withValues(alpha: 0.32),
      ),
    );
  }
}
