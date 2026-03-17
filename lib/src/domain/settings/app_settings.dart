class AppSettings {
  const AppSettings({
    required this.keepScreenOn,
    required this.vibrationEnabled,
    required this.autoAdvance,
    required this.totalCountdownMode,
    required this.pacingThresholdRatio,
  });

  /// 屏幕常亮（答辩模式/提词器）
  final bool keepScreenOn;

  /// 震动提醒开关
  final bool vibrationEnabled;

  /// 段落倒计时到 0 自动进入下一段
  final bool autoAdvance;

  /// true=显示剩余；false=显示已用
  final bool totalCountdownMode;

  /// 0.03 / 0.05 / 0.08
  final double pacingThresholdRatio;

  static const defaults = AppSettings(
    keepScreenOn: true,
    vibrationEnabled: true,
    autoAdvance: false,
    totalCountdownMode: true,
    pacingThresholdRatio: 0.05,
  );

  AppSettings copyWith({
    bool? keepScreenOn,
    bool? vibrationEnabled,
    bool? autoAdvance,
    bool? totalCountdownMode,
    double? pacingThresholdRatio,
  }) {
    return AppSettings(
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      autoAdvance: autoAdvance ?? this.autoAdvance,
      totalCountdownMode: totalCountdownMode ?? this.totalCountdownMode,
      pacingThresholdRatio: pacingThresholdRatio ?? this.pacingThresholdRatio,
    );
  }
}
