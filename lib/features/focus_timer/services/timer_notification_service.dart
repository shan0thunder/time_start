import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/focus_timer_model.dart';

/// 专注计时通知服务
///
/// 负责在锁屏和状态栏显示计时器信息，支持从通知栏暂停/继续/结束。
class TimerNotificationService {
  TimerNotificationService._();

  static final TimerNotificationService _instance =
      TimerNotificationService._();
  factory TimerNotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const int _notificationId = 1001;
  static const String _channelId = 'focus_timer';
  static const String _channelName = '专注计时';

  // 通知动作标识
  static const String actionPause = 'pause';
  static const String actionResume = 'resume';
  static const String actionStop = 'stop';

  /// 外部回调：由 Provider 注入
  VoidCallback? onPause;
  VoidCallback? onResume;
  VoidCallback? onStop;

  /// 初始化通知插件
  Future<void> initialize() async {
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    await _plugin.initialize(
      const InitializationSettings(android: androidSettings),
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    // 创建通知渠道
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            _channelId,
            _channelName,
            description: '专注计时器状态通知',
            importance: Importance.high,
            playSound: false,
            enableVibration: false,
          ),
        );

    _initialized = true;
  }

  /// 处理通知动作回调
  void _onNotificationResponse(NotificationResponse response) {
    switch (response.actionId) {
      case actionPause:
        onPause?.call();
        break;
      case actionResume:
        onResume?.call();
        break;
      case actionStop:
        onStop?.call();
        break;
    }
  }

  /// 显示/更新计时器通知
  Future<void> showTimerNotification(FocusTimerModel timer) async {
    if (!_initialized) await initialize();

    final isRunning = timer.status == TimerStatus.running;
    final progress = timer.progress;
    final progressPercent = (progress * 100).round();

    // Android 通知详情
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: '专注计时器状态通知',
      importance: Importance.high,
      priority: Priority.high,
      ongoing: true,
      autoCancel: false,
      showWhen: false,
      usesChronometer: false,
      category: AndroidNotificationCategory.service,
      fullScreenIntent: true,
      showProgress: true,
      maxProgress: 100,
      progress: progressPercent,
      actions: [
        if (isRunning)
          const AndroidNotificationAction(actionPause, '⏸ 暂停',
              showsUserInterface: false)
        else
          const AndroidNotificationAction(actionResume, '▶ 继续',
              showsUserInterface: false),
        const AndroidNotificationAction(actionStop, '⏹ 结束',
            showsUserInterface: false),
      ],
    );

    await _plugin.show(
      _notificationId,
      '⏱ ${timer.name}',
      '${timer.elapsedFormatted} / ${timer.maxFormatted}',
      NotificationDetails(android: androidDetails),
    );
  }

  /// 取消通知
  Future<void> cancelNotification() async {
    await _plugin.cancel(_notificationId);
  }

  /// 关闭时清理
  Future<void> dispose() async {
    await cancelNotification();
  }
}
