import 'package:flutter_tts/flutter_tts.dart';

/// Local Text-to-Speech (TTS) coordinator using on-device speech synthesis.
class TtsService {
  final FlutterTts _flutterTts = FlutterTts();
  bool _enabled = true;
  double _volume = 1.0;
  double _rate = 0.5;
  double _pitch = 1.0;

  TtsService() {
    _initializeTts();
  }

  Future<void> _initializeTts() async {
    try {
      await _flutterTts.setLanguage("en-US");
      await _flutterTts.setVolume(_volume);
      await _flutterTts.setSpeechRate(_rate);
      await _flutterTts.setPitch(_pitch);
    } catch (_) {}
  }

  /// Updates TTS voice parameters dynamically from settings panel.
  Future<void> updateSettings({
    required bool enabled,
    required double volume,
    required double rate,
    required double pitch,
  }) async {
    _enabled = enabled;
    _volume = volume.clamp(0.0, 1.0);
    _rate = rate.clamp(0.0, 1.0);
    _pitch = pitch.clamp(0.5, 2.0);

    try {
      await _flutterTts.setVolume(_volume);
      await _flutterTts.setSpeechRate(_rate);
      await _flutterTts.setPitch(_pitch);
    } catch (_) {}
  }

  /// Speaks the mathematical answer cleanly.
  Future<void> speakAnswer(String answer) async {
    if (!_enabled) return;
    try {
      await _flutterTts.stop();
      final cleaned = answer
          .replaceAll('×', ' times ')
          .replaceAll('÷', ' divided by ')
          .replaceAll('−', ' minus ');
      final String utterance =
          cleaned.startsWith("Error") ? cleaned : "The result is $cleaned";
      await _flutterTts.speak(utterance);
    } catch (_) {}
  }

  /// Plays a quick voice sample when testing TTS parameters in Settings.
  Future<void> speakPreview() async {
    try {
      await _flutterTts.stop();
      await _flutterTts.speak("VoxCalc voice readout is ready.");
    } catch (_) {}
  }

  /// Stops any active voice announcement.
  Future<void> stop() async {
    try {
      await _flutterTts.stop();
    } catch (_) {}
  }
}
