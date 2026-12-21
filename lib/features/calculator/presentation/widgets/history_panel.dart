import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../providers/calc_provider.dart';

/// Persistent calculation history timeline with search, filtering, undo delete, and exports.
class HistoryPanel extends StatefulWidget {
  const HistoryPanel({super.key});

  @override
  State<HistoryPanel> createState() => _HistoryPanelState();
}

class _HistoryPanelState extends State<HistoryPanel> {
  String _activeFilter = 'all';
  String _searchQuery = '';
  final TextEditingController _searchCtrl = TextEditingController();

  static const List<Map<String, String>> _filters = [
    {'id': 'all', 'label': 'All'},
    {'id': 'manual', 'label': 'Keypad'},
    {'id': 'voice', 'label': 'Voice'},
    {'id': 'handwriting', 'label': 'Draw'},
    {'id': 'scanner', 'label': 'Scan'},
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  IconData _getMethodIcon(String method) {
    switch (method) {
      case 'voice':
        return Icons.mic_rounded;
      case 'handwriting':
        return Icons.gesture_rounded;
      case 'scanner':
      case 'lens':
        return Icons.center_focus_strong_rounded;
      default:
        return Icons.keyboard_rounded;
    }
  }

  String _normalizeMethod(String method) {
    return method == 'lens' ? 'scanner' : method;
  }

  Future<void> _handleExport(
    BuildContext context,
    CalcProvider provider,
    String themeName, {
    required bool isPdf,
  }) async {
    final error = await provider.exportHistory(isPdf: isPdf);
    if (!context.mounted) return;
    final accent = AppTheme.getAccentColor(themeName);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: error != null
              ? AppTheme.getDangerColor(themeName)
              : AppTheme.getElevatedSurfaceColor(themeName),
          content: Text(
            error ?? "Exported ${isPdf ? 'PDF' : 'CSV'} report successfully",
            style: AppTextStyles.bodyStyle(
              themeName,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              customColor: error != null ? Colors.white : accent,
            ),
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

    final filtered = provider.history.where((item) {
      final matchesMethod = _activeFilter == 'all' ||
          _normalizeMethod(item.inputMethod) == _activeFilter;
      if (!matchesMethod) return false;
      if (_searchQuery.isEmpty) return true;
      final q = _searchQuery.toLowerCase();
      return item.expression.toLowerCase().contains(q) ||
          item.result.toLowerCase().contains(q);
    }).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Column(
        children: [
          // 1. Header & Export Actions
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Calculation History",
                      style: AppTextStyles.headerStyle(themeName, fontSize: 17),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      "${provider.history.length} saved entries",
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 11.5,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                      ),
                    ),
                  ],
                ),
              ),
              if (provider.history.isNotEmpty)
                Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.picture_as_pdf_rounded, color: accent, size: 21),
                      onPressed: () => _handleExport(context, provider, themeName, isPdf: true),
                      tooltip: "Export PDF",
                    ),
                    IconButton(
                      icon: Icon(Icons.table_rows_rounded, color: accent, size: 21),
                      onPressed: () => _handleExport(context, provider, themeName, isPdf: false),
                      tooltip: "Export CSV",
                    ),
                    IconButton(
                      icon: Icon(Icons.delete_sweep_rounded, color: danger, size: 22),
                      tooltip: "Clear All",
                      onPressed: () {
                        HapticHelper.triggerMediumImpact();
                        showDialog(
                          context: context,
                          builder: (dialogCtx) => AlertDialog(
                            backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
                            title: Text("Clear History?", style: AppTextStyles.headerStyle(themeName)),
                            content: Text(
                              "This permanently removes all saved calculation logs.",
                              style: AppTextStyles.bodyStyle(
                                themeName,
                                customColor: AppTheme.getSubtleTextColor(themeName),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(dialogCtx),
                                child: Text(
                                  "Cancel",
                                  style: TextStyle(color: AppTheme.getTextColor(themeName)),
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  provider.clearAllHistory();
                                  Navigator.pop(dialogCtx);
                                },
                                child: Text("Clear All", style: TextStyle(color: danger)),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
            ],
          ),

          if (provider.history.isNotEmpty) ...[
            const SizedBox(height: 10),
            // Search Input
            TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              style: AppTextStyles.bodyStyle(themeName, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: "Search expressions or results...",
                hintStyle: TextStyle(
                  color: AppTheme.getSubtleTextColor(themeName, alpha: 0.45),
                  fontSize: 13,
                ),
                prefixIcon: Icon(Icons.search_rounded, size: 19, color: accent),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppTheme.getSubtleTextColor(themeName),
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: AppTheme.getSurfaceColor(themeName, alpha: 0.72),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: AppTheme.getBorderSide(themeName),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: AppTheme.getBorderSide(themeName),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: accent, width: 1.2),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Method Filter Pills
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final filter = _filters[i];
                  final selected = _activeFilter == filter['id'];
                  return ChoiceChip(
                    label: Text(filter['label']!),
                    selected: selected,
                    onSelected: (_) {
                      HapticHelper.triggerLightImpact();
                      setState(() => _activeFilter = filter['id']!);
                    },
                    selectedColor: accent,
                    backgroundColor: AppTheme.getSurfaceColor(themeName, alpha: 0.65),
                    side: BorderSide(
                      color: selected ? accent : AppTheme.getBorderSide(themeName).color,
                    ),
                    labelStyle: AppTextStyles.bodyStyle(
                      themeName,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      customColor: selected
                          ? AppTheme.getOnAccentColor(accent)
                          : AppTheme.getSubtleTextColor(themeName, alpha: 0.78),
                    ),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 10),

          // 2. History Timeline List
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.history_toggle_off_rounded,
                          size: 56,
                          color: AppTheme.getSubtleTextColor(themeName, alpha: 0.25),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          provider.history.isEmpty
                              ? "No calculations logged yet"
                              : "No entries match your filter",
                          style: AppTextStyles.bodyStyle(
                            themeName,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                          ),
                        ),
                        if (provider.history.isEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            "Solved expressions appear here automatically",
                            style: AppTextStyles.bodyStyle(
                              themeName,
                              fontSize: 12,
                              customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.38),
                            ),
                          ),
                        ],
                      ],
                    ),
                  )
                : ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    itemBuilder: (context, idx) {
                      final item = filtered[idx];
                      final timeStr = DateFormat('MMM d, HH:mm').format(item.timestamp);
                      final icon = _getMethodIcon(item.inputMethod);

                      return Dismissible(
                        key: Key(item.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          padding: const EdgeInsets.only(right: 22),
                          decoration: BoxDecoration(
                            color: danger.withValues(alpha: 0.22),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(Icons.delete_forever_rounded, color: danger),
                        ),
                        onDismissed: (_) {
                          provider.deleteHistory(item.id);
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(
                                backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
                                content: Text(
                                  "Deleted entry",
                                  style: AppTextStyles.bodyStyle(themeName, fontSize: 13),
                                ),
                                action: SnackBarAction(
                                  label: "UNDO",
                                  textColor: accent,
                                  onPressed: () => provider.restoreHistory(item),
                                ),
                              ),
                            );
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: AppTheme.getSurfaceColor(themeName, alpha: 0.85),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                HapticHelper.triggerMediumImpact();
                                provider.loadFromHistory(item);
                                provider.setTab(0);
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(12),
                                        color: accent.withValues(alpha: 0.12),
                                      ),
                                      child: Icon(icon, color: accent, size: 19),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.expression,
                                            style: AppTextStyles.monoStyle(
                                              themeName,
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.w500,
                                              customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.82),
                                            ),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            "= ${item.result}",
                                            style: AppTextStyles.displayStyle(
                                              themeName,
                                              fontSize: 16.5,
                                              fontWeight: FontWeight.w700,
                                              customColor: secondary,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          timeStr,
                                          style: AppTextStyles.bodyStyle(
                                            themeName,
                                            fontSize: 10,
                                            customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.45),
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        InkWell(
                                          onTap: () {
                                            HapticHelper.triggerLightImpact();
                                            Clipboard.setData(ClipboardData(text: item.result));
                                            ScaffoldMessenger.of(context)
                                              ..hideCurrentSnackBar()
                                              ..showSnackBar(
                                                SnackBar(
                                                  backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
                                                  duration: const Duration(milliseconds: 1200),
                                                  content: Text(
                                                    "Copied ${item.result}",
                                                    style: AppTextStyles.bodyStyle(themeName, fontSize: 13),
                                                  ),
                                                ),
                                              );
                                          },
                                          borderRadius: BorderRadius.circular(8),
                                          child: Padding(
                                            padding: const EdgeInsets.all(4),
                                            child: Icon(
                                              Icons.copy_rounded,
                                              size: 15,
                                              color: AppTheme.getSubtleTextColor(themeName, alpha: 0.5),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 220.ms, delay: ((idx.clamp(0, 8)) * 30).ms)
                          .slideX(begin: 0.05, end: 0, duration: 220.ms);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
