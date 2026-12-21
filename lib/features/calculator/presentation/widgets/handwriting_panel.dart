import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../../core/utils/math_ocr_normalizer.dart';
import '../../../../core/utils/stroke_recognizer.dart';
import '../../data/services/handwriting_ocr.dart';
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

/// Interactive touch-drawing handwriting canvas powered by offline Google ML Kit OCR
/// on mobile with an improved geometric stroke recognizer fallback on Web/desktop.
class HandwritingPanel extends StatefulWidget {
  final bool openKeypadOnSolve;

  const HandwritingPanel({super.key, this.openKeypadOnSolve = false});

  @override
  State<HandwritingPanel> createState() => _HandwritingPanelState();
}

class _HandwritingPanelState extends State<HandwritingPanel> {
  final List<List<Offset>> _strokes = [];
  final List<List<Offset>> _undoneStrokes = [];
  final TextEditingController _decodedController = TextEditingController();

  bool _isScanning = false;
  String? _decodedEquation;
  String? _solvedResult;
  String _engineUsed = kIsWeb ? "STROKE" : "ML KIT";
  bool _hasError = false;

  @override
  void dispose() {
    _decodedController.dispose();
    super.dispose();
  }

  void _clearCanvas() {
    HapticHelper.triggerMediumImpact();
    setState(() {
      _strokes.clear();
      _undoneStrokes.clear();
      _decodedEquation = null;
      _solvedResult = null;
      _hasError = false;
      _decodedController.clear();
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
      _hasError = false;
    });

    // 1. Try offline Google ML Kit OCR first (Android / iOS)
    String? recognized = await recognizeStrokesWithMlKit(_strokes);
    String engine = "ML KIT";

    // 2. Fallback to improved geometric stroke recognizer (Web / desktop / empty OCR)
    if (recognized == null || recognized.trim().isEmpty) {
      final raw = StrokeRecognizer.recognize(_strokes);
      recognized = MathOcrNormalizer.normalize(raw, aggressiveDigitFix: false);
      if (recognized.isEmpty) recognized = raw;
      engine = "STROKE";
    }

    if (!mounted) return;

    final cleaned = recognized.trim();
    if (cleaned.isEmpty) {
      setState(() {
        _isScanning = false;
        _decodedEquation = null;
        _solvedResult = "Could not recognize equation. Try writing larger with clear gaps.";
        _hasError = true;
        _engineUsed = engine;
      });
      return;
    }

    provider.inputHandwrittenMath(cleaned);

    setState(() {
      _isScanning = false;
      _decodedEquation = cleaned;
      _decodedController.text = cleaned;
      _solvedResult = provider.result;
      _hasError = provider.hasError;
      _engineUsed = engine;
    });
  }

  void _reEvaluateEdited(CalcProvider provider) {
    final text = _decodedController.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    provider.inputHandwrittenMath(text);
    setState(() {
      _decodedEquation = text;
      _solvedResult = provider.result;
      _hasError = provider.hasError;
    });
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
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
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
                      "Write digits & operators (+ − × ÷)",
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.78),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      kIsWeb
                          ? "Leave clear gaps between symbols"
                          : "Offline Google ML Kit Handwriting OCR",
                      style: AppTextStyles.bodyStyle(
                        themeName,
                        fontSize: 10.5,
                        customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.48),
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
                  color: _strokes.isEmpty && _decodedEquation == null
                      ? disabledFg
                      : danger,
                  size: 20,
                ),
                tooltip: "Clear Canvas",
                onPressed: _strokes.isEmpty && _decodedEquation == null
                    ? null
                    : _clearCanvas,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 2. Smooth Dot-Grid Drawing Surface
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        color: AppTheme.getSurfaceColor(themeName),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.fromBorderSide(
                          AppTheme.getBorderSide(themeName, active: _isScanning),
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(22),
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
                                "Write an equation like  7 + 7",
                                style: AppTextStyles.bodyStyle(
                                  themeName,
                                  fontSize: 13.5,
                                  customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.36),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    if (_isScanning) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.05),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppTheme.getElevatedSurfaceColor(themeName),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: accent.withValues(alpha: 0.35)),
                            ),
                            child: Text(
                              "RECOGNIZING...",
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
                        duration: const Duration(milliseconds: 900),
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
                          ),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ),

          // 3. Inline Editable Recognized Result Card (never overlaps buttons!)
          if (_decodedEquation != null || _solvedResult != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
              decoration: BoxDecoration(
                color: AppTheme.getSurfaceColor(themeName),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _hasError
                      ? danger.withValues(alpha: 0.45)
                      : accent.withValues(alpha: 0.35),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "DECODED",
                              style: AppTextStyles.labelStyle(
                                themeName,
                                fontSize: 9,
                                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: accent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                _engineUsed,
                                style: AppTextStyles.labelStyle(
                                  themeName,
                                  fontSize: 8,
                                  customColor: accent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (_decodedEquation != null)
                          TextField(
                            controller: _decodedController,
                            onSubmitted: (_) => _reEvaluateEdited(provider),
                            style: AppTextStyles.monoStyle(
                              themeName,
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(vertical: 4),
                              border: InputBorder.none,
                            ),
                          ),
                        if (_solvedResult != null)
                          Text(
                            _decodedEquation != null ? "= $_solvedResult" : _solvedResult!,
                            style: AppTextStyles.displayStyle(
                              themeName,
                              fontSize: _decodedEquation != null ? 20 : 12.5,
                              fontWeight: FontWeight.w700,
                              customColor: _hasError ? danger : accent,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (_decodedEquation != null)
                    IconButton(
                      tooltip: "Re-evaluate edited expression",
                      icon: Icon(Icons.check_circle_rounded, color: accent),
                      onPressed: () => _reEvaluateEdited(provider),
                    ),
                ],
              ),
            ).animate().fadeIn(duration: 180.ms).slideY(begin: 0.08, end: 0),
          ],

          const SizedBox(height: 12),

          // 4. Action Buttons Row
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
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
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.auto_fix_high_rounded, size: 19),
                    label: Text(
                      _isScanning ? "SCANNING..." : "SCAN & SOLVE",
                      style: AppTextStyles.labelStyle(
                        themeName,
                        fontSize: 12,
                        customColor: _strokes.isEmpty || _isScanning
                            ? disabledFg
                            : AppTheme.getOnAccentColor(accent),
                      ),
                    ),
                  ),
                ),
              ),
              if (widget.openKeypadOnSolve && _decodedEquation != null) ...[
                const SizedBox(width: 10),
                SizedBox(
                  height: 50,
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
                ),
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
    final Paint dotPaint = Paint()..color = dotColor;
    const double spacing = 26.0;
    for (double x = spacing; x < size.width; x += spacing) {
      for (double y = spacing; y < size.height; y += spacing) {
        canvas.drawCircle(Offset(x, y), 1.25, dotPaint);
      }
    }

    final Paint paint = Paint()
      ..color = strokeColor
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4.6
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    final Paint glowPaint = Paint()
      ..color = strokeColor.withValues(alpha: 0.22)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 8.5
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 2.8, Paint()..color = strokeColor);
        continue;
      }

      // Smooth quadratic Bézier curve through midpoints
      final Path path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
      for (int i = 1; i < stroke.length - 1; i++) {
        final mid = Offset(
          (stroke[i].dx + stroke[i + 1].dx) / 2,
          (stroke[i].dy + stroke[i + 1].dy) / 2,
        );
        path.quadraticBezierTo(stroke[i].dx, stroke[i].dy, mid.dx, mid.dy);
      }
      path.lineTo(stroke.last.dx, stroke.last.dy);

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CanvasPainter oldDelegate) => true;
}
