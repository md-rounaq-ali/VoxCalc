import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/calculator/data/models/history_item_model.dart';

/// Local database coordinator using Hive for super-fast offline persistence.
/// Operates 100% locally with zero cloud dependencies.
class StorageService {
  static const String _historyBoxName = "voxcalc_history";
  static const String _settingsBoxName = "voxcalc_settings";
  static const String _ratesCacheKey = "cached_currency_rates_json";
  static const String _ratesTimeKey = "cached_currency_rates_time";

  /// Initializes the local database on the device.
  Future<void> initialize() async {
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(HistoryItemModelAdapter());
    }

    await Hive.openBox<HistoryItemModel>(_historyBoxName);
    await Hive.openBox(_settingsBoxName);
  }

  // ==========================================
  // Calculation History Methods
  // ==========================================

  /// Returns all stored history logs, sorted by timestamp descending.
  List<HistoryItemModel> getHistory() {
    final box = Hive.box<HistoryItemModel>(_historyBoxName);
    final list = box.values.toList();
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  /// Adds or updates a calculation result log in the history cache.
  Future<void> saveHistory(HistoryItemModel item) async {
    final box = Hive.box<HistoryItemModel>(_historyBoxName);
    await box.put(item.id, item);
  }

  /// Deletes an individual history log from storage.
  Future<void> deleteHistory(String id) async {
    final box = Hive.box<HistoryItemModel>(_historyBoxName);
    await box.delete(id);
  }

  /// Clears the entire database of history logs.
  Future<void> clearHistory() async {
    final box = Hive.box<HistoryItemModel>(_historyBoxName);
    await box.clear();
  }

  // ==========================================
  // Currency Offline Cache
  // ==========================================

  /// Saves live exchange rates locally for offline use.
  Future<void> saveCachedCurrencyRates(Map<String, double> rates) async {
    final box = Hive.box(_settingsBoxName);
    await box.put(_ratesCacheKey, json.encode(rates));
    await box.put(_ratesTimeKey, DateTime.now().toIso8601String());
  }

  /// Loads cached exchange rates if available.
  Map<String, double> getCachedCurrencyRates() {
    final box = Hive.box(_settingsBoxName);
    final raw = box.get(_ratesCacheKey);
    if (raw is! String || raw.isEmpty) return {};
    try {
      final decoded = json.decode(raw) as Map<String, dynamic>;
      final parsed = <String, double>{};
      decoded.forEach((key, value) {
        if (value is num) {
          parsed[key] = value.toDouble();
        }
      });
      return parsed;
    } catch (_) {
      return {};
    }
  }

  /// Loads the timestamp when currency rates were last cached.
  DateTime? getCachedCurrencyRatesTime() {
    final box = Hive.box(_settingsBoxName);
    final raw = box.get(_ratesTimeKey);
    if (raw is! String) return null;
    return DateTime.tryParse(raw);
  }

  // ==========================================
  // Stateful Hydration & Preference Configs
  // ==========================================

  Future<void> saveConfig(String key, dynamic value) async {
    final box = Hive.box(_settingsBoxName);
    await box.put(key, value);
  }

  dynamic getConfig(String key, {dynamic defaultValue}) {
    final box = Hive.box(_settingsBoxName);
    return box.get(key, defaultValue: defaultValue);
  }

  Future<void> clearPreferences() async {
    final box = Hive.box(_settingsBoxName);
    await box.clear();
  }
}
