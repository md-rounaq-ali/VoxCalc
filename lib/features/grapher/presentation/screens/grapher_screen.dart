import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../../core/utils/math_parser.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';

/// Interactive gesture-driven 2D algebraic graph plotter with asymptote handling,
/// adaptive grid scaling, preset curves, zoom controls, and live syntax validation.
class GrapherScreen extends StatefulWidget {
  const GrapherScreen({super.key});

  @override
  State<GrapherScreen> createState() => _GrapherScreenState();
}

class _GrapherScreenState extends State<GrapherScreen> {
  final TextEditingController _formulaController = TextEditingController(text: "sin(x)");
  static final ShuntingYardParser _parser = ShuntingYardParser();

  static const List<String> _presets = [
    "sin(x)",
    "cos(x)",
    "x^2",
    "x^3 - 3x",
    "1/x",
    "tan(x)",
    "sqrt(x)",
    "abs(x)",
    "log(x)",
  ];

  Offset _panOffset = Offset.zero;
  double _zoomScale = 40.0;
  double _startZoomScale = 40.0;
  Offset _lastFocalPoint = Offset.zero;

  Expression? _parsedExpression;
  bool _isValid = true;

  @override
  void initState() {
    super.initState();
    _compileExpression(_formulaController.text);
  }

  @override
  void dispose() {
    _formulaController.dispose();
    super.dispose();
  }

  void _compileExpression(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      _parsedExpression = null;
      _isValid = true;
      return;
    }

    try {
      final sanitized = MathParser.sanitizeForParser(
        trimmed,
        preserveVariableX: true,
      );
      _parsedExpression = _parser.parse(sanitized);
      _isValid = true;
    } catch (_) {
      _parsedExpression = null;
      _isValid = false;
    }
  }

  void _resetView() {
    HapticHelper.triggerMediumImpact();
    setState(() {
      _panOffset = Offset.zero;
      _zoomScale = 40.0;
    });
  }

  void _zoomBy(double factor) {
    HapticHelper.triggerLightImpact();
    setState(() {
      _zoomScale = (_zoomScale * factor).clamp(8.0, 200.0);
    });
  }

  void _applyPreset(String expr) {
    HapticHelper.triggerLightImpact();
    setState(() {
      _formulaController.text = expr;
      _compileExpression(expr);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);
    final danger = AppTheme.getDangerColor(themeName);
    final success = AppTheme.getSuccessColor(themeName);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Column(
        children: [
          // 1. Formula Input Bar with Live Status Badge
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.getSurfaceColor(themeName, alpha: 0.88),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _isValid
                          ? AppTheme.getBorderSide(themeName).color
                          : danger.withValues(alpha: 0.65),
                      width: 1.1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        "y =",
                        style: AppTextStyles.displayStyle(
                          themeName,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          customColor: accent,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _formulaController,
                          onChanged: (val) => setState(() => _compileExpression(val)),
                          style: AppTextStyles.monoStyle(
                            themeName,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                          decoration: InputDecoration(
                            hintText: "e.g. x^2 - 4 or sin(x)",
                            hintStyle: TextStyle(
                              color: AppTheme.getSubtleTextColor(themeName, alpha: 0.4),
                              fontSize: 13.5,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _formulaController.text.trim().isEmpty
                              ? AppTheme.getSubtleTextColor(themeName, alpha: 0.25)
                              : (_isValid ? success : danger),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(Icons.my_location_rounded, color: accent, size: 21),
                tooltip: "Reset View",
                onPressed: _resetView,
                style: IconButton.styleFrom(
                  backgroundColor: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
                  side: AppTheme.getBorderSide(themeName),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. Quick Preset Function Chips
          SizedBox(
            height: 32,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _presets.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                final preset = _presets[idx];
                final active = _formulaController.text.trim() == preset;
                return ChoiceChip(
                  label: Text(preset),
                  selected: active,
                  onSelected: (_) => _applyPreset(preset),
                  selectedColor: accent,
                  backgroundColor: AppTheme.getSurfaceColor(themeName, alpha: 0.65),
                  side: BorderSide(
                    color: active ? accent : AppTheme.getBorderSide(themeName).color,
                  ),
                  labelStyle: AppTextStyles.monoStyle(
                    themeName,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    customColor: active
                        ? AppTheme.getOnAccentColor(accent)
                        : AppTheme.getSubtleTextColor(themeName, alpha: 0.82),
                  ),
                  showCheckmark: false,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // 3. Interactive Coordinate Viewport
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppTheme.getSurfaceColor(themeName, alpha: 0.90),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
                ),
                child: Stack(
                  children: [
                    GestureDetector(
                      onDoubleTap: _resetView,
                      onScaleStart: (details) {
                        _lastFocalPoint = details.localFocalPoint;
                        _startZoomScale = _zoomScale;
                      },
                      onScaleUpdate: (details) {
                        setState(() {
                          final Offset delta = details.localFocalPoint - _lastFocalPoint;
                          _panOffset += delta;
                          _lastFocalPoint = details.localFocalPoint;

                          // Cumulative scale relative to onScaleStart (fixes exponential zoom bug)
                          _zoomScale = (_startZoomScale * details.scale).clamp(8.0, 200.0);
                        });
                      },
                      child: CustomPaint(
                        painter: _GraphPainter(
                          parsedExp: _parsedExpression,
                          panOffset: _panOffset,
                          zoomScale: _zoomScale,
                          themeName: themeName,
                          accentColor: accent,
                          secondaryAccent: secondary,
                        ),
                        size: Size.infinite,
                      ),
                    ),

                    // Syntax warning chip when invalid
                    if (!_isValid && _formulaController.text.trim().isNotEmpty)
                      Positioned(
                        top: 12,
                        left: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: danger.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: danger.withValues(alpha: 0.45)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.error_outline_rounded, size: 14, color: danger),
                              const SizedBox(width: 5),
                              Text(
                                "Invalid expression",
                                style: AppTextStyles.bodyStyle(
                                  themeName,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  customColor: danger,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Floating Zoom Controls (for desktop/web & one-handed mobile use)
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Column(
                        children: [
                          _zoomBtn(
                            icon: Icons.add_rounded,
                            tooltip: "Zoom In",
                            themeName: themeName,
                            accent: accent,
                            onTap: () => _zoomBy(1.25),
                          ),
                          const SizedBox(height: 6),
                          _zoomBtn(
                            icon: Icons.remove_rounded,
                            tooltip: "Zoom Out",
                            themeName: themeName,
                            accent: accent,
                            onTap: () => _zoomBy(0.8),
                          ),
                        ],
                      ),
                    ),

                    // Subtle Scale Readout Badge
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.getElevatedSurfaceColor(themeName)
                              .withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
                        ),
                        child: Text(
                          "${(_zoomScale / 40.0).toStringAsFixed(1)}×  •  Drag / Pinch",
                          style: AppTextStyles.monoStyle(
                            themeName,
                            fontSize: 10,
                            customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.65),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _zoomBtn({
    required IconData icon,
    required String tooltip,
    required String themeName,
    required Color accent,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppTheme.getElevatedSurfaceColor(themeName).withValues(alpha: 0.88),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
          ),
          child: Icon(icon, size: 18, color: accent),
        ),
      ),
    );
  }
}

class _GraphPainter extends CustomPainter {
  final Expression? parsedExp;
  final Offset panOffset;
  final double zoomScale;
  final String themeName;
  final Color accentColor;
  final Color secondaryAccent;

  _GraphPainter({
    required this.parsedExp,
    required this.panOffset,
    required this.zoomScale,
    required this.themeName,
    required this.accentColor,
    required this.secondaryAccent,
  });

  double _pickUnitStep(double pxPerUnit) {
    if (pxPerUnit >= 90) return 0.5;
    if (pxPerUnit >= 32) return 1.0;
    if (pxPerUnit >= 16) return 2.0;
    return 5.0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double midX = size.width / 2 + panOffset.dx;
    final double midY = size.height / 2 + panOffset.dy;
    final double unitStep = _pickUnitStep(zoomScale);
    final double pxStep = unitStep * zoomScale;

    final Color textColor = AppTheme.getTextColor(themeName);
    final Paint axisPaint = Paint()
      ..color = textColor.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;

    final Paint gridPaint = Paint()
      ..color = textColor.withValues(alpha: AppTheme.isLight(themeName) ? 0.08 : 0.06)
      ..strokeWidth = 0.8;

    // 1. Pixel-accurate Grid & Axis Labels
    final int firstXIdx = ((0 - midX) / pxStep).ceil();
    final int lastXIdx = ((size.width - midX) / pxStep).floor();

    final TextPainter tp = TextPainter(textDirection: TextDirection.ltr);
    final labelStyle = TextStyle(
      color: textColor.withValues(alpha: 0.48),
      fontSize: 9.5,
      fontWeight: FontWeight.w500,
    );

    for (int i = firstXIdx; i <= lastXIdx; i++) {
      final double x = midX + i * pxStep;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      if (i != 0) {
        final double val = i * unitStep;
        tp.text = TextSpan(text: MathParser.formatNumber(val, maxDecimals: 2), style: labelStyle);
        tp.layout();
        final double labelY = (midY + 5).clamp(4.0, size.height - tp.height - 4.0);
        tp.paint(canvas, Offset(x - tp.width / 2, labelY));
      }
    }

    final int firstYIdx = ((midY - size.height) / pxStep).ceil();
    final int lastYIdx = (midY / pxStep).floor();

    for (int i = firstYIdx; i <= lastYIdx; i++) {
      final double y = midY - i * pxStep;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      if (i != 0) {
        final double val = i * unitStep;
        tp.text = TextSpan(text: MathParser.formatNumber(val, maxDecimals: 2), style: labelStyle);
        tp.layout();
        final double labelX = (midX + 6).clamp(4.0, size.width - tp.width - 4.0);
        tp.paint(canvas, Offset(labelX, y - tp.height / 2));
      }
    }

    // 2. Main X & Y Axes
    if (midY >= 0 && midY <= size.height) {
      canvas.drawLine(Offset(0, midY), Offset(size.width, midY), axisPaint);
    }
    if (midX >= 0 && midX <= size.width) {
      canvas.drawLine(Offset(midX, 0), Offset(midX, size.height), axisPaint);
    }

    // Origin marker
    if (midX >= -6 && midX <= size.width + 6 && midY >= -6 && midY <= size.height + 6) {
      canvas.drawCircle(Offset(midX, midY), 3.0, Paint()..color = secondaryAccent.withValues(alpha: 0.7));
    }

    // 3. Plot Function Curve with Asymptote Discontinuity Detection
    final exp = parsedExp;
    if (exp == null) return;

    final ContextModel cm = ContextModel()
      ..bindVariable(Variable('pi'), Number(math.pi))
      ..bindVariable(Variable('e'), Number(math.e));
    final Variable xVar = Variable('x');

    final Paint curvePaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Paint glowPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.28)
      ..strokeWidth = 6.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.5);

    final Path curvePath = Path();
    bool hasStartedSegment = false;
    bool hasAnyPoint = false;
    double? lastY;
    final double minBoundY = -size.height;
    final double maxBoundY = size.height * 2;

    for (double screenX = 0; screenX <= size.width; screenX += 1.5) {
      final double xVal = (screenX - midX) / zoomScale;
      try {
        cm.bindVariable(xVar, Number(xVal));
        final double yVal = exp.evaluate(EvaluationType.REAL, cm);
        if (!yVal.isFinite || yVal.isNaN) {
          hasStartedSegment = false;
          lastY = null;
          continue;
        }

        final double screenY = midY - (yVal * zoomScale);
        if (screenY < minBoundY || screenY > maxBoundY) {
          hasStartedSegment = false;
          lastY = null;
          continue;
        }

        // Break path across vertical asymptotes (e.g. tan(x), 1/x)
        if (!hasStartedSegment || (lastY != null && (screenY - lastY).abs() > size.height * 0.9)) {
          curvePath.moveTo(screenX, screenY);
          hasStartedSegment = true;
        } else {
          curvePath.lineTo(screenX, screenY);
        }
        hasAnyPoint = true;
        lastY = screenY;
      } catch (_) {
        hasStartedSegment = false;
        lastY = null;
      }
    }

    if (hasAnyPoint) {
      canvas.drawPath(curvePath, glowPaint);
      canvas.drawPath(curvePath, curvePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GraphPainter oldDelegate) {
    return oldDelegate.parsedExp != parsedExp ||
        oldDelegate.panOffset != panOffset ||
        oldDelegate.zoomScale != zoomScale ||
        oldDelegate.themeName != themeName ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.secondaryAccent != secondaryAccent;
  }
}
