import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';

/// Analytics & algebraic variable memory dashboard driven by real persisted history data.
class StatsDashboard extends StatelessWidget {
  const StatsDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);
    final light = AppTheme.isLight(themeName);

    final int targetGoal = provider.weeklyGoal;
    final double completionProgress =
        (provider.equationsSolvedCount / targetGoal).clamp(0.0, 1.0);
    final int streak = provider.activeStreak;
    final breakdown = provider.methodBreakdown;
    final int totalLogged = provider.history.length;

    return CustomScaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: accent),
          onPressed: () {
            HapticHelper.triggerLightImpact();
            Navigator.pop(context);
          },
        ),
        title: Text(
          "ANALYTICS & VARIABLES",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Profile Summary Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.getSurfaceColor(themeName, alpha: 0.88),
                borderRadius: BorderRadius.circular(22),
                border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      gradient: LinearGradient(
                        colors: [
                          accent.withValues(alpha: 0.22),
                          secondary.withValues(alpha: 0.14),
                        ],
                      ),
                    ),
                    child: Icon(Icons.insights_rounded, color: accent, size: 28),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "VoxCalc Insights",
                          style: AppTextStyles.headerStyle(themeName, fontSize: 17),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          totalLogged == 0
                              ? "Start solving to track your progress"
                              : "$totalLogged calculations saved locally",
                          style: AppTextStyles.bodyStyle(
                            themeName,
                            fontSize: 12,
                            customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      provider.setTab(3);
                      Navigator.pop(context);
                    },
                    child: Text(
                      "History",
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        customColor: accent,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 2. Goal Progress Card (with editable target)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "GOAL PROGRESS",
                  style: AppTextStyles.labelStyle(themeName, fontSize: 10.5, customColor: accent),
                ),
                InkWell(
                  onTap: () => _editGoalDialog(context, provider, themeName, accent),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      "Edit Goal",
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        customColor: accent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.getSurfaceColor(themeName, alpha: 0.88),
                borderRadius: BorderRadius.circular(22),
                border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
              ),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 126,
                        height: 126,
                        child: CircularProgressIndicator(
                          value: completionProgress,
                          strokeWidth: 10,
                          strokeCap: StrokeCap.round,
                          backgroundColor: light
                              ? const Color(0xFF0F172A).withValues(alpha: 0.08)
                              : Colors.white.withValues(alpha: 0.08),
                          valueColor: AlwaysStoppedAnimation<Color>(accent),
                        ),
                      ),
                      Column(
                        children: [
                          Text(
                            "${(completionProgress * 100).round()}%",
                            style: AppTextStyles.displayStyle(
                              themeName,
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              glow: true,
                              customColor: accent,
                            ),
                          ),
                          Text(
                            "COMPLETE",
                            style: AppTextStyles.labelStyle(
                              themeName,
                              fontSize: 8.5,
                              customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildMetricCol("Solved", "${provider.equationsSolvedCount}", themeName),
                      _buildMetricCol("Target", "$targetGoal", themeName),
                      _buildMetricCol(
                        "Streak",
                        streak == 1 ? "1 day" : "$streak days",
                        themeName,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 3. Input Method Breakdown
            Text(
              "INPUT METHOD BREAKDOWN",
              style: AppTextStyles.labelStyle(themeName, fontSize: 10.5, customColor: accent),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.getSurfaceColor(themeName, alpha: 0.88),
                borderRadius: BorderRadius.circular(22),
                border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
              ),
              child: Column(
                children: [
                  _buildMethodBar("Keypad", breakdown['manual'] ?? 0, totalLogged, Icons.keyboard_rounded, accent, themeName),
                  const SizedBox(height: 12),
                  _buildMethodBar("Voice AI", breakdown['voice'] ?? 0, totalLogged, Icons.mic_rounded, secondary, themeName),
                  const SizedBox(height: 12),
                  _buildMethodBar("Handwriting", breakdown['handwriting'] ?? 0, totalLogged, Icons.gesture_rounded, AppTheme.getWarningColor(themeName), themeName),
                  const SizedBox(height: 12),
                  _buildMethodBar("OCR Scanner", breakdown['scanner'] ?? 0, totalLogged, Icons.center_focus_strong_rounded, AppTheme.getSuccessColor(themeName), themeName),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // 4. Algebra Variable Memory Slots
            Text(
              "VARIABLE MEMORY (x, y, z, a, b)",
              style: AppTextStyles.labelStyle(themeName, fontSize: 10.5, customColor: accent),
            ),
            const SizedBox(height: 10),
            ...provider.variables.entries.map((entry) {
              return Container(
                margin: const EdgeInsets.symmetric(vertical: 4),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.getSurfaceColor(themeName, alpha: 0.84),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        entry.key,
                        style: AppTextStyles.monoStyle(
                          themeName,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          customColor: accent,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Variable ${entry.key.toUpperCase()}",
                        style: AppTextStyles.bodyStyle(
                          themeName,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      entry.value,
                      style: AppTextStyles.monoStyle(
                        themeName,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        customColor: secondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: Icon(Icons.edit_outlined, color: accent, size: 19),
                      tooltip: "Edit ${entry.key}",
                      onPressed: () => _editVariableDialog(
                        context,
                        entry.key,
                        entry.value,
                        provider,
                        themeName,
                        accent,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildMethodBar(
    String label,
    int count,
    int total,
    IconData icon,
    Color color,
    String themeName,
  ) {
    final double ratio = total == 0 ? 0.0 : (count / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyStyle(
                  themeName,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              "$count (${(ratio * 100).round()}%)",
              style: AppTextStyles.monoStyle(
                themeName,
                fontSize: 11.5,
                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.72),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: AppTheme.getDividerColor(themeName),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildMetricCol(String label, String value, String themeName) {
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.displayStyle(
            themeName,
            fontSize: 19,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label.toUpperCase(),
          style: AppTextStyles.labelStyle(
            themeName,
            fontSize: 9,
            customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.52),
          ),
        ),
      ],
    );
  }

  Future<void> _editGoalDialog(
    BuildContext context,
    CalcProvider provider,
    String themeName,
    Color accent,
  ) async {
    final ctrl = TextEditingController(text: provider.weeklyGoal.toString());
    final saved = await showDialog<int>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
        title: Text("Edit Calculation Goal", style: AppTextStyles.headerStyle(themeName, fontSize: 17)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          keyboardType: TextInputType.number,
          style: AppTextStyles.monoStyle(themeName, fontSize: 16),
          decoration: InputDecoration(
            hintText: "Target (5 – 10000)",
            hintStyle: TextStyle(color: AppTheme.getSubtleTextColor(themeName, alpha: 0.4)),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text("Cancel", style: TextStyle(color: AppTheme.getTextColor(themeName))),
          ),
          TextButton(
            onPressed: () {
              final parsed = int.tryParse(ctrl.text.trim());
              if (parsed != null && parsed >= 5 && parsed <= 10000) {
                Navigator.pop(dialogCtx, parsed);
              }
            },
            child: Text("Save", style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved != null) {
      provider.setWeeklyGoal(saved);
    }
  }

  Future<void> _editVariableDialog(
    BuildContext context,
    String key,
    String currentValue,
    CalcProvider provider,
    String themeName,
    Color accent,
  ) async {
    final ctrl = TextEditingController(text: currentValue);
    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
          title: Text(
            "Edit Variable ${key.toUpperCase()}",
            style: AppTextStyles.headerStyle(themeName, fontSize: 17),
          ),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
            style: AppTextStyles.monoStyle(themeName, fontSize: 16),
            decoration: InputDecoration(
              hintText: "Enter numeric value",
              errorText: errorMsg,
              hintStyle: TextStyle(color: AppTheme.getSubtleTextColor(themeName, alpha: 0.4)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: Text("Cancel", style: TextStyle(color: AppTheme.getTextColor(themeName))),
            ),
            TextButton(
              onPressed: () {
                final ok = provider.saveVariable(key, ctrl.text);
                if (ok) {
                  Navigator.pop(dialogCtx);
                } else {
                  setDialogState(() => errorMsg = "Enter a valid finite number");
                }
              },
              child: Text("Save", style: TextStyle(color: accent, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
    ctrl.dispose();
  }
}
