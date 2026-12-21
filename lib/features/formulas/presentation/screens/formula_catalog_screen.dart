import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';

/// Searchable mathematical & scientific formulas encyclopedia with one-tap Keypad injection.
class FormulaCatalogScreen extends StatefulWidget {
  const FormulaCatalogScreen({super.key});

  @override
  State<FormulaCatalogScreen> createState() => _FormulaCatalogScreenState();
}

class _FormulaCatalogScreenState extends State<FormulaCatalogScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';
  String _selectedCategory = 'All';

  static const List<FormulaGroup> _catalog = [
    FormulaGroup(
      topic: "Algebra",
      items: [
        FormulaItem(name: "Quadratic Formula", math: "x = (-b ± √(b² - 4ac)) / (2a)", injection: "(-b+sqrt(b^2-4*a*c))/(2*a)"),
        FormulaItem(name: "Difference of Squares", math: "a² - b² = (a - b)(a + b)", injection: "(a-b)*(a+b)"),
        FormulaItem(name: "Binomial Square", math: "(a + b)² = a² + 2ab + b²", injection: "a^2+2*a*b+b^2"),
        FormulaItem(name: "Log Product Rule", math: "log(ab) = log(a) + log(b)", injection: "log(a)+log(b)"),
        FormulaItem(name: "Log Quotient Rule", math: "log(a/b) = log(a) - log(b)", injection: "log(a)-log(b)"),
      ],
    ),
    FormulaGroup(
      topic: "Trigonometry",
      items: [
        FormulaItem(name: "Pythagorean Identity", math: "sin²(x) + cos²(x) = 1", injection: "sin(x)^2+cos(x)^2"),
        FormulaItem(name: "Sine Double Angle", math: "sin(2x) = 2 sin(x) cos(x)", injection: "2*sin(x)*cos(x)"),
        FormulaItem(name: "Cosine Double Angle", math: "cos(2x) = cos²(x) - sin²(x)", injection: "cos(x)^2-sin(x)^2"),
        FormulaItem(name: "Tangent Identity", math: "tan(x) = sin(x) / cos(x)", injection: "sin(x)/cos(x)"),
      ],
    ),
    FormulaGroup(
      topic: "Calculus",
      items: [
        FormulaItem(name: "Integral Power Rule", math: "∫ xⁿ dx = xⁿ⁺¹ / (n + 1)", injection: "(x^(n+1))/(n+1)"),
        FormulaItem(name: "Derivative of Sine", math: "d/dx[sin(x)] = cos(x)", injection: "cos(x)"),
        FormulaItem(name: "Derivative of Cosine", math: "d/dx[cos(x)] = -sin(x)", injection: "-sin(x)"),
        FormulaItem(name: "Integral of Exponential", math: "∫ eˣ dx = eˣ", injection: "e^x"),
      ],
    ),
    FormulaGroup(
      topic: "Geometry",
      items: [
        FormulaItem(name: "Area of a Circle", math: "A = π r²", injection: "π*r^2"),
        FormulaItem(name: "Circumference", math: "C = 2π r", injection: "2*π*r"),
        FormulaItem(name: "Volume of a Sphere", math: "V = (4/3) π r³", injection: "(4/3)*π*r^3"),
        FormulaItem(name: "Area of a Triangle", math: "A = 0.5 × b × h", injection: "0.5*b*h"),
        FormulaItem(name: "Cylinder Surface Area", math: "A = 2πrh + 2πr²", injection: "2*π*r*h+2*π*r^2"),
      ],
    ),
    FormulaGroup(
      topic: "Physics",
      items: [
        FormulaItem(name: "Mass-Energy Equivalence", math: "E = m c²", injection: "m*c^2"),
        FormulaItem(name: "Kinematic Velocity", math: "v = u + a t", injection: "u+a*t"),
        FormulaItem(name: "Newton's Second Law", math: "F = m × a", injection: "m*a"),
        FormulaItem(name: "Kinetic Energy", math: "KE = 0.5 × m × v²", injection: "0.5*m*v^2"),
        FormulaItem(name: "Gravitational Force", math: "F = G m₁m₂ / r²", injection: "G*m1*m2/r^2"),
        FormulaItem(name: "Ohm's Law", math: "V = I × R", injection: "I*R"),
      ],
    ),
    FormulaGroup(
      topic: "Statistics",
      items: [
        FormulaItem(name: "Arithmetic Mean", math: "μ = (x₁ + x₂ + x₃) / n", injection: "(x1+x2+x3)/n"),
        FormulaItem(name: "Permutations (nPr)", math: "P(n, r) = n! / (n - r)!", injection: "n!/(n-r)!"),
        FormulaItem(name: "Combinations (nCr)", math: "C(n, r) = n! / (r!(n - r)!)", injection: "n!/(r!*(n-r)!)"),
        FormulaItem(name: "Bayes' Theorem", math: "P(A|B) = P(B|A)P(A) / P(B)", injection: "(p_ba*p_a)/p_b"),
      ],
    ),
    FormulaGroup(
      topic: "Finance",
      items: [
        FormulaItem(name: "Simple Interest", math: "I = P × r × t", injection: "p*r*t"),
        FormulaItem(name: "Compound Interest", math: "A = P(1 + r)ᵗ", injection: "p*(1+r)^t"),
        FormulaItem(name: "Present Value", math: "PV = FV / (1 + r)ᵗ", injection: "fv/(1+r)^t"),
        FormulaItem(name: "Return on Investment", math: "ROI = (Profit / Cost) × 100", injection: "(profit/cost)*100"),
      ],
    ),
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);

    final categories = ['All', ..._catalog.map((g) => g.topic)];
    final q = _query.toLowerCase();

    final filteredGroups = _catalog
        .where((g) => _selectedCategory == 'All' || g.topic == _selectedCategory)
        .map((g) {
          final items = q.isEmpty
              ? g.items
              : g.items
                  .where((item) =>
                      item.name.toLowerCase().contains(q) ||
                      item.math.toLowerCase().contains(q))
                  .toList();
          return FormulaGroup(topic: g.topic, items: items);
        })
        .where((g) => g.items.isNotEmpty)
        .toList();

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
          "FORMULA REFERENCE",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
        child: Column(
          children: [
            // Search Box
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v.trim()),
              style: AppTextStyles.bodyStyle(themeName, fontSize: 13.5),
              decoration: InputDecoration(
                hintText: "Search formulas (e.g. quadratic, area, ohm)...",
                hintStyle: TextStyle(
                  color: AppTheme.getSubtleTextColor(themeName, alpha: 0.45),
                  fontSize: 13,
                ),
                prefixIcon: Icon(Icons.search_rounded, color: accent, size: 19),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: AppTheme.getSubtleTextColor(themeName),
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                isDense: true,
                filled: true,
                fillColor: AppTheme.getSurfaceColor(themeName, alpha: 0.8),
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

            // Category Filter Pills
            SizedBox(
              height: 34,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final cat = categories[idx];
                  final selected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: selected,
                    onSelected: (_) {
                      HapticHelper.triggerLightImpact();
                      setState(() => _selectedCategory = cat);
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
                          : AppTheme.getSubtleTextColor(themeName, alpha: 0.82),
                    ),
                    showCheckmark: false,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Results List
            Expanded(
              child: filteredGroups.isEmpty
                  ? Center(
                      child: Text(
                        "No formulas match \"$_query\"",
                        style: AppTextStyles.bodyStyle(
                          themeName,
                          customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.55),
                        ),
                      ),
                    )
                  : ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredGroups.length,
                      itemBuilder: (context, idx) {
                        final group = filteredGroups[idx];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(6, 14, 6, 6),
                              child: Text(
                                group.topic.toUpperCase(),
                                style: AppTextStyles.labelStyle(
                                  themeName,
                                  fontSize: 10.5,
                                  customColor: accent,
                                ),
                              ),
                            ),
                            ...group.items.map(
                              (item) => _buildFormulaCard(context, item, provider, themeName, accent),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaCard(
    BuildContext context,
    FormulaItem item,
    CalcProvider provider,
    String themeName,
    Color accent,
  ) {
    final light = AppTheme.isLight(themeName);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 5),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.getSurfaceColor(themeName, alpha: 0.86),
        borderRadius: BorderRadius.circular(18),
        border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.name,
            style: AppTextStyles.bodyStyle(
              themeName,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            width: double.infinity,
            decoration: BoxDecoration(
              color: light
                  ? const Color(0xFF0F172A).withValues(alpha: 0.04)
                  : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              item.math,
              style: AppTextStyles.monoStyle(themeName, fontSize: 13.5),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                icon: Icon(
                  Icons.copy_rounded,
                  size: 16,
                  color: AppTheme.getSubtleTextColor(themeName, alpha: 0.72),
                ),
                label: Text(
                  "Copy",
                  style: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.72),
                  ),
                ),
                onPressed: () {
                  HapticHelper.triggerLightImpact();
                  Clipboard.setData(ClipboardData(text: item.math));
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
                        duration: const Duration(milliseconds: 1200),
                        content: Text(
                          "Copied ${item.name}",
                          style: AppTextStyles.bodyStyle(themeName, fontSize: 13),
                        ),
                      ),
                    );
                },
              ),
              const SizedBox(width: 4),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: accent.withValues(alpha: 0.14),
                  foregroundColor: accent,
                  elevation: 0,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.playlist_add_rounded, size: 17),
                label: const Text(
                  "Inject",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                ),
                onPressed: () {
                  HapticHelper.triggerMediumImpact();
                  provider.injectFormula(item.injection);
                  provider.setTab(0);
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        backgroundColor: accent,
                        duration: const Duration(milliseconds: 1800),
                        content: Text(
                          "Injected: ${item.injection}",
                          style: TextStyle(
                            color: AppTheme.getOnAccentColor(accent),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class FormulaGroup {
  final String topic;
  final List<FormulaItem> items;

  const FormulaGroup({required this.topic, required this.items});
}

class FormulaItem {
  final String name;
  final String math;
  final String injection;

  const FormulaItem({
    required this.name,
    required this.math,
    required this.injection,
  });
}
