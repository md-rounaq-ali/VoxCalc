import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../../core/utils/math_parser.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';

/// Step-by-step equation solver wizards for Quadratics, 2×2 Linear Systems, and 2×2 Matrices.
class SolverScreen extends StatefulWidget {
  const SolverScreen({super.key});

  @override
  State<SolverScreen> createState() => _SolverScreenState();
}

class _SolverScreenState extends State<SolverScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Quadratic parameters
  final TextEditingController _quadA = TextEditingController(text: "1");
  final TextEditingController _quadB = TextEditingController(text: "-5");
  final TextEditingController _quadC = TextEditingController(text: "6");
  String _quadSolution = "";

  // Linear system parameters (2x2 Cramer's rule)
  final TextEditingController _linA1 = TextEditingController(text: "2");
  final TextEditingController _linB1 = TextEditingController(text: "1");
  final TextEditingController _linC1 = TextEditingController(text: "8");
  final TextEditingController _linA2 = TextEditingController(text: "1");
  final TextEditingController _linB2 = TextEditingController(text: "-1");
  final TextEditingController _linC2 = TextEditingController(text: "1");
  String _linSolution = "";

  // Matrix parameters
  final TextEditingController _m00 = TextEditingController(text: "3");
  final TextEditingController _m01 = TextEditingController(text: "4");
  final TextEditingController _m10 = TextEditingController(text: "1");
  final TextEditingController _m11 = TextEditingController(text: "2");
  String _matSolution = "";

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _solveQuadratic(triggerHaptic: false);
    _solveLinear(triggerHaptic: false);
    _solveMatrix(triggerHaptic: false);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _quadA.dispose();
    _quadB.dispose();
    _quadC.dispose();
    _linA1.dispose();
    _linB1.dispose();
    _linC1.dispose();
    _linA2.dispose();
    _linB2.dispose();
    _linC2.dispose();
    _m00.dispose();
    _m01.dispose();
    _m10.dispose();
    _m11.dispose();
    super.dispose();
  }

  String _fmt(double v) => MathParser.formatNumber(v, maxDecimals: 4);

  String _signedTerm(double v, String suffix, {bool isFirst = false}) {
    final absStr = _fmt(v.abs());
    if (isFirst) {
      if (v < 0) return "-$absStr$suffix";
      return "$absStr$suffix";
    }
    return v < 0 ? " - $absStr$suffix" : " + $absStr$suffix";
  }

  void _solveQuadratic({bool triggerHaptic = true}) {
    if (triggerHaptic) {
      FocusScope.of(context).unfocus();
      HapticHelper.triggerMediumImpact();
    }
    final double? a = double.tryParse(_quadA.text.trim());
    final double? b = double.tryParse(_quadB.text.trim());
    final double? c = double.tryParse(_quadC.text.trim());

    if (a == null || b == null || c == null || !a.isFinite || !b.isFinite || !c.isFinite) {
      setState(() => _quadSolution = "Error: Please enter valid numeric coefficients.");
      return;
    }
    if (a == 0) {
      setState(() => _quadSolution = "Error: Coefficient 'a' cannot be zero for a quadratic equation.");
      return;
    }

    final double disc = (b * b) - (4 * a * c);
    final eq = "${_signedTerm(a, 'x²', isFirst: true)}${_signedTerm(b, 'x')}${_signedTerm(c, '')} = 0";
    final StringBuffer steps = StringBuffer()
      ..writeln("Equation: $eq\n")
      ..writeln("Step 1 • Discriminant")
      ..writeln("  D = b² − 4ac")
      ..writeln("  D = (${_fmt(b)})² − 4(${_fmt(a)})(${_fmt(c)})")
      ..writeln("  D = ${_fmt(b * b)} − ${_fmt(4 * a * c)} = ${_fmt(disc)}\n");

    if (disc > 0) {
      final double sqrtD = math.sqrt(disc);
      final double root1 = (-b + sqrtD) / (2 * a);
      final double root2 = (-b - sqrtD) / (2 * a);
      steps
        ..writeln("Step 2 • Two Real Distinct Roots (D > 0)")
        ..writeln("  x = (−b ± √D) / 2a")
        ..writeln("  x₁ = (${_fmt(-b)} + ${_fmt(sqrtD)}) / ${_fmt(2 * a)} = ${_fmt(root1)}")
        ..writeln("  x₂ = (${_fmt(-b)} − ${_fmt(sqrtD)}) / ${_fmt(2 * a)} = ${_fmt(root2)}");
    } else if (disc == 0) {
      final double root = -b / (2 * a);
      steps
        ..writeln("Step 2 • One Repeated Real Root (D = 0)")
        ..writeln("  x = −b / 2a = ${_fmt(-b)} / ${_fmt(2 * a)} = ${_fmt(root)}");
    } else {
      final double realPart = -b / (2 * a);
      final double imagPart = (math.sqrt(-disc) / (2 * a)).abs();
      steps
        ..writeln("Step 2 • Complex Conjugate Roots (D < 0)")
        ..writeln("  x = (−b ± i√|D|) / 2a")
        ..writeln("  x₁ = ${_fmt(realPart)} + ${_fmt(imagPart)}i")
        ..writeln("  x₂ = ${_fmt(realPart)} − ${_fmt(imagPart)}i");
    }

    setState(() => _quadSolution = steps.toString().trimRight());
  }

  void _solveLinear({bool triggerHaptic = true}) {
    if (triggerHaptic) {
      FocusScope.of(context).unfocus();
      HapticHelper.triggerMediumImpact();
    }
    final double? a1 = double.tryParse(_linA1.text.trim());
    final double? b1 = double.tryParse(_linB1.text.trim());
    final double? c1 = double.tryParse(_linC1.text.trim());
    final double? a2 = double.tryParse(_linA2.text.trim());
    final double? b2 = double.tryParse(_linB2.text.trim());
    final double? c2 = double.tryParse(_linC2.text.trim());

    if ([a1, b1, c1, a2, b2, c2].any((v) => v == null || !v.isFinite)) {
      setState(() => _linSolution = "Error: Please enter valid numeric coefficients.");
      return;
    }

    final double d = (a1! * b2!) - (b1! * a2!);
    final double dx = (c1! * b2) - (b1 * c2!);
    final double dy = (a1 * c2) - (c1 * a2);

    final eq1 = "${_signedTerm(a1, 'x', isFirst: true)}${_signedTerm(b1, 'y')} = ${_fmt(c1)}";
    final eq2 = "${_signedTerm(a2, 'x', isFirst: true)}${_signedTerm(b2, 'y')} = ${_fmt(c2)}";

    final StringBuffer steps = StringBuffer()
      ..writeln("System:\n  (1) $eq1\n  (2) $eq2\n")
      ..writeln("Step 1 • Main Determinant (D)")
      ..writeln("  D = a₁b₂ − b₁a₂ = (${_fmt(a1)})(${_fmt(b2)}) − (${_fmt(b1)})(${_fmt(a2)}) = ${_fmt(d)}");

    if (d == 0) {
      if (dx == 0 && dy == 0) {
        steps.writeln("\nOutcome: Infinite Solutions (coincident lines).");
      } else {
        steps.writeln("\nOutcome: No Solution (parallel lines).");
      }
    } else {
      final double x = dx / d;
      final double y = dy / d;
      steps
        ..writeln("\nStep 2 • Cramer's Determinants")
        ..writeln("  Dₓ = c₁b₂ − b₁c₂ = ${_fmt(dx)}")
        ..writeln("  Dᵧ = a₁c₂ − c₁a₂ = ${_fmt(dy)}\n")
        ..writeln("Step 3 • Solution")
        ..writeln("  x = Dₓ / D = ${_fmt(dx)} / ${_fmt(d)} = ${_fmt(x)}")
        ..writeln("  y = Dᵧ / D = ${_fmt(dy)} / ${_fmt(d)} = ${_fmt(y)}");
    }

    setState(() => _linSolution = steps.toString().trimRight());
  }

  void _solveMatrix({bool triggerHaptic = true}) {
    if (triggerHaptic) {
      FocusScope.of(context).unfocus();
      HapticHelper.triggerMediumImpact();
    }
    final double? m00 = double.tryParse(_m00.text.trim());
    final double? m01 = double.tryParse(_m01.text.trim());
    final double? m10 = double.tryParse(_m10.text.trim());
    final double? m11 = double.tryParse(_m11.text.trim());

    if ([m00, m01, m10, m11].any((v) => v == null || !v.isFinite)) {
      setState(() => _matSolution = "Error: Please enter valid numeric entries.");
      return;
    }

    final double det = (m00! * m11!) - (m01! * m10!);
    final StringBuffer steps = StringBuffer()
      ..writeln("Matrix A:")
      ..writeln("  [ ${_fmt(m00).padLeft(6)}  ${_fmt(m01).padLeft(6)} ]")
      ..writeln("  [ ${_fmt(m10).padLeft(6)}  ${_fmt(m11).padLeft(6)} ]\n")
      ..writeln("Step 1 • Determinant")
      ..writeln("  det(A) = ad − bc = (${_fmt(m00)})(${_fmt(m11)}) − (${_fmt(m01)})(${_fmt(m10)}) = ${_fmt(det)}\n")
      ..writeln("Step 2 • Transpose (Aᵀ)")
      ..writeln("  [ ${_fmt(m00).padLeft(6)}  ${_fmt(m10).padLeft(6)} ]")
      ..writeln("  [ ${_fmt(m01).padLeft(6)}  ${_fmt(m11).padLeft(6)} ]\n");

    if (det == 0) {
      steps.writeln("Step 3 • Inverse (A⁻¹)\n  Non-existent (singular matrix, det = 0).");
    } else {
      final double invDet = 1 / det;
      steps
        ..writeln("Step 3 • Inverse (A⁻¹ = adj(A) / det)")
        ..writeln("  [ ${_fmt(m11 * invDet).padLeft(8)}  ${_fmt(-m01 * invDet).padLeft(8)} ]")
        ..writeln("  [ ${_fmt(-m10 * invDet).padLeft(8)}  ${_fmt(m00 * invDet).padLeft(8)} ]");
    }

    setState(() => _matSolution = steps.toString().trimRight());
  }

  void _copySolution(String text, String themeName) {
    if (text.isEmpty) return;
    HapticHelper.triggerLightImpact();
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
          duration: const Duration(milliseconds: 1400),
          content: Text(
            "Copied solution steps",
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
          "EQUATION SOLVER",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: accent,
          indicatorWeight: 2.5,
          labelColor: accent,
          unselectedLabelColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
          dividerColor: AppTheme.getDividerColor(themeName),
          labelStyle: AppTextStyles.bodyStyle(themeName, fontSize: 12.5, fontWeight: FontWeight.w700),
          tabs: const [
            Tab(text: "Quadratic"),
            Tab(text: "2×2 Linear"),
            Tab(text: "2×2 Matrix"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTabWrapper(
            themeName: themeName,
            accent: accent,
            formHint: "ax² + bx + c = 0",
            inputs: [
              Row(
                children: [
                  Expanded(child: _buildInputField("a", _quadA, themeName)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildInputField("b", _quadB, themeName)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildInputField("c", _quadC, themeName)),
                ],
              ),
            ],
            onSolve: _solveQuadratic,
            solutionText: _quadSolution,
          ),
          _buildTabWrapper(
            themeName: themeName,
            accent: accent,
            formHint: "a₁x + b₁y = c₁   •   a₂x + b₂y = c₂",
            inputs: [
              Row(
                children: [
                  Expanded(child: _buildInputField("a₁", _linA1, themeName)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildInputField("b₁", _linB1, themeName)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildInputField("c₁", _linC1, themeName)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildInputField("a₂", _linA2, themeName)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildInputField("b₂", _linB2, themeName)),
                  const SizedBox(width: 8),
                  Expanded(child: _buildInputField("c₂", _linC2, themeName)),
                ],
              ),
            ],
            onSolve: _solveLinear,
            solutionText: _linSolution,
          ),
          _buildTabWrapper(
            themeName: themeName,
            accent: accent,
            formHint: "2×2 Matrix A = [[a, b], [c, d]]",
            inputs: [
              Row(
                children: [
                  Expanded(child: _buildInputField("a (0,0)", _m00, themeName)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildInputField("b (0,1)", _m01, themeName)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(child: _buildInputField("c (1,0)", _m10, themeName)),
                  const SizedBox(width: 10),
                  Expanded(child: _buildInputField("d (1,1)", _m11, themeName)),
                ],
              ),
            ],
            onSolve: _solveMatrix,
            solutionText: _matSolution,
          ),
        ],
      ),
    );
  }

  Widget _buildTabWrapper({
    required String themeName,
    required Color accent,
    required String formHint,
    required List<Widget> inputs,
    required VoidCallback onSolve,
    required String solutionText,
  }) {
    final secondary = AppTheme.getSecondaryAccent(themeName);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 14),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              formHint,
              textAlign: TextAlign.center,
              style: AppTextStyles.monoStyle(
                themeName,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                customColor: accent,
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...inputs,
          const SizedBox(height: 16),
          SizedBox(
            height: 50,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [accent, secondary]),
                borderRadius: BorderRadius.circular(16),
              ),
              child: ElevatedButton(
                onPressed: onSolve,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  "COMPUTE STEP-BY-STEP",
                  style: AppTextStyles.labelStyle(
                    themeName,
                    fontSize: 12,
                    customColor: AppTheme.getOnAccentColor(accent),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.getSurfaceColor(themeName, alpha: 0.88),
                borderRadius: BorderRadius.circular(20),
                border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "DERIVATION STEPS",
                        style: AppTextStyles.labelStyle(themeName, fontSize: 10, customColor: accent),
                      ),
                      if (solutionText.isNotEmpty)
                        InkWell(
                          onTap: () => _copySolution(solutionText, themeName),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.copy_rounded,
                              size: 16,
                              color: AppTheme.getSubtleTextColor(themeName, alpha: 0.65),
                            ),
                          ),
                        ),
                    ],
                  ),
                  Divider(color: AppTheme.getDividerColor(themeName)),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: SelectableText(
                        solutionText,
                        style: AppTextStyles.monoStyle(
                          themeName,
                          fontSize: 13,
                          height: 1.5,
                          customColor: solutionText.startsWith("Error")
                              ? AppTheme.getDangerColor(themeName)
                              : AppTheme.getTextColor(themeName),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField(String label, TextEditingController ctrl, String themeName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
        borderRadius: BorderRadius.circular(14),
        border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
      ),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
        style: AppTextStyles.monoStyle(themeName, fontSize: 15, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            fontSize: 12,
            color: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
          ),
          border: InputBorder.none,
        ),
      ),
    );
  }
}
