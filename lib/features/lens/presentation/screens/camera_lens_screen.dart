import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:provider/provider.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../calculator/presentation/providers/calc_provider.dart';
import '../../../calculator/presentation/widgets/custom_scaffold.dart';

/// On-device Photomath-style OCR camera scanner powered by Google ML Kit Text Recognition.
class CameraLensScreen extends StatefulWidget {
  const CameraLensScreen({super.key});

  @override
  State<CameraLensScreen> createState() => _CameraLensScreenState();
}

class _CameraLensScreenState extends State<CameraLensScreen> {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraReady = false;
  bool _cameraUnavailable = false;
  bool _isScanning = false;
  bool _torchOn = false;
  String _scanResult = "";

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      _cameras = await availableCameras();
      if (!mounted) return;
      if (_cameras.isEmpty) {
        setState(() => _cameraUnavailable = true);
        return;
      }

      final controller = CameraController(
        _cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      _cameraController = controller;
      await controller.initialize();

      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() => _isCameraReady = true);
    } catch (_) {
      if (mounted) {
        setState(() => _cameraUnavailable = true);
      }
    }
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  Future<void> _toggleTorch() async {
    final ctrl = _cameraController;
    if (ctrl == null || !_isCameraReady) return;
    HapticHelper.triggerLightImpact();
    try {
      final next = !_torchOn;
      await ctrl.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torchOn = next);
    } catch (_) {}
  }

  /// Extracts a clean math expression from raw OCR text without corrupting function names.
  String _extractMathExpression(String rawText) {
    String normalized = rawText
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('–', '-')
        .replaceAll('π', 'pi')
        .replaceAll('[', '(')
        .replaceAll(']', ')')
        .replaceAll('{', '(')
        .replaceAll('}', ')')
        .replaceAll('=', '')
        .trim();

    // Replace letter 'x'/'X' with '*' only when used as a multiplication operator between numbers/parens
    normalized = normalized.replaceAllMapped(
      RegExp(r'(?<=[\d)\s])[xX](?=[\d(\s])'),
      (_) => '*',
    );

    // Tokenize using proper alternation (NOT a character class!)
    final tokenRegex = RegExp(
      r'(?:sin|cos|tan|log|ln|sqrt|pi|mod|[0-9+\-*/().^%!e]+)',
      caseSensitive: false,
    );
    final tokens = tokenRegex.allMatches(normalized).map((m) => m.group(0)!).toList();
    return tokens.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  Future<void> _captureAndSolve(CalcProvider provider) async {
    if (_isScanning) return;
    HapticHelper.triggerMediumImpact();
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);

    if (_cameraController == null || !_isCameraReady) {
      const String sampleMath = "24 + 18 × 2";
      provider.clearWorkspace();
      provider.injectFormula(sampleMath);
      provider.evaluate(inputMethod: 'scanner');
      provider.setTab(0);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
            content: Text(
              "Demo Scan: $sampleMath = ${provider.result}",
              style: AppTextStyles.bodyStyle(
                themeName,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                customColor: accent,
              ),
            ),
          ),
        );
      Navigator.pop(context);
      return;
    }

    setState(() {
      _isScanning = true;
      _scanResult = "Capturing image...";
    });

    try {
      final XFile photo = await _cameraController!.takePicture();
      if (!mounted) return;

      setState(() => _scanResult = "Analyzing equation with ML Kit...");

      final inputImage = InputImage.fromFilePath(photo.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();
      if (!mounted) return;

      final StringBuffer rawBuffer = StringBuffer();
      for (final TextBlock block in recognizedText.blocks) {
        for (final TextLine line in block.lines) {
          rawBuffer.write("${line.text} ");
        }
      }

      final String cleanedMath = _extractMathExpression(rawBuffer.toString());

      if (cleanedMath.isEmpty || !RegExp(r'\d').hasMatch(cleanedMath)) {
        setState(() {
          _isScanning = false;
          _scanResult = "No clear math formula found. Center and retry.";
        });
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              backgroundColor: AppTheme.getDangerColor(themeName),
              content: const Text(
                "No clear mathematical formula detected. Try better lighting.",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          );
        return;
      }

      provider.clearWorkspace();
      provider.injectFormula(cleanedMath);
      provider.evaluate(inputMethod: 'scanner');
      provider.setTab(0);

      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.getElevatedSurfaceColor(themeName),
            content: Text(
              "Scanned: $cleanedMath = ${provider.result}",
              style: AppTextStyles.bodyStyle(
                themeName,
                fontSize: 13,
                fontWeight: FontWeight.w600,
                customColor: accent,
              ),
            ),
          ),
        );

      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isScanning = false;
        _scanResult = "Error scanning image. Check camera permission.";
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            backgroundColor: AppTheme.getDangerColor(themeName),
            content: const Text(
              "Scan failed. Please check camera permissions and try again.",
              style: TextStyle(color: Colors.white),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<CalcProvider>(context);
    final themeName = provider.activeTheme;
    final accent = AppTheme.getAccentColor(themeName);
    final secondary = AppTheme.getSecondaryAccent(themeName);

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
          "SMART OCR LENS",
          style: AppTextStyles.headerStyle(
            themeName,
            fontSize: 15,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),
        actions: [
          if (_isCameraReady)
            IconButton(
              icon: Icon(
                _torchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                color: _torchOn ? accent : AppTheme.getSubtleTextColor(themeName),
              ),
              tooltip: "Toggle Flash",
              onPressed: _toggleTorch,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          children: [
            Text(
              "Align a printed or neatly written equation inside the frame",
              style: AppTextStyles.bodyStyle(
                themeName,
                fontSize: 12.5,
                customColor: AppTheme.getSubtleTextColor(themeName, alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Viewfinder
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(26),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFF060913),
                    border: Border.fromBorderSide(AppTheme.getBorderSide(themeName)),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      if (_isCameraReady && _cameraController != null)
                        Positioned.fill(
                          child: FittedBox(
                            fit: BoxFit.cover,
                            child: SizedBox(
                              width: _cameraController!.value.previewSize?.height ?? 1,
                              height: _cameraController!.value.previewSize?.width ?? 1,
                              child: CameraPreview(_cameraController!),
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _cameraUnavailable
                                    ? Icons.videocam_off_outlined
                                    : Icons.camera_alt_outlined,
                                size: 54,
                                color: accent.withValues(alpha: 0.45),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                _cameraUnavailable
                                    ? "Camera Unavailable"
                                    : "Initializing Camera...",
                                style: AppTextStyles.headerStyle(
                                  themeName,
                                  fontSize: 16,
                                  customColor: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _cameraUnavailable
                                    ? "Tap Capture below to test with a sample equation."
                                    : "Preparing on-device Google ML Kit scanner",
                                style: AppTextStyles.bodyStyle(
                                  themeName,
                                  fontSize: 12,
                                  customColor: Colors.white54,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                      // Corner Reticle Brackets
                      SizedBox(
                        width: 264,
                        height: 156,
                        child: CustomPaint(
                          painter: _ReticlePainter(color: accent),
                        ),
                      ),

                      // Animated laser line while scanning
                      if (_isScanning)
                        SizedBox(
                          width: 248,
                          height: 140,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [Colors.transparent, accent, secondary, Colors.transparent],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: accent.withValues(alpha: 0.8),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            )
                                .animate(onPlay: (c) => c.repeat(reverse: true))
                                .slideY(begin: 0, end: 42, duration: 900.ms),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),

            if (_scanResult.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Text(
                  _scanResult,
                  style: AppTextStyles.bodyStyle(
                    themeName,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    customColor: accent,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

            // Shutter Capture Orb
            GestureDetector(
              onTap: () => _captureAndSolve(provider),
              child: Container(
                width: 78,
                height: 78,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: accent, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.3),
                      blurRadius: 18,
                    ),
                  ],
                ),
                child: Container(
                  margin: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [accent, secondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Icon(
                    _isScanning ? Icons.hourglass_top_rounded : Icons.camera_rounded,
                    size: 28,
                    color: AppTheme.getOnAccentColor(accent),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReticlePainter extends CustomPainter {
  final Color color;

  _ReticlePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double len = 28;
    final double w = size.width;
    final double h = size.height;

    // Top-left
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, 0)
        ..lineTo(len, 0),
      paint,
    );
    // Top-right
    canvas.drawPath(
      Path()
        ..moveTo(w - len, 0)
        ..lineTo(w, 0)
        ..lineTo(w, len),
      paint,
    );
    // Bottom-left
    canvas.drawPath(
      Path()
        ..moveTo(0, h - len)
        ..lineTo(0, h)
        ..lineTo(len, h),
      paint,
    );
    // Bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w - len, h)
        ..lineTo(w, h)
        ..lineTo(w, h - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _ReticlePainter oldDelegate) =>
      oldDelegate.color != color;
}
