import 'dart:math' as math;
import 'package:math_expressions/math_expressions.dart';

/// Robust scientific expression parser and evaluator shared across Keypad, Voice,
/// Handwriting, Lens OCR, and the 2D Grapher.
class MathParser {
  static final ShuntingYardParser _parser = ShuntingYardParser();

  /// Evaluates a raw expression string and returns a formatted result or error description.
  /// Defaults to radians (`isDegreeMode: false`) for mathematical compatibility.
  static String evaluate(String expression, {bool isDegreeMode = false}) {
    if (expression.trim().isEmpty) return "0";

    try {
      final String sanitized = sanitizeForParser(
        expression,
        isDegreeMode: isDegreeMode,
      );

      if (sanitized.trim().isEmpty) return "0";

      final Expression exp = _parser.parse(sanitized);
      final ContextModel cm = ContextModel()
        ..bindVariable(Variable('pi'), Number(math.pi))
        ..bindVariable(Variable('e'), Number(math.e));

      final double eval = exp.evaluate(EvaluationType.REAL, cm);

      if (eval.isNaN) return "Error: Undefined";
      if (eval.isInfinite) return "Error: Division by zero";

      return formatNumber(eval);
    } catch (_) {
      return "Error: Invalid Syntax";
    }
  }

  /// Evaluates silently for live previews; returns null when the expression is incomplete or invalid.
  static String? tryEvaluate(String expression, {bool isDegreeMode = false}) {
    final trimmed = expression.trim();
    if (trimmed.isEmpty) return null;
    final result = evaluate(trimmed, isDegreeMode: isDegreeMode);
    if (result.startsWith("Error")) return null;
    return result;
  }

  /// Sanitizes user/display expressions into standard syntax for `ShuntingYardParser`.
  static String sanitizeForParser(
    String expr, {
    bool isDegreeMode = false,
    bool preserveVariableX = false,
  }) {
    String formatted = expr.trim();
    if (formatted.isEmpty) return formatted;

    // 1. Normalize Unicode operators, symbols, and superscripts
    formatted = formatted
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('π', 'pi')
        .replaceAll('√(', 'sqrt(')
        .replaceAll('√', 'sqrt')
        .replaceAll('∛(', 'cbrt(')
        .replaceAll('∛', 'cbrt')
        .replaceAll('²', '^2')
        .replaceAll('³', '^3')
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll('{', '(')
        .replaceAll('}', ')')
        .replaceAll(',', '');

    // Remove whitespace so regex boundaries for implicit multiplication are deterministic
    formatted = formatted.replaceAll(RegExp(r'\s+'), '');

    // 2. Convert standalone percentages (e.g. 50% -> (50/100)) BEFORE converting 'mod' -> '%'
    // Keep binary modulo like 10%3 untouched (when '%' is followed by digit, dot, letter, or '(').
    formatted = formatted.replaceAllMapped(
      RegExp(r'(\d+(?:\.\d+)?)%(?![\d.a-zA-Z(])'),
      (m) => '(${m.group(1)}/100)',
    );
    formatted = formatted.replaceAllMapped(
      RegExp(r'(\))%(?![\d.a-zA-Z(])'),
      (m) => ')/100',
    );

    // 3. Convert 'mod' / 'modulus' / 'modulo' to modulo operator '%'
    formatted = formatted.replaceAll(
      RegExp(r'(?:modulus|modulo|mod)', caseSensitive: false),
      '%',
    );

    // 4. Auto-balance unclosed parentheses (e.g., "sqrt(16" -> "sqrt(16)")
    formatted = _balanceParentheses(formatted);

    // 4b. Convert scientific notation (e.g. 1e5, 2.5e-2) before 'e' constant handling
    formatted = formatted.replaceAllMapped(
      RegExp(r'(\d+(?:\.\d+)?)[eE]([+\-]?\d+)'),
      (m) => '(${m.group(1)}*10^(${m.group(2)}))',
    );

    // 5. Convert implicit multiplication safely
    const funcs = r'(?:arcsin|arccos|arctan|asin|acos|atan|sinh|cosh|tanh|sin|cos|tan|log|ln|sqrt|cbrt|exp|abs|ceil|floor|round)';
    formatted = formatted.replaceAllMapped(RegExp(r'(\d)(\()'), (m) => '${m.group(1)}*(');
    formatted = formatted.replaceAll(')(', ')*(');
    formatted = formatted.replaceAllMapped(RegExp(r'(\))(\d)'), (m) => ')*${m.group(2)}');
    formatted = formatted.replaceAllMapped(
      RegExp(r'(\))(pi|e(?![+\-\d]))'),
      (m) => ')*${m.group(2)}',
    );
    formatted = formatted.replaceAllMapped(
      RegExp('(\\))($funcs\\()'),
      (m) => ')*${m.group(2)}',
    );
    formatted = formatted.replaceAllMapped(
      RegExp(r'(\d)(pi)'),
      (m) => '${m.group(1)}*pi',
    );
    // Preserve scientific notation while converting 2e -> 2*e
    formatted = formatted.replaceAllMapped(
      RegExp(r'(\d)(e)(?![a-zA-Z+\-\d])'),
      (m) => '${m.group(1)}*e',
    );
    formatted = formatted.replaceAllMapped(
      RegExp('(\\d)($funcs\\()'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    formatted = formatted.replaceAllMapped(
      RegExp(r'(pi)(\d|\()'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    formatted = formatted.replaceAllMapped(
      RegExp(r'(?<![a-zA-Z0-9_.])(e)(\d|\()'),
      (m) => '${m.group(1)}*${m.group(2)}',
    );
    if (preserveVariableX) {
      formatted = formatted.replaceAllMapped(
        RegExp(r'(\d|\)|pi)(x(?![a-zA-Z]))', caseSensitive: false),
        (m) => '${m.group(1)}*${m.group(2)}',
      );
      formatted = formatted.replaceAllMapped(
        RegExp(r'((?<![a-zA-Z])x)(\d|\(|pi|' + funcs + r'\()', caseSensitive: false),
        (m) => '${m.group(1)}*${m.group(2)}',
      );
    }

    // 6. Normalize inverse trig aliases (math_expressions uses arcsin/arccos/arctan)
    formatted = formatted
        .replaceAllMapped(RegExp(r'(?<![a-zA-Z])asin\('), (_) => 'arcsin(')
        .replaceAllMapped(RegExp(r'(?<![a-zA-Z])acos\('), (_) => 'arccos(')
        .replaceAllMapped(RegExp(r'(?<![a-zA-Z])atan\('), (_) => 'arctan(');

    // 7. Expand exp(arg) -> (e)^(arg) and cbrt(arg) -> (arg)^(1/3)
    formatted = _transformFunctionCalls(formatted, {'exp'}, (_, arg) {
      return '((${math.e})^($arg))';
    });
    formatted = _transformFunctionCalls(formatted, {'cbrt'}, (_, arg) {
      return '(($arg)^(1/3))';
    });

    // 8. Replace standalone Euler's constant 'e' with its numeric literal.
    // math_expressions' lexer treats 'e' as the exponential function e(x) rather than a variable.
    formatted = formatted.replaceAllMapped(
      RegExp(r'(?<![a-zA-Z0-9_.])e(?![a-zA-Z(])'),
      (_) => '(${math.e})',
    );

    // 9. Rewrite single-argument log(expr) -> log(10, expr) for base-10 scientific convention
    formatted = _rewriteBase10Log(formatted);

    // 10. Convert degree-mode trig and inverse-trig arguments when enabled
    if (isDegreeMode) {
      formatted = _applyDegreeMode(formatted);
    }

    return formatted;
  }

  /// Appends missing closing parentheses when open > close.
  static String _balanceParentheses(String expr) {
    int depth = 0;
    for (final code in expr.codeUnits) {
      if (code == 40) depth++; // '('
      if (code == 41 && depth > 0) depth--; // ')'
    }
    if (depth > 0) {
      return expr + (')' * depth);
    }
    return expr;
  }

  /// Rewrites `log(arg)` (1 argument) to `log(10,arg)` while leaving `log(base,arg)` untouched.
  static String _rewriteBase10Log(String expr) {
    return _transformFunctionCalls(expr, {'log'}, (name, arg) {
      int depth = 0;
      for (int i = 0; i < arg.length; i++) {
        final ch = arg[i];
        if (ch == '(') depth++;
        if (ch == ')') depth--;
        if (ch == ',' && depth == 0) {
          return '$name($arg)';
        }
      }
      return 'log(10,$arg)';
    });
  }

  /// Converts direct trig inputs and inverse trig outputs between radians and degrees.
  static String _applyDegreeMode(String expr) {
    String out = _transformFunctionCalls(expr, {'sin', 'cos', 'tan'}, (name, arg) {
      return '$name(($arg)*pi/180)';
    });
    out = _transformFunctionCalls(out, {'arcsin', 'arccos', 'arctan'}, (name, arg) {
      return '($name($arg)*180/pi)';
    });
    return out;
  }

  /// Recursively transforms balanced calls for specified function names.
  static String _transformFunctionCalls(
    String expr,
    Set<String> targets,
    String Function(String name, String innerArg) transformer,
  ) {
    final buffer = StringBuffer();
    int i = 0;

    while (i < expr.length) {
      bool matched = false;
      for (final fn in targets) {
        if (expr.startsWith('$fn(', i)) {
          final bool validStart = i == 0 || !RegExp(r'[a-zA-Z]').hasMatch(expr[i - 1]);
          if (!validStart) continue;

          final int openIdx = i + fn.length;
          int depth = 0;
          int closeIdx = -1;
          for (int j = openIdx; j < expr.length; j++) {
            if (expr[j] == '(') depth++;
            if (expr[j] == ')') {
              depth--;
              if (depth == 0) {
                closeIdx = j;
                break;
              }
            }
          }

          if (closeIdx != -1) {
            final rawInner = expr.substring(openIdx + 1, closeIdx);
            final processedInner = _transformFunctionCalls(rawInner, targets, transformer);
            buffer.write(transformer(fn, processedInner));
            i = closeIdx + 1;
            matched = true;
            break;
          }
        }
      }

      if (!matched) {
        buffer.write(expr[i]);
        i++;
      }
    }

    return buffer.toString();
  }

  /// Formats floating-point outputs cleanly without `-0`, trailing zeroes, or int overflows.
  static String formatNumber(double val, {int maxDecimals = 10}) {
    if (val.isNaN) return "Error: Undefined";
    if (val.isInfinite) return "Error: Division by zero";
    if (val == 0) return "0";

    final double absVal = val.abs();

    if (absVal >= 1e14 || absVal < 1e-8) {
      final expStr = val.toStringAsExponential(6);
      return expStr
          .replaceAllMapped(RegExp(r'(\.\d*?[1-9])0+e'), (m) => '${m.group(1)}e')
          .replaceAll('.0e', 'e');
    }

    final double rounded = val.roundToDouble();
    if ((val - rounded).abs() < 1e-10) {
      if (rounded == 0) return "0";
      return rounded.toStringAsFixed(0);
    }

    String result = val.toStringAsFixed(maxDecimals);
    while (result.endsWith('0') && result.contains('.')) {
      result = result.substring(0, result.length - 1);
    }
    if (result.endsWith('.')) {
      result = result.substring(0, result.length - 1);
    }
    if (result == '-0') return '0';

    return result;
  }
}
