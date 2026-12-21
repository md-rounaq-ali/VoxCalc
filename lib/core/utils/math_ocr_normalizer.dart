/// Shared OCR text-to-math normalizer used by Handwriting Canvas and Smart Camera Lens.
class MathOcrNormalizer {
  /// Cleans raw OCR output into a clean, evaluable mathematical expression.
  /// Handles common handwriting/print OCR confusions without corrupting function names.
  static String normalize(String rawText, {bool aggressiveDigitFix = false}) {
    if (rawText.trim().isEmpty) return "";

    String s = rawText
        .replaceAll('\n', ' ')
        .replaceAll('\r', ' ')
        .replaceAll('×', '×')
        .replaceAll('÷', '÷')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('—', '-')
        .replaceAll('π', 'π')
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll('{', '(')
        .replaceAll('}', ')')
        .replaceAll('=', ' ')
        .replaceAll(':', '÷')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    if (aggressiveDigitFix) {
      // Fix common single-glyph OCR misreads when scanning handwritten math expressions
      // (only when outside known function names like sin/cos/tan/log/ln/sqrt/pi/mod).
      final protected = <String, String>{};
      int idx = 0;
      s = s.replaceAllMapped(
        RegExp(r'\b(arcsin|arccos|arctan|asin|acos|atan|sqrt|cbrt|sin|cos|tan|log|ln|mod|abs|exp|pi)\b',
            caseSensitive: false),
        (m) {
          final key = '§${idx++}§';
          protected[key] = m.group(0)!.toLowerCase();
          return key;
        },
      );

      // Common handwriting OCR substitutions
      s = s
          .replaceAllMapped(RegExp(r'(?<=[\d)\s])[tT](?=[\d(\s])'), (_) => '+')
          .replaceAllMapped(RegExp(r'(?<=[\d)\s])[xX*](?=[\d(\s])'), (_) => '×')
          .replaceAllMapped(RegExp(r'(?<=\d)[xX](?=\d)'), (_) => '×')
          .replaceAll('X', '×')
          .replaceAll('x', '×')
          .replaceAll('*', '×')
          .replaceAll('/', '÷')
          .replaceAll('l', '1')
          .replaceAll('I', '1')
          .replaceAll('|', '1')
          .replaceAll('O', '0')
          .replaceAll('o', '0')
          .replaceAll('S', '5')
          .replaceAll('s', '5')
          .replaceAll('B', '8')
          .replaceAll('Z', '2')
          .replaceAll('z', '2')
          .replaceAll('G', '6')
          .replaceAll('q', '9')
          .replaceAll('g', '9')
          .replaceAll('?', '7')
          .replaceAll('T', '7')
          .replaceAll('t', '+')
          .replaceAll('F', '7')
          .replaceAll('f', '+')
          .replaceAll('>', '7')
          .replaceAll(')', ')');

      // Restore protected math function names
      protected.forEach((key, val) {
        s = s.replaceAll(key, val);
      });
    } else {
      // Conservative cleanup for printed camera OCR
      s = s
          .replaceAllMapped(RegExp(r'(?<=[\d)\s])[xX](?=[\d(\s])'), (_) => '×')
          .replaceAll('*', '×')
          .replaceAll('/', '÷');
    }

    // Tokenize valid math symbols and functions without matching letters inside prose words (e.g. "cost", "the")
    final tokenRegex = RegExp(
      r'(?:(?<![a-zA-Z])(?:arcsin|arccos|arctan|asin|acos|atan|sqrt|cbrt|sin|cos|tan|log|ln|abs|exp)(?=\s*\()|(?<![a-zA-Z])(?:mod|pi|e)(?![a-zA-Z])|π|[0-9]+(?:\.[0-9]+)?|[+\-×÷().^%!])',
      caseSensitive: false,
    );
    final tokens = tokenRegex.allMatches(s).map((m) => m.group(0)!).toList();
    final joined = tokens.join('').replaceAll(RegExp(r'\s+'), '').trim();

    // Format binary operators cleanly for chained expressions too (e.g. "7+7+7" -> "7 + 7 + 7")
    return joined.replaceAllMapped(
      RegExp(r'(?<=\d|\)|π)([+×÷])(?=\d|\(|π)'),
      (m) => ' ${m.group(1)} ',
    );
  }
}
