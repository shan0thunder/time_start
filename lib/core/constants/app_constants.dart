/// 应用全局常量
class AppConstants {
  AppConstants._();

  /// 应用名称
  static const String appName = 'Time Start';

  /// 应用版本
  static const String appVersion = '1.0.0';

  /// 数据库名称
  static const String databaseName = 'time_start.db';

  /// SharedPreferences 键
  static const String themeModeKey = 'theme_mode';
  static const String firstLaunchKey = 'first_launch';
  static const String languageKey = 'language';

  /// 动画时长
  static const Duration defaultAnimationDuration = Duration(milliseconds: 300);
  static const Duration fastAnimationDuration = Duration(milliseconds: 150);
  static const Duration slowAnimationDuration = Duration(milliseconds: 600);

  /// 页面边距
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;

  /// 卡片圆角
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
}
