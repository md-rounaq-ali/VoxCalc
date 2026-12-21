import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:uuid/uuid.dart';

import '../../../../core/services/export_service.dart';
import '../../../../core/services/service_locator.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/services/tts_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/haptic_helper.dart';
import '../../../../core/utils/math_parser.dart';
import '../../data/models/history_item_model.dart';

class _VoiceParseOutcome {
  final bool handledCommand;
  final bool didEvaluate;

  const _VoiceParseOutcome({
    this.handledCommand = false,
    this.didEvaluate = false,
  });
}

/// Central state provider coordinating calculations, live preview, speech recognition,
/// variable registers, angle mode, themes, haptics, analytics, and Hive hydration.
class CalcProvider extends ChangeNotifier {
  static const List<String> _tokenFunctions = [
    'asin(',
    'acos(',
    'atan(',
    'cbrt(',
    'sqrt(',
    'sin(',
    'cos(',
    'tan(',
    'log(',
    'ln(',
    'exp(',
    'abs(',
    '10^(',
    '1/(',
    'mod',
  ];

  // Services
  final _storage = getIt<StorageService>();
  final _tts = getIt<TtsService>();
  final _export = getIt<ExportService>();
  final _speech = stt.SpeechToText();

  // App States
  int _currentTab = 0;
  String _expression = "";
  String _result = "0";
  String? _previewResult;
  bool _justEvaluated = false;
  bool _hasError = false;
  String _activeTheme = "dark_fusion"; // 'dark_fusion', 'cyberpunk', 'light_aurora'
  bool _showScientific = false;
  bool _isSecondMode = false;
  bool _isDegreeMode = false;
  bool _hasSeenOnboarding = false;
  double _memoryValue = 0.0;
  String _lastAnswer = "0";

  // History and Stats
  List<HistoryItemModel> _history = [];
  int _equationsSolvedCount = 0;
  int _weeklyGoal = 50;

  // Variables Register
  final Map<String, String> _variables = {
    'x': '0',
    'y': '0',
    'z': '0',
    'a': '0',
    'b': '0',
  };

  // Voice States
  bool _isListening = false;
  String _recognizedSpeechText = "";
  String? _voiceStatusMessage;

  // Settings
  bool _hapticsEnabled = true;
  bool _soundsEnabled = true;
  bool _ttsEnabled = true;
  double _speechRate = 0.5;
  double _speechVolume = 1.0;

  // Getters
  int get currentTab => _currentTab;
  String get expression => _expression;
  String get result => _result;
  String? get previewResult => _previewResult;
  bool get justEvaluated => _justEvaluated;
  bool get hasError => _hasError;
  String get activeTheme => _activeTheme;
  bool get showScientific => _showScientific;
  bool get isSecondMode => _isSecondMode;
  bool get isDegreeMode => _isDegreeMode;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  bool get hasMemory => _memoryValue != 0.0;
  String get memoryDisplay => MathParser.formatNumber(_memoryValue, maxDecimals: 6);
  String get lastAnswer => _lastAnswer;
  List<HistoryItemModel> get history => List.unmodifiable(_history);
  int get equationsSolvedCount => _equationsSolvedCount;
  int get weeklyGoal => _weeklyGoal;
  Map<String, String> get variables => Map.unmodifiable(_variables);
  bool get isListening => _isListening;
  String get recognizedSpeechText => _recognizedSpeechText;
  String? get voiceStatusMessage => _voiceStatusMessage;

  bool get hapticsEnabled => _hapticsEnabled;
  bool get soundsEnabled => _soundsEnabled;
  bool get ttsEnabled => _ttsEnabled;
  double get speechRate => _speechRate;
  double get speechVolume => _speechVolume;

  ThemeMode get themeMode {
    if (_activeTheme == "light_aurora") return ThemeMode.light;
    if (_activeTheme == "dark_fusion") return ThemeMode.dark;
    return ThemeMode.system; // Cyberpunk token
  }

  /// Real active streak computed from calculation history timestamps.
  int get activeStreak {
    if (_history.isEmpty) return 0;

    final days = _history
        .map((item) => DateTime(
              item.timestamp.year,
              item.timestamp.month,
              item.timestamp.day,
            ))
        .toSet();

    final now = DateTime.now();
    DateTime cursor = DateTime(now.year, now.month, now.day);
    if (!days.contains(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
      if (!days.contains(cursor)) return 0;
    }

    int streak = 0;
    while (days.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Breakdown of calculation counts by normalized input method.
  Map<String, int> get methodBreakdown {
    final counts = <String, int>{
      'manual': 0,
      'voice': 0,
      'handwriting': 0,
      'scanner': 0,
    };
    for (final item in _history) {
      final key = item.inputMethod == 'lens' ? 'scanner' : item.inputMethod;
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  // ==========================================
  // Initialization & Hydration
  // ==========================================

  CalcProvider() {
    _hydrateState();
  }

  void _hydrateState() {
    _activeTheme = _storage.getConfig('active_theme', defaultValue: 'dark_fusion') as String;
    if (_activeTheme != 'dark_fusion' &&
        _activeTheme != 'cyberpunk' &&
        _activeTheme != 'light_aurora') {
      _activeTheme = 'dark_fusion';
    }
    AppTheme.currentTheme = _activeTheme;

    _currentTab = ((_storage.getConfig('current_tab', defaultValue: 0) as num?)?.toInt() ?? 0).clamp(0, 3);
    _showScientific = (_storage.getConfig('show_scientific', defaultValue: false) as bool?) ?? false;
    _isDegreeMode = (_storage.getConfig('is_degree_mode', defaultValue: false) as bool?) ?? false;
    _hasSeenOnboarding = (_storage.getConfig('has_seen_onboarding', defaultValue: false) as bool?) ?? false;
    _memoryValue = (_storage.getConfig('memory_value', defaultValue: 0.0) as num?)?.toDouble() ?? 0.0;
    _lastAnswer = (_storage.getConfig('last_answer', defaultValue: '0') as String?) ?? '0';
    _expression = (_storage.getConfig('active_expression', defaultValue: '') as String?) ?? '';
    _result = (_storage.getConfig('active_result', defaultValue: '0') as String?) ?? '0';
    _hasError = _result.startsWith('Error');
    _equationsSolvedCount =
        (_storage.getConfig('equations_solved_count', defaultValue: 0) as num?)?.toInt() ?? 0;
    _weeklyGoal =
        ((_storage.getConfig('weekly_goal', defaultValue: 50) as num?)?.toInt() ?? 50).clamp(5, 10000);

    _variables.forEach((key, _) {
      final val = _storage.getConfig('var_$key', defaultValue: '0');
      _variables[key] = val?.toString() ?? '0';
    });

    _hapticsEnabled = (_storage.getConfig('haptics_enabled', defaultValue: true) as bool?) ?? true;
    _soundsEnabled = (_storage.getConfig('sounds_enabled', defaultValue: true) as bool?) ?? true;
    _ttsEnabled = (_storage.getConfig('tts_enabled', defaultValue: true) as bool?) ?? true;
    _speechRate =
        ((_storage.getConfig('speech_rate', defaultValue: 0.5) as num?)?.toDouble() ?? 0.5).clamp(0.0, 1.0);
    _speechVolume =
        ((_storage.getConfig('speech_volume', defaultValue: 1.0) as num?)?.toDouble() ?? 1.0).clamp(0.0, 1.0);

    HapticHelper.configure(
      enableHaptics: _hapticsEnabled,
      enableSounds: _soundsEnabled,
    );
    _tts.updateSettings(
      enabled: _ttsEnabled,
      volume: _speechVolume,
      rate: _speechRate,
      pitch: 1.0,
    );

    _history = _storage.getHistory();
    _recomputePreview();
    notifyListeners();
  }

  // ==========================================
  // Layout & Navigation Controls
  // ==========================================

  void setTab(int tabIndex) {
    final safeIdx = tabIndex.clamp(0, 3);
    if (_currentTab == safeIdx) return;
    _currentTab = safeIdx;
    _storage.saveConfig('current_tab', safeIdx);
    HapticHelper.triggerLightImpact();
    notifyListeners();
  }

  void toggleScientific() {
    _showScientific = !_showScientific;
    _storage.saveConfig('show_scientific', _showScientific);
    HapticHelper.triggerLightImpact();
    notifyListeners();
  }

  void toggleSecondMode() {
    _isSecondMode = !_isSecondMode;
    HapticHelper.triggerLightImpact();
    notifyListeners();
  }

  // ==========================================
  // Calculator Memory Registers (MC / MR / M+ / M-)
  // ==========================================

  double? _currentActiveNumber() {
    final candidate = _justEvaluated
        ? _result
        : (_previewResult ?? (_expression.isEmpty ? _result : null));
    if (candidate == null || candidate.startsWith('Error')) return null;
    final parsed = double.tryParse(candidate);
    if (parsed == null || !parsed.isFinite) return null;
    return parsed;
  }

  void memoryClear() {
    _memoryValue = 0.0;
    _storage.saveConfig('memory_value', 0.0);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  void memoryRecall() {
    final formatted = MathParser.formatNumber(_memoryValue, maxDecimals: 10);
    if (_justEvaluated) {
      _expression = formatted;
      _justEvaluated = false;
      _hasError = false;
    } else {
      _expression += formatted;
    }
    _saveAndPreview();
  }

  void memoryAdd() {
    final val = _currentActiveNumber();
    if (val == null) return;
    _memoryValue += val;
    _storage.saveConfig('memory_value', _memoryValue);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  void memorySubtract() {
    final val = _currentActiveNumber();
    if (val == null) return;
    _memoryValue -= val;
    _storage.saveConfig('memory_value', _memoryValue);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  void insertLastAnswer() {
    if (_lastAnswer.startsWith('Error')) return;
    HapticHelper.triggerLightImpact();
    if (_justEvaluated) {
      _expression = _lastAnswer;
      _justEvaluated = false;
      _hasError = false;
    } else {
      _expression += _lastAnswer;
    }
    _saveAndPreview();
  }

  void toggleAngleMode() {
    _isDegreeMode = !_isDegreeMode;
    _storage.saveConfig('is_degree_mode', _isDegreeMode);
    HapticHelper.triggerLightImpact();
    _recomputePreview();
    notifyListeners();
  }

  void completeOnboarding() {
    _hasSeenOnboarding = true;
    _storage.saveConfig('has_seen_onboarding', true);
    notifyListeners();
  }

  void setWeeklyGoal(int goal) {
    final clamped = goal.clamp(5, 10000);
    _weeklyGoal = clamped;
    _storage.saveConfig('weekly_goal', clamped);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  // ==========================================
  // Manual Calculator Input Controls
  // ==========================================

  bool _isBinaryOperator(String ch) {
    return ch == '+' || ch == '-' || ch == '×' || ch == '÷' || ch == '*' || ch == '/' || ch == '^';
  }

  void inputKey(String key) {
    HapticHelper.triggerLightImpact();
    HapticHelper.playClickSound();

    if (key == "2nd") {
      toggleSecondMode();
      return;
    }
    if (key == "MC") {
      memoryClear();
      return;
    }
    if (key == "MR") {
      memoryRecall();
      return;
    }
    if (key == "M+") {
      memoryAdd();
      return;
    }
    if (key == "M-") {
      memorySubtract();
      return;
    }
    if (key == "Ans") {
      insertLastAnswer();
      return;
    }
    if (key == "C") {
      clearWorkspace();
      return;
    }
    if (key == "DEL") {
      deleteLast();
      return;
    }
    if (key == "=") {
      evaluate(inputMethod: 'manual');
      return;
    }

    // Smart post-evaluation behavior
    if (_justEvaluated && !_hasError) {
      if (_isBinaryOperator(key) ||
          key == 'mod' ||
          key == '%' ||
          key == '!' ||
          key == 'n!' ||
          key == 'xʸ' ||
          key == 'x²' ||
          key == 'x³') {
        _expression = _result;
      } else if (key == '1/x') {
        _expression = "1/($_result)";
        _justEvaluated = false;
        _hasError = false;
        _saveAndPreview();
        return;
      } else {
        _expression = "";
      }
      _justEvaluated = false;
      _hasError = false;
    } else if (_justEvaluated && _hasError) {
      _expression = "";
      _result = "0";
      _justEvaluated = false;
      _hasError = false;
    }

    // Map market-ready scientific button labels to parser tokens
    switch (key) {
      case "xʸ":
        inputKey("^");
        return;
      case "n!":
        inputKey("!");
        return;
      case "x²":
        if (_expression.isEmpty) return;
        _expression += "^2";
        _saveAndPreview();
        return;
      case "x³":
        if (_expression.isEmpty) return;
        _expression += "^3";
        _saveAndPreview();
        return;
      case "eˣ":
        _expression += "exp(";
        _saveAndPreview();
        return;
      case "10ˣ":
        _expression += "10^(";
        _saveAndPreview();
        return;
      case "√":
        _expression += "sqrt(";
        _saveAndPreview();
        return;
      case "∛":
        _expression += "cbrt(";
        _saveAndPreview();
        return;
      case "|x|":
        _expression += "abs(";
        _saveAndPreview();
        return;
      case "1/x":
        _expression += "1/(";
        _saveAndPreview();
        return;
      case "sin⁻¹":
        _expression += "asin(";
        _saveAndPreview();
        return;
      case "cos⁻¹":
        _expression += "acos(";
        _saveAndPreview();
        return;
      case "tan⁻¹":
        _expression += "atan(";
        _saveAndPreview();
        return;
    }

    // Prevent invalid leading binary operators (allow unary '-')
    if (_expression.isEmpty && (key == '+' || key == '×' || key == '÷' || key == '^' || key == 'mod' || key == '%' || key == '!')) {
      return;
    }

    // Replace duplicate trailing binary operator cleanly
    if (_expression.isNotEmpty && _isBinaryOperator(key)) {
      final lastChar = _expression[_expression.length - 1];
      if (_isBinaryOperator(lastChar) && !(key == '-' && (lastChar == '×' || lastChar == '÷' || lastChar == '^' || lastChar == '('))) {
        _expression = _expression.substring(0, _expression.length - 1) + key;
        _saveAndPreview();
        return;
      }
    }

    // Prevent multiple decimal points inside the same number segment
    if (key == '.') {
      final lastSegment = _expression.split(RegExp(r'[+\-×÷*/^()%]')).last;
      if (lastSegment.contains('.')) return;
      if (lastSegment.isEmpty) {
        _expression += '0.';
        _saveAndPreview();
        return;
      }
    }

    if (key == "sin" || key == "cos" || key == "tan" || key == "log" || key == "ln" || key == "sqrt") {
      _expression += "$key(";
      _saveAndPreview();
      return;
    }

    _expression += key;
    _saveAndPreview();
  }

  void _saveAndPreview() {
    _storage.saveConfig('active_expression', _expression);
    _recomputePreview();
    notifyListeners();
  }

  void _recomputePreview() {
    if (_expression.trim().isEmpty) {
      _previewResult = null;
      return;
    }
    final substituted = _substituteVariables(_expression);
    final candidate = MathParser.tryEvaluate(
      substituted,
      isDegreeMode: _isDegreeMode,
    );
    _previewResult = candidate;
  }

  String _substituteVariables(String raw) {
    String evaluationExpression = raw;
    _variables.forEach((key, val) {
      final numericVal = double.tryParse(val);
      if (numericVal != null && numericVal.isFinite) {
        evaluationExpression = evaluationExpression.replaceAllMapped(
          RegExp('(?<![a-zA-Z])$key(?![a-zA-Z])'),
          (match) => '($val)',
        );
      }
    });
    return evaluationExpression;
  }

  void clearWorkspace() {
    _expression = "";
    _result = "0";
    _previewResult = null;
    _justEvaluated = false;
    _hasError = false;
    _storage.saveConfig('active_expression', "");
    _storage.saveConfig('active_result', "0");
    notifyListeners();
  }

  void deleteLast() {
    if (_expression.isEmpty) return;

    _justEvaluated = false;
    _hasError = false;

    for (final token in _tokenFunctions) {
      if (_expression.endsWith(token)) {
        _expression = _expression.substring(0, _expression.length - token.length);
        _saveAndPreview();
        return;
      }
    }

    _expression = _expression.substring(0, _expression.length - 1);
    _saveAndPreview();
  }

  /// Inserts a formula template from the Formula catalog.
  void injectFormula(String formulaTemplate) {
    if (_justEvaluated) {
      _expression = "";
      _justEvaluated = false;
      _hasError = false;
    }
    _expression += formulaTemplate;
    _saveAndPreview();
  }

  /// Replaces the active workspace with an entry from history.
  void loadFromHistory(HistoryItemModel item) {
    _expression = item.expression;
    _result = item.result;
    _hasError = item.result.startsWith('Error');
    _justEvaluated = !_hasError;
    _storage.saveConfig('active_expression', _expression);
    _storage.saveConfig('active_result', _result);
    _recomputePreview();
    notifyListeners();
  }

  // ==========================================
  // Core Math Evaluation Engine
  // ==========================================

  void evaluate({required String inputMethod}) {
    if (_expression.trim().isEmpty) return;

    HapticHelper.triggerMediumImpact();

    final String evaluationExpression = _substituteVariables(_expression);
    final String calcResult = MathParser.evaluate(
      evaluationExpression,
      isDegreeMode: _isDegreeMode,
    );

    if (!calcResult.startsWith("Error")) {
      _result = calcResult;
      _lastAnswer = calcResult;
      _hasError = false;
      _justEvaluated = true;
      _previewResult = calcResult;
      _equationsSolvedCount++;
      _storage.saveConfig('last_answer', _lastAnswer);
      _storage.saveConfig('equations_solved_count', _equationsSolvedCount);

      final normalizedMethod = inputMethod == 'lens' ? 'scanner' : inputMethod;
      final historyItem = HistoryItemModel(
        id: const Uuid().v4(),
        expression: _expression,
        result: _result,
        timestamp: DateTime.now(),
        inputMethod: normalizedMethod,
      );
      _storage.saveHistory(historyItem);
      _history.insert(0, historyItem);

      _tts.speakAnswer(_result);
    } else {
      _result = calcResult;
      _hasError = true;
      _justEvaluated = true;
      _previewResult = null;
      _tts.speakAnswer("Error in input expression");
    }

    _storage.saveConfig('active_result', _result);
    notifyListeners();
  }

  // ==========================================
  // Handwriting & Scanner Injection Handler
  // ==========================================

  void inputHandwrittenMath(String mathExpression) {
    _expression = mathExpression;
    _justEvaluated = false;
    _hasError = false;
    _storage.saveConfig('active_expression', _expression);
    evaluate(inputMethod: 'handwriting');
  }

  // ==========================================
  // Variable Memory Handlers
  // ==========================================

  /// Saves a validated finite numeric value to a variable slot.
  bool saveVariable(String key, String value) {
    final trimmed = value.trim();
    final parsed = double.tryParse(trimmed);
    if (!_variables.containsKey(key) || parsed == null || !parsed.isFinite) {
      return false;
    }

    final clean = MathParser.formatNumber(parsed);
    _variables[key] = clean;
    _storage.saveConfig('var_$key', clean);
    HapticHelper.triggerMediumImpact();
    _recomputePreview();
    notifyListeners();
    return true;
  }

  // ==========================================
  // Speech Recognition & Voice Commands
  // ==========================================

  /// Processes a quick-try voice phrase or transcript directly without requiring a mic.
  void processVoiceQuery(String phrase) {
    _voiceStatusMessage = null;
    _recognizedSpeechText = phrase;
    final outcome = _parseVoiceTranscripts(phrase);
    if (!outcome.handledCommand && !outcome.didEvaluate && _expression.isNotEmpty) {
      evaluate(inputMethod: 'voice');
      return;
    }
    notifyListeners();
  }

  Future<void> toggleVoiceListening() async {
    HapticHelper.triggerMediumImpact();

    if (_isListening) {
      try {
        await _speech.stop();
      } catch (_) {}
      _isListening = false;
      notifyListeners();
      return;
    }

    bool available = false;
    try {
      available = await _speech.initialize(
        onError: (val) {
          _isListening = false;
          if (val.errorMsg == "error_language_unavailable" ||
              val.errorMsg == "error_speech_timeout") {
            _voiceStatusMessage =
                "Tip: Ensure Google Speech services are enabled and set as the default Assist app in system Settings.";
          } else {
            _voiceStatusMessage =
                "Speech error (${val.errorMsg}). Verify microphone permission and try again.";
          }
          notifyListeners();
        },
        onStatus: (status) {
          if (status == "done" || status == "notListening") {
            _isListening = false;
            notifyListeners();
          }
        },
      );
    } catch (_) {
      available = false;
    }

    if (available) {
      _isListening = true;
      _voiceStatusMessage = null;
      _recognizedSpeechText = "Listening for audio equations...";

      String targetLocale = "en_US";
      try {
        final systemLocale = await _speech.systemLocale();
        if (systemLocale != null) {
          targetLocale = systemLocale.localeId;
        }
      } catch (_) {}

      try {
        await _speech.listen(
          localeId: targetLocale,
          onResult: (result) {
            _recognizedSpeechText = result.recognizedWords;
            final outcome = _parseVoiceTranscripts(result.recognizedWords);
            if (result.finalResult &&
                !outcome.handledCommand &&
                !outcome.didEvaluate &&
                _expression.isNotEmpty) {
              evaluate(inputMethod: 'voice');
              return;
            }
            notifyListeners();
          },
        );
      } catch (_) {
        _isListening = false;
        _voiceStatusMessage = "Could not start microphone stream.";
      }
    } else {
      _voiceStatusMessage =
          "Speech recognition is unavailable on this device. You can tap any quick example chip below to test instantly.";
    }
    notifyListeners();
  }

  /// Parses spoken transcripts using safe word-boundary replacements.
  _VoiceParseOutcome _parseVoiceTranscripts(String words) {
    final String transcript = words.toLowerCase().trim();
    if (transcript.isEmpty) {
      return const _VoiceParseOutcome();
    }

    // 1. Smart Voice Commands
    if (transcript.contains("vox clear workspace") || transcript.contains("vox restart")) {
      clearWorkspace();
      _recognizedSpeechText = "Command: Clear Workspace";
      _voiceStatusMessage = "Workspace cleared";
      return const _VoiceParseOutcome(handledCommand: true);
    }
    if (transcript.contains("vox show history") || transcript.contains("vox open logs")) {
      _recognizedSpeechText = "Command: Show History";
      _voiceStatusMessage = "Switched to History tab";
      setTab(3);
      return const _VoiceParseOutcome(handledCommand: true);
    }
    if (transcript.contains("vox set theme to cyberpunk") ||
        transcript.contains("vox set theme to velvet")) {
      _recognizedSpeechText = "Command: Velvet Theme";
      _voiceStatusMessage = "Theme updated to Velvet";
      setTheme("cyberpunk");
      return const _VoiceParseOutcome(handledCommand: true);
    }
    if (transcript.contains("vox set theme to dark fusion") ||
        transcript.contains("vox set theme to obsidian")) {
      _recognizedSpeechText = "Command: Obsidian Theme";
      _voiceStatusMessage = "Theme updated to Obsidian";
      setTheme("dark_fusion");
      return const _VoiceParseOutcome(handledCommand: true);
    }
    if (transcript.contains("vox set theme to light aurora") ||
        transcript.contains("vox set theme to daylight")) {
      _recognizedSpeechText = "Command: Daylight Theme";
      _voiceStatusMessage = "Theme updated to Daylight";
      setTheme("light_aurora");
      return const _VoiceParseOutcome(handledCommand: true);
    }
    if (transcript.contains("vox export calculations")) {
      _recognizedSpeechText = "Command: Export PDF Report";
      _voiceStatusMessage = "Preparing PDF export...";
      exportHistory(isPdf: true);
      return const _VoiceParseOutcome(handledCommand: true);
    }

    // 2. Spoken Math Normalization (using word boundaries to avoid corrupting words like 'division')
    String translated = transcript;

    final equalsRegex = RegExp(r'\b(equal to|equals|equal|is|makes)\b');
    final bool shouldTriggerEvaluation = equalsRegex.hasMatch(translated);
    translated = translated.replaceAll(equalsRegex, '');

    // Spoken Powers & Functions
    translated = translated
        .replaceAll(RegExp(r'\bsquare root of\b'), 'sqrt(')
        .replaceAll(RegExp(r'\bsqrt of\b'), 'sqrt(')
        .replaceAll(RegExp(r'\bsquare root\b'), 'sqrt(')
        .replaceAll(RegExp(r'\bsquared\b'), '^2')
        .replaceAll(RegExp(r'\bcubed\b'), '^3')
        .replaceAll(RegExp(r'\bto the power of\b'), '^')
        .replaceAll(RegExp(r'\bpower of\b'), '^')
        .replaceAll(RegExp(r'\bpower\b'), '^')
        .replaceAll(RegExp(r'\bpercent of\b'), '%×')
        .replaceAll(RegExp(r'\bpercent\b'), '%')
        .replaceAll(RegExp(r'\bnegative\b'), '-')
        .replaceAll(RegExp(r'\bmodulus\b'), ' mod ')
        .replaceAll(RegExp(r'\bmodulo\b'), ' mod ')
        .replaceAll(RegExp(r'\bopen bracket\b'), '(')
        .replaceAll(RegExp(r'\bclose bracket\b'), ')')
        .replaceAll(RegExp(r'\bopen parenthesis\b'), '(')
        .replaceAll(RegExp(r'\bclose parenthesis\b'), ')')
        .replaceAll(RegExp(r'\b(pi|pie)\b'), 'π');

    // Basic Arithmetic Operators
    translated = translated
        .replaceAll(RegExp(r'\b(multiplied by|multiply by|multiply|times|into)\b'), ' × ')
        .replaceAll(RegExp(r'\b(divided by|divide by|division|divided|over)\b'), ' ÷ ')
        .replaceAll(RegExp(r'\b(plus|add|added to)\b'), ' + ')
        .replaceAll(RegExp(r'\b(minus|subtract|take away)\b'), ' - ')
        .replaceAll(RegExp(r'(?<=[\d\s])\*(?=[\d\s(])'), '×')
        .replaceAll(RegExp(r'(?<=[\d\s])/(?=[\d\s(])'), '÷')
        .replaceAll(RegExp(r'(?<=\d)\s*x\s*(?=\d)', caseSensitive: false), ' × ');

    // Collapse multiple spaces cleanly
    translated = translated.replaceAll(RegExp(r'\s+'), ' ').trim();

    if (translated.isEmpty) {
      return const _VoiceParseOutcome();
    }

    _expression = translated;
    _justEvaluated = false;
    _hasError = false;
    _storage.saveConfig('active_expression', _expression);
    _recomputePreview();

    if (shouldTriggerEvaluation) {
      evaluate(inputMethod: 'voice');
      return const _VoiceParseOutcome(didEvaluate: true);
    }
    return const _VoiceParseOutcome();
  }

  // ==========================================
  // Theme & Export Controls
  // ==========================================

  void setTheme(String themeName) {
    if (themeName != 'dark_fusion' &&
        themeName != 'cyberpunk' &&
        themeName != 'light_aurora') {
      return;
    }
    _activeTheme = themeName;
    AppTheme.currentTheme = themeName;
    _storage.saveConfig('active_theme', themeName);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  Future<String?> exportHistory({required bool isPdf}) async {
    HapticHelper.triggerMediumImpact();
    if (isPdf) {
      return _export.exportHistoryToPdf(_history);
    }
    return _export.exportHistoryToCsv(_history);
  }

  void deleteHistory(String id) {
    _storage.deleteHistory(id);
    _history.removeWhere((item) => item.id == id);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  /// Restores a previously deleted history item (for Undo support).
  void restoreHistory(HistoryItemModel item) {
    _storage.saveHistory(item);
    _history.add(item);
    _history.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    HapticHelper.triggerLightImpact();
    notifyListeners();
  }

  void clearAllHistory() {
    _storage.clearHistory();
    _history.clear();
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }

  // ==========================================
  // Settings Modifiers
  // ==========================================

  void testVoice() {
    HapticHelper.triggerLightImpact();
    _tts.speakPreview();
  }

  void updateSettings({
    required bool haptics,
    required bool sounds,
    required bool tts,
    required double rate,
    required double volume,
  }) {
    _hapticsEnabled = haptics;
    _soundsEnabled = sounds;
    _ttsEnabled = tts;
    _speechRate = rate.clamp(0.0, 1.0);
    _speechVolume = volume.clamp(0.0, 1.0);

    _storage.saveConfig('haptics_enabled', haptics);
    _storage.saveConfig('sounds_enabled', sounds);
    _storage.saveConfig('tts_enabled', tts);
    _storage.saveConfig('speech_rate', _speechRate);
    _storage.saveConfig('speech_volume', _speechVolume);

    HapticHelper.configure(enableHaptics: haptics, enableSounds: sounds);
    _tts.updateSettings(
      enabled: tts,
      volume: _speechVolume,
      rate: _speechRate,
      pitch: 1.0,
    );
    notifyListeners();
  }

  void resetPreferences() {
    _hapticsEnabled = true;
    _soundsEnabled = true;
    _ttsEnabled = true;
    _speechRate = 0.5;
    _speechVolume = 1.0;
    _isDegreeMode = false;
    _weeklyGoal = 50;
    _activeTheme = 'dark_fusion';
    AppTheme.currentTheme = 'dark_fusion';

    _storage.saveConfig('haptics_enabled', true);
    _storage.saveConfig('sounds_enabled', true);
    _storage.saveConfig('tts_enabled', true);
    _storage.saveConfig('speech_rate', 0.5);
    _storage.saveConfig('speech_volume', 1.0);
    _storage.saveConfig('is_degree_mode', false);
    _storage.saveConfig('weekly_goal', 50);
    _storage.saveConfig('active_theme', 'dark_fusion');

    HapticHelper.configure(enableHaptics: true, enableSounds: true);
    _tts.updateSettings(enabled: true, volume: 1.0, rate: 0.5, pitch: 1.0);
    HapticHelper.triggerMediumImpact();
    notifyListeners();
  }
}
