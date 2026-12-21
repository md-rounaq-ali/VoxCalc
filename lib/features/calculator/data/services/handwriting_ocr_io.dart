import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/utils/math_ocr_normalizer.dart';

/// Renders drawn canvas strokes to a high-contrast white PNG with generous padding
/// and recognizes the handwritten math expression 100% offline via Google ML Kit.
Future<String?> recognizeStrokesWithMlKit(List<List<Offset>> strokes) async {
  if (strokes.isEmpty) return null;

  double minX = double.infinity;
  double maxX = double.negativeInfinity;
  double minY = double.infinity;
  double maxY = double.negativeInfinity;

  for (final stroke in strokes) {
    for (final p in stroke) {
      if (p.dx < minX) minX = p.dx;
      if (p.dx > maxX) maxX = p.dx;
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }
  }

  if (!minX.isFinite || !maxX.isFinite || !minY.isFinite || !maxY.isFinite) {
    return null;
  }

  final double rawW = math.max(maxX - minX, 24.0);
  final double rawH = math.max(maxY - minY, 24.0);

  // Normalize glyph height to ~180px (optimal OCR size) while capping total width
  const double targetHeight = 180.0;
  const double maxCanvasWidth = 1400.0;
  const double pad = 70.0;

  double scale = targetHeight / rawH;
  if (rawW * scale > maxCanvasWidth - pad * 2) {
    scale = (maxCanvasWidth - pad * 2) / rawW;
  }
  scale = scale.clamp(0.4, 3.0);

  final int imgW = math.max(240, (rawW * scale + pad * 2).ceil());
  final int imgH = math.max(220, (rawH * scale + pad * 2).ceil());

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(0, 0, imgW.toDouble(), imgH.toDouble()),
  );

  // Pure white paper background (dramatically improves ML Kit OCR accuracy)
  canvas.drawRect(
    Rect.fromLTWH(0, 0, imgW.toDouble(), imgH.toDouble()),
    Paint()..color = const Color(0xFFFFFFFF),
  );

  // Center the normalized strokes inside the padded frame
  final double offsetX = (imgW - rawW * scale) / 2 - minX * scale;
  final double offsetY = (imgH - rawH * scale) / 2 - minY * scale;

  final strokePaint = Paint()
    ..color = const Color(0xFF000000)
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = (10.0 * (scale.clamp(0.8, 1.4))).clamp(7.0, 14.0)
    ..style = PaintingStyle.stroke
    ..isAntiAlias = true;

  for (final stroke in strokes) {
    if (stroke.isEmpty) continue;
    if (stroke.length == 1) {
      final p = Offset(stroke.first.dx * scale + offsetX, stroke.first.dy * scale + offsetY);
      canvas.drawCircle(p, strokePaint.strokeWidth / 2, Paint()..color = const Color(0xFF000000));
      continue;
    }

    final path = Path()
      ..moveTo(
        stroke.first.dx * scale + offsetX,
        stroke.first.dy * scale + offsetY,
      );
    for (int i = 1; i < stroke.length - 1; i++) {
      final curr = Offset(stroke[i].dx * scale + offsetX, stroke[i].dy * scale + offsetY);
      final next = Offset(stroke[i + 1].dx * scale + offsetX, stroke[i + 1].dy * scale + offsetY);
      final mid = Offset((curr.dx + next.dx) / 2, (curr.dy + next.dy) / 2);
      path.quadraticBezierTo(curr.dx, curr.dy, mid.dx, mid.dy);
    }
    final last = Offset(stroke.last.dx * scale + offsetX, stroke.last.dy * scale + offsetY);
    path.lineTo(last.dx, last.dy);
    canvas.drawPath(path, strokePaint);
  }

  final ui.Picture picture = recorder.endRecording();
  final ui.Image image = await picture.toImage(imgW, imgH);
  final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  if (byteData == null) return null;

  final Uint8List pngBytes = byteData.buffer.asUint8List();
  final Directory tempDir = await getTemporaryDirectory();
  final File tempFile = File(
    '${tempDir.path}/voxcalc_hw_${DateTime.now().microsecondsSinceEpoch}.png',
  );

  final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  try {
    await tempFile.writeAsBytes(pngBytes, flush: true);
    final inputImage = InputImage.fromFilePath(tempFile.path);
    final RecognizedText recognized = await textRecognizer.processImage(inputImage);

    // Order recognized text elements left-to-right for single-line equations
    final buffer = StringBuffer();
    final elements = <TextElement>[];
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        elements.addAll(line.elements);
      }
    }
    if (elements.isNotEmpty) {
      elements.sort((a, b) => a.boundingBox.left.compareTo(b.boundingBox.left));
      for (final el in elements) {
        buffer.write('${el.text} ');
      }
    } else {
      buffer.write(recognized.text);
    }

    final normalized = MathOcrNormalizer.normalize(
      buffer.toString(),
      aggressiveDigitFix: true,
    );
    return normalized.isEmpty ? null : normalized;
  } catch (_) {
    return null;
  } finally {
    await textRecognizer.close();
    try {
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    } catch (_) {}
  }
}
