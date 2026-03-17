import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/settings_repository.dart';
import '../../domain/settings/app_settings.dart';

final appSettingsProvider =
    NotifierProvider<AppSettingsController, AppSettings>(
      AppSettingsController.new,
    );

class AppSettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final repo = ref.read(settingsRepositoryProvider);

    return AppSettings(
      keepScreenOn: repo.getBool(
        SettingsKeys.keepScreenOn,
        defaultValue: AppSettings.defaults.keepScreenOn,
      ),
      vibrationEnabled: repo.getBool(
        SettingsKeys.vibrationEnabled,
        defaultValue: AppSettings.defaults.vibrationEnabled,
      ),
      autoAdvance: repo.getBool(
        SettingsKeys.autoAdvance,
        defaultValue: AppSettings.defaults.autoAdvance,
      ),
      totalCountdownMode: repo.getBool(
        SettingsKeys.totalCountdownMode,
        defaultValue: AppSettings.defaults.totalCountdownMode,
      ),
      pacingThresholdRatio: repo.getDouble(
        SettingsKeys.pacingThresholdRatio,
        defaultValue: AppSettings.defaults.pacingThresholdRatio,
      ),
    );
  }

  SettingsRepository get _repo => ref.read(settingsRepositoryProvider);

  Future<void> setKeepScreenOn(bool v) async {
    await _repo.setBool(SettingsKeys.keepScreenOn, v);
    state = state.copyWith(keepScreenOn: v);
  }

  Future<void> setVibrationEnabled(bool v) async {
    await _repo.setBool(SettingsKeys.vibrationEnabled, v);
    state = state.copyWith(vibrationEnabled: v);
  }

  Future<void> setAutoAdvance(bool v) async {
    await _repo.setBool(SettingsKeys.autoAdvance, v);
    state = state.copyWith(autoAdvance: v);
  }

  Future<void> setTotalCountdownMode(bool v) async {
    await _repo.setBool(SettingsKeys.totalCountdownMode, v);
    state = state.copyWith(totalCountdownMode: v);
  }

  Future<void> setPacingThresholdRatio(double v) async {
    await _repo.setDouble(SettingsKeys.pacingThresholdRatio, v);
    state = state.copyWith(pacingThresholdRatio: v);
  }
}
