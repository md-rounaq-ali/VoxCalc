import 'package:flutter_test/flutter_test.dart';
import 'package:voxcalc/core/utils/math_ocr_normalizer.dart';
import 'package:voxcalc/core/utils/math_parser.dart';
import 'package:voxcalc/core/utils/stroke_recognizer.dart';

void main() {
  group('MathParser Tests', () {
    test('Basic Arithmetic Evaluation', () {
      expect(MathParser.evaluate('2 + 3 * 4'), '14');
      expect(MathParser.evaluate('(2 + 3) * 4'), '20');
      expect(MathParser.evaluate('10 - 5 - 2'), '3');
      expect(MathParser.evaluate('12 / 4'), '3');
      expect(MathParser.evaluate('12 × 3 − 6 ÷ 2'), '33');
    });

    test('Division by Zero and Undefined Handling', () {
      expect(MathParser.evaluate('5 / 0'), 'Error: Division by zero');
      expect(MathParser.evaluate('sqrt(-1)'), 'Error: Undefined');
    });

    test('Trigonometry and Inverse Trig in Radians and Degrees', () {
      expect(MathParser.evaluate('sin(0)'), '0');
      expect(MathParser.evaluate('cos(0)'), '1');
      expect(MathParser.evaluate('sin(pi)'), '0');
      expect(MathParser.evaluate('sin(90)', isDegreeMode: true), '1');
      expect(MathParser.evaluate('cos(60)', isDegreeMode: true), '0.5');
      expect(MathParser.evaluate('tan(45)', isDegreeMode: true), '1');
      expect(MathParser.evaluate('sin(30)+cos(60)', isDegreeMode: true), '1');
      expect(MathParser.evaluate('asin(0.5)', isDegreeMode: true), '30');
      expect(MathParser.evaluate('acos(0.5)', isDegreeMode: true), '60');
      expect(MathParser.evaluate('atan(1)', isDegreeMode: true), '45');
    });

    test('Logarithms, Exponentials, Roots, and Powers', () {
      expect(MathParser.evaluate('log(100)'), '2');
      expect(MathParser.evaluate('log(1000)'), '3');
      expect(MathParser.evaluate('ln(e)'), '1');
      expect(MathParser.evaluate('exp(0)'), '1');
      expect(MathParser.evaluate('2e'), '5.4365636569');
      expect(MathParser.evaluate('e^0'), '1');
      expect(MathParser.evaluate('10^(3)'), '1000');
      expect(MathParser.evaluate('sqrt(144)'), '12');
      expect(MathParser.evaluate('cbrt(27)'), '3');
      expect(MathParser.evaluate('abs(-42)'), '42');
      expect(MathParser.evaluate('1/(4)'), '0.25');
      expect(MathParser.evaluate('2^10'), '1024');
      expect(MathParser.evaluate('1e5'), '100000');
      expect(MathParser.evaluate('2.5e-2'), '0.025');
    });

    test('Percentage and Modulo Handling', () {
      expect(MathParser.evaluate('50%'), '0.5');
      expect(MathParser.evaluate('200×10%'), '20');
      expect(MathParser.evaluate('10 mod 3'), '1');
      expect(MathParser.evaluate('17%5'), '2');
    });

    test('Factorial Handling', () {
      expect(MathParser.evaluate('5!'), '120');
      expect(MathParser.evaluate('0!'), '1');
    });

    test('Implicit Multiplication', () {
      expect(MathParser.evaluate('2(3)'), '6');
      expect(MathParser.evaluate('(2)(3)'), '6');
      expect(MathParser.evaluate('2(3)+2(4)'), '14');
      expect(MathParser.evaluate('2pi'), '6.2831853072');
      expect(MathParser.evaluate('2sqrt(9)'), '6');
      expect(MathParser.evaluate('2sin(0)'), '0');
    });

    test('Auto-Balancing Parentheses and Live Preview', () {
      expect(MathParser.evaluate('sqrt(16'), '4');
      expect(MathParser.tryEvaluate('2 +'), isNull);
      expect(MathParser.tryEvaluate('2 + 5'), '7');
    });

    test('Number Formatting Safety', () {
      expect(MathParser.formatNumber(-0.0), '0');
      expect(MathParser.formatNumber(1e20), contains('e+20'));
      expect(MathParser.formatNumber(1e-10), contains('e-10'));
    });

    test('Invalid Syntax Handling', () {
      expect(MathParser.evaluate('2 + * 3'), 'Error: Invalid Syntax');
      expect(MathParser.evaluate('sin('), 'Error: Invalid Syntax');
    });
  });

  group('Handwriting OCR & StrokeRecognizer Tests', () {
    test('MathOcrNormalizer cleans handwritten OCR misreads', () {
      expect(MathOcrNormalizer.normalize('7 + 7', aggressiveDigitFix: true), '7 + 7');
      expect(MathOcrNormalizer.normalize('7 t 7', aggressiveDigitFix: true), '7 + 7');
      expect(MathOcrNormalizer.normalize('T + 7', aggressiveDigitFix: true), '7 + 7');
      expect(MathOcrNormalizer.normalize('12 x 5', aggressiveDigitFix: true), '12 × 5');
      expect(MathOcrNormalizer.normalize('7+7+7', aggressiveDigitFix: true), '7 + 7 + 7');
      expect(MathOcrNormalizer.normalize('sin(0)', aggressiveDigitFix: true), 'sin(0)');
      expect(MathOcrNormalizer.normalize('cost is 5 + 3', aggressiveDigitFix: false), '5 + 3');
    });

    test('StrokeRecognizer distinguishes crossed 7 + crossed 7', () {
      List<Offset> makeSeven(double ox, double oy) => [
            Offset(ox, oy),
            Offset(ox + 20, oy),
            Offset(ox + 40, oy),
            Offset(ox + 34, oy + 20),
            Offset(ox + 28, oy + 40),
            Offset(ox + 22, oy + 60),
            Offset(ox + 16, oy + 80),
          ];
      List<Offset> makeSevenBar(double ox, double oy) => [
            Offset(ox + 8, oy + 42),
            Offset(ox + 24, oy + 42),
            Offset(ox + 42, oy + 42),
          ];
      List<Offset> makePlusV(double ox, double oy) => [
            Offset(ox, oy),
            Offset(ox, oy + 15),
            Offset(ox, oy + 30),
          ];
      List<Offset> makePlusH(double ox, double oy) => [
            Offset(ox - 15, oy + 15),
            Offset(ox, oy + 15),
            Offset(ox + 15, oy + 15),
          ];

      final strokes = [
        makeSeven(20, 100),
        makeSevenBar(20, 100),
        makePlusV(105, 130),
        makePlusH(105, 130),
        makeSeven(150, 100),
        makeSevenBar(150, 100),
      ];

      expect(StrokeRecognizer.recognize(strokes), '7+7');
    });
  });
}
