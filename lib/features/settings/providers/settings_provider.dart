import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';

/// 设置项数据模型
class AppSettings {
  final bool notificationsEnabled;
  final bool vibrationEnabled;
  final bool autoBackup;

  const AppSettings({
    this.notificationsEnabled = true,
    this.vibrationEnabled = true,
    this.autoBackup = false,
  });

  AppSettings copyWith({
    bool? notificationsEnabled,
    bool? vibrationEnabled,
    bool? autoBackup,
  }) {
    return AppSettings(
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      autoBackup: autoBackup ?? this.autoBackup,
    );
  }
}

/// 设置页面状态管理
class SettingsProvider extends ChangeNotifier {
  AppSettings _settings = const AppSettings();
  bool _isLoading = false;

  AppSettings get settings => _settings;
  bool get isLoading => _isLoading;

  /// 加载设置
  Future<void> loadSettings() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();

      _settings = AppSettings(
        notificationsEnabled: prefs.getBool('notifications') ?? true,
        vibrationEnabled: prefs.getBool('vibration') ?? true,
        autoBackup: prefs.getBool('auto_backup') ?? false,
      );
    } catch (e) {
      debugPrint('加载设置失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// 切换通知
  Future<void> toggleNotifications() async {
    _settings = _settings.copyWith(
      notificationsEnabled: !_settings.notificationsEnabled,
    );
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notifications', _settings.notificationsEnabled);
  }

  /// 切换震动
  Future<void> toggleVibration() async {
    _settings = _settings.copyWith(
      vibrationEnabled: !_settings.vibrationEnabled,
    );
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('vibration', _settings.vibrationEnabled);
  }

  /// 切换自动备份
  Future<void> toggleAutoBackup() async {
    _settings = _settings.copyWith(
      autoBackup: !_settings.autoBackup,
    );
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('auto_backup', _settings.autoBackup);
  }
}
