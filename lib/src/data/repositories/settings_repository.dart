import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../hive/hive_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((_) {
  return SettingsRepository();
});

class SettingsKeys {
  static const isPro = 'isPro';

  static const keepScreenOn = 'keepScreenOn';
  static const vibrationEnabled = 'vibrationEnabled';

  static const autoAdvance = 'autoAdvance';
  static const totalCountdownMode = 'totalCountdownMode';
  static const pacingThresholdRatio = 'pacingThresholdRatio';
}

class SettingsRepository {
  bool getBool(String key, {required bool defaultValue}) {
    try {
      final box = HiveService.settingsBox();
      final v = box.get(key);
      if (v is bool) return v;
      return defaultValue;
    } catch (_) {
      // Hive not initialized (e.g. widget tests)
      return defaultValue;
    }
  }

  int getInt(String key, {required int defaultValue}) {
    try {
      final box = HiveService.settingsBox();
      final v = box.get(key);
      if (v is int) return v;
      return defaultValue;
    } catch (_) {
      return defaultValue;
    }
  }

  double getDouble(String key, {required double defaultValue}) {
    try {
      final box = HiveService.settingsBox();
      final v = box.get(key);
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return defaultValue;
    } catch (_) {
      return defaultValue;
    }
  }

  Future<void> setBool(String key, bool value) async {
    try {
      final box = HiveService.settingsBox();
      await box.put(key, value);
    } catch (_) {
      // ignore
    }
  }

  Future<void> setInt(String key, int value) async {
    try {
      final box = HiveService.settingsBox();
      await box.put(key, value);
    } catch (_) {
      // ignore
    }
  }

  Future<void> setDouble(String key, double value) async {
    try {
      final box = HiveService.settingsBox();
      await box.put(key, value);
    } catch (_) {
      // ignore
    }
  }
}
