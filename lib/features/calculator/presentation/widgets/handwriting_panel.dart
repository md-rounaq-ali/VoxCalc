import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../providers/calc_provider.dart';
import 'custom_scaffold.dart';

/// Standalone screen route wrapping the Handwriting Canvas with a branded app bar.
class HandwritingScreen extends StatelessWidget {
  const HandwritingScreen({super.key});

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
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: accent),
          onPressed: () {
            HapticHelper.triggerLightImpact();
            Navigator.pop(context);
          },
        ),
        title: Text(
          "HANDWRITING CANVAS",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.4,
          ),
        ),
      ),
      body: const HandwritingPanel(openKeypadOnSolve: true),
    );
  }
}

/// Interactive touch-drawing handwriting canvas with offline geometric stroke recognition.
class HandwritingPanel extends StatefulWidget {
  final bool openKeypadOnSolve;

  const HandwritingPanel({super.key, this.openKeypadOnSolve = false});

  @override
  State<HandwritingPanel> createState() => _HandwritingPanelState();
}

class _HandwritingPanelState extends State<HandwritingPanel> {
  final List<List<Offset>> _strokes = [];
  final List<List<Offset>> _undoneStrokes = [];

  bool _isScanning = false;
  String? _lastDecoded;

  void _clearCanvas() {
    HapticHelper.triggerMediumImpact();
    setState(() {
      _strokes.clear();
      _undoneStrokes.clear();
      _lastDecoded = null;
    });
  }

  void _undoStroke() {
    if (_strokes.isEmpty) return;
    HapticHelper.triggerLightImpact();
    setState(() {
      _undoneStrokes.add(_strokes.removeLast());
    });
  }

  void _redoStroke() {
    if (_undoneStrokes.isEmpty) return;
    HapticHelper.triggerLightImpact();
    setState(() {
      _strokes.add(_undoneStrokes.removeLast());
    });
  }

  Future<void> _scanAndSolve(CalcProvider provider) async {
    if (_strokes.isEmpty || _isScanning) return;

    HapticHelper.triggerMediumImpact();
    setState(() {
      _isScanning = true;
      _lastDecoded = null;
    });

    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;

    final String decodedEquation = _parseStrokesOffline();
    provider.inputHandwrittenMath(decodedEquation);

    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);

    setState(() {
      _isScanning = false;
      _lastDecoded = "$decodedEquation  =  ${provider.result}";
    });

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              Icon(Icons.auto_fix_high_rounded, color: accent, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  "Decoded: $decodedEquation → ${provider.result}",
                  style: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          action: widget.openKeypadOnSolve
              ? SnackBarAction(
                  label: "KEYPAD",
                  textColor: accent,
                  onPressed: () {
                    provider.setTab(0);
                    Navigator.of(context).pop();
                  },
                )
              : null,
        ),
      );
  }

  String _parseStrokesOffline() {
    if (_strokes.isEmpty) return "0";

    final List<_StrokeInfo> strokeInfos = [];
    for (final stroke in _strokes) {
      if (stroke.isEmpty) continue;

      double minX = stroke.first.dx;
      double maxX = stroke.first.dx;
      double minY = stroke.first.dy;
      double maxY = stroke.first.dy;

      for (final p in stroke) {
        if (p.dx < minX) minX = p.dx;
        if (p.dx > maxX) maxX = p.dx;
        if (p.dy < minY) minY = p.dy;
        if (p.dy > maxY) maxY = p.dy;
      }

      strokeInfos.add(_StrokeInfo(
        points: stroke,
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
      ));
    }

    if (strokeInfos.isEmpty) return "0";

    strokeInfos.sort((a, b) => a.centerX.compareTo(b.centerX));

    final List<List<_StrokeInfo>> characterGroups = [];
    for (final stroke in strokeInfos) {
      if (characterGroups.isEmpty) {
        characterGroups.add([stroke]);
      } else {
        final lastGroup = characterGroups.last;
        final double groupMaxX =
            lastGroup.map((s) => s.maxX).reduce((a, b) => a > b ? a : b);
        final double groupMinX =
            lastGroup.map((s) => s.minX).reduce((a, b) => a < b ? a : b);
        final bool overlapsHorizontally =
            stroke.minX <= groupMaxX && stroke.maxX >= groupMinX;
        final double distance = stroke.minX - groupMaxX;

        if (overlapsHorizontally || distance < 26.0) {
          lastGroup.add(stroke);
        } else {
          characterGroups.add([stroke]);
        }
      }
    }

    final StringBuffer decoded = StringBuffer();
    for (final group in characterGroups) {
      decoded.write(_classifyCharacterGroup(group));
    }

    final result = decoded.toString();
    return result.isEmpty ? "0" : result;
  }

  String _classifyCharacterGroup(List<_StrokeInfo> group) {
    if (group.isEmpty) return "";

    final double minX = group.map((s) => s.minX).reduce((a, b) => a < b ? a : b);
    final double maxX = group.map((s) => s.maxX).reduce((a, b) => a > b ? a : b);
    final double minY = group.map((s) => s.minY).reduce((a, b) => a < b ? a : b);
    final double maxY = group.map((s) => s.maxY).reduce((a, b) => a > b ? a : b);

    final double width = (maxX - minX) == 0 ? 1 : (maxX - minX);
    final double height = (maxY - minY) == 0 ? 1 : (maxY - minY);
    final double centerX = minX + (width / 2);
    final double centerY = minY + (height / 2);
    final double aspectRatio = width / height;

    // 3-stroke division symbol '÷' (horizontal bar + two dots)
    if (group.length == 3) {
      final sorted = [...group]..sort((a, b) => b.width.compareTo(a.width));
      final bar = sorted.first;
      final d1 = sorted[1];
      final d2 = sorted[2];
      if (bar.width > bar.height * 2 &&
          d1.width < bar.width * 0.4 &&
          d2.width < bar.width * 0.4) {
        return "÷";
      }
    }

    // 2-stroke symbols (+, ×, 5, 7)
    if (group.length == 2) {
      final s1 = group[0];
      final s2 = group[1];
      final bool overlapX = s1.minX <= s2.maxX && s1.maxX >= s2.minX;
      final bool overlapY = s1.minY <= s2.maxY && s1.maxY >= s2.minY;
      if (overlapX && overlapY) {
        final bool s1Vertical = s1.height > s1.width * 1.45;
        final bool s2Vertical = s2.height > s2.width * 1.45;
        if (s1Vertical != s2Vertical) {
          return "+";
        }
        return "×";
      }
      return "5";
    }

    final s = group[0];

    if (aspectRatio > 1.75 && height < 28) return "-";
    if (aspectRatio < 0.35) return "1";

    final Offset start = s.points.first;
    final Offset end = s.points.last;
    final double startEndDist = (start - end).distance;
    final bool isLoop = startEndDist < height * 0.45;

    if (isLoop) {
      if (aspectRatio > 0.6 && aspectRatio < 1.4) {
        if (s.points.length > 20) {
          final double midY = s.points[s.points.length ~/ 2].dy;
          if ((midY - centerY).abs() < height * 0.15) return "8";
        }
        return "0";
      }
      return "8";
    }

    if (aspectRatio > 0.7) {
      if (start.dy < centerY && end.dy > centerY) {
        return end.dx < centerX ? "2" : "3";
      }
      return "7";
    }

    if (height > width * 1.2) {
      return start.dy > centerY ? "9" : "5";
    }

    return "5";
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);
    final danger = AppTheme.getDangerColor(themeName);
    final disabledFg = AppTheme.getSubtleTextColor(themeName, alpha: 0.38);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Column(
        children: [
          // 1. Controls Toolbar
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Sketch digits & operators (+ − × ÷)",
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.72),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (_lastDecoded != null)
                      Text(
                        "Last: $_lastDecoded",
                        style: AppTextStyles.monoStyle(
                          themeName,
                          fontSize: 11.5,
                          customColor: accent,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.undo_rounded,
                  color: _strokes.isEmpty ? disabledFg : accent,
                  size: 20,
                ),
                tooltip: "Undo",
                onPressed: _strokes.isEmpty ? null : _undoStroke,
              ),
              IconButton(
                icon: Icon(
                  Icons.redo_rounded,
                  color: _undoneStrokes.isEmpty ? disabledFg : accent,
                  size: 20,
                ),
                tooltip: "Redo",
                onPressed: _undoneStrokes.isEmpty ? null : _redoStroke,
              ),
              IconButton(
                icon: Icon(
                  Icons.delete_outline_rounded,
                  color: _strokes.isEmpty ? disabledFg : danger,
                  size: 20,
                ),
                tooltip: "Clear Canvas",
                onPressed: _strokes.isEmpty ? null : _clearCanvas,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 2. Dot-Grid Drawing Surface
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.fromBorderSide(
                          AppTheme.getBorderSide(themeName, active: _isScanning),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: GestureDetector(
                          onPanStart: _isScanning
                              ? null
                              : (details) {
                                  HapticHelper.triggerSelectionClick();
                                  setState(() {
                                    _strokes.add([details.localPosition]);
                                    _undoneStrokes.clear();
                                  });
                                },
                          onPanUpdate: _isScanning
                              ? null
                              : (details) {
                                  if (_strokes.isEmpty) return;
                                  setState(() {
                                    _strokes.last.add(details.localPosition);
                                  });
                                },
                          child: CustomPaint(
                            painter: _CanvasPainter(
                              strokes: _strokes,
                              strokeColor: accent,
                              dotColor: AppTheme.getTextColor(themeName)
                                  .withValues(alpha: 0.08),
                            ),
                            size: Size.infinite,
                          ),
                        ),
                      ),
                    ),

                    if (_strokes.isEmpty && !_isScanning)
                      IgnorePointer(
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.draw_rounded,
                                size: 42,
                                color: AppTheme.getSubtleTextColor(themeName, alpha: 0.22),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Draw your equation here",
                                style: AppTextStyles.bodyStyle(
                                  themeName,
                                  fontSize: 13.5,
                                  customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.35),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Accurate full-height scanning laser overlay
                    if (_isScanning) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppTheme.getElevatedSurfaceColor(themeName)
                                  .withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: accent.withValues(alpha: 0.4)),
                            ),
                            child: Text(
                              "ANALYZING STROKES...",
                              style: AppTextStyles.labelStyle(
                                themeName,
                                fontSize: 11,
                                customColor: accent,
                              ),
                            ),
                          ),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 1100),
                        builder: (context, t, child) {
                          return Positioned(
                            top: t * (constraints.maxHeight - 4),
                            left: 12,
                            right: 12,
                            child: child!,
                          );
                        },
                        child: Container(
                          height: 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            gradient: LinearGradient(
                              colors: [Colors.transparent, accent, secondary, Colors.transparent],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withValues(alpha: 0.7),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // 3. Action Buttons Row
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _strokes.isEmpty || _isScanning
                        ? null
                        : () => _scanAndSolve(provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: AppTheme.getOnAccentColor(accent),
                      disabledBackgroundColor: accent.withValues(alpha: 0.16),
                      disabledForegroundColor: disabledFg,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: _strokes.isEmpty ? 0 : 4,
                      shadowColor: accent.withValues(alpha: 0.35),
                    ),
                    icon: const Icon(Icons.analytics_rounded, size: 20),
                    label: Text(
                      _isScanning ? "SCANNING..." : "SCAN & SOLVE",
                      style: AppTextStyles.labelStyle(
                        themeName,
                        fontSize: 12.5,
                        customColor: _strokes.isEmpty || _isScanning
                            ? disabledFg
                            : AppTheme.getOnAccentColor(accent),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.openKeypadOnSolve && _lastDecoded != null) ...[
                const SizedBox(width: 10),
                SizedBox(
                  height: 52,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      provider.setTab(0);
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: accent.withValues(alpha: 0.45)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: Icon(Icons.keyboard_rounded, color: accent, size: 18),
                    label: Text(
                      "KEYPAD",
                      style: AppTextStyles.labelStyle(themeName, fontSize: 11, customColor: accent),
                    ),
                  ),
                ).animate().fadeIn(duration: 200.ms),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CanvasPainter extends CustomPainter {
  final List<List<Offset>> strokes;
  final Color strokeColor;
  final Color dotColor;

  _CanvasPainter({
    required this.strokes,
    required this.strokeColor,
    required this.dotColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Precision dot grid
    final Paint dotPaint = Paint()..color = dotColor;
    const double spacing = 26.0;
    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.3, dotPaint);
      }
    }

    final Paint paint = Paint()
      ..color = strokeColor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4.6
      ..style = PaintingStyle.stroke;

    final Paint glowPaint = Paint()
      ..color = strokeColor.withValues(alpha: 0.30)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 9.0
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4.0);

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 3.0, Paint()..color = strokeColor);
        continue;
      }
      final Path path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length; i++) {
        path.lineTo(stroke[i].dx, stroke[i].dy);
      }
      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) => true;
}

class _StrokeInfo {
  final List<Offset> points;
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;

  _StrokeInfo({
    required this.points,
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
  });

  double get width => maxX - minX;
  double get height => maxY - minY;
  double get centerX => minX + (width / 2);
}
