import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../models/focus_timer_model.dart';
import '../services/timer_notification_service.dart';

/// 专注计时器状态管理
///
/// 管理多个计时器，同一时间只有一个能运行。
class FocusTimerProvider extends ChangeNotifier {
  final List<FocusTimerModel> _timers = [];
  Timer? _tickTimer;
  String? _activeTimerId;
  final TimerNotificationService _notifService = TimerNotificationService();

  /// 计时完成回调（由 UI 层注入，用于记录统计等）
  void Function(String name, Color color, Duration max, Duration actual)?
      onTimerCompleted;

  /// 已处理的完成事件 ID 集合，防止重复记录
  final Set<String> _handledCompletionIds = {};

  /// 通知更新节流计数器
  int _notificationThrottle = 0;

  FocusTimerProvider() {
    _initNotificationService();
    _loadTimers();
  }

  // ──── Getter ────

  /// 所有计时器
  List<FocusTimerModel> get timers => List.unmodifiable(_timers);

  /// 当前正在运行的计时器（或暂停的）
  FocusTimerModel? get activeTimer {
    if (_activeTimerId == null) return null;
    return _timers.cast<FocusTimerModel?>().firstWhere(
          (t) => t!.id == _activeTimerId,
          orElse: () => null,
        );
  }

  /// 是否有计时器正在运行
  bool get hasRunningTimer =>
      _timers.any((t) => t.status == TimerStatus.running);

  // ──── 初始化 ────

  Future<void> _initNotificationService() async {
    await _notifService.initialize();

    // 注入通知动作回调
    _notifService.onPause = () {
      if (_activeTimerId != null) pauseTimer(_activeTimerId!);
    };
    _notifService.onResume = () {
      if (_activeTimerId != null) resumeTimer(_activeTimerId!);
    };
    _notifService.onStop = () {
      if (_activeTimerId != null) stopTimer(_activeTimerId!);
    };
  }

  // ──── 计时器管理 ────

  /// 创建新计时器
  Future<void> createTimer({
    required String name,
    required Duration maxDuration,
    Color color = const Color(0xFF6C63FF),
  }) async {
    final timer = FocusTimerModel(
      name: name,
      maxDuration: maxDuration,
      timerColor: color,
    );
    _timers.add(timer);
    await _saveTimers();
    notifyListeners();
  }

  /// 删除计时器
  Future<void> deleteTimer(String id) async {
    // 如果删除的是活动计时器，先停止
    if (_activeTimerId == id) {
      await _stopActiveTimer();
    }
    _timers.removeWhere((t) => t.id == id);
    await _saveTimers();
    notifyListeners();
  }

  /// 更新计时器设置
  Future<void> updateTimerSettings({
    required String id,
    required String name,
    required Duration maxDuration,
    required Color color,
  }) async {
    final timer = _timers.firstWhere((t) => t.id == id);
    timer.updateSettings(
      newName: name,
      newMaxDuration: maxDuration,
      newColor: color,
    );
    // 如果更新后当前已计时长超过新最大时长，标记完成
    if (timer.elapsed >= timer.maxDuration) {
      timer.complete();
      if (_activeTimerId == id) await _stopActiveTimer();
    }
    await _saveTimers();
    notifyListeners();
  }

  // ──── 计时控制 ────

  /// 开始计时
  Future<void> startTimer(String id) async {
    // 如果有其他正在运行的，先暂停它
    if (hasRunningTimer) {
      await pauseActiveTimer();
    }

    final timer = _timers.firstWhere((t) => t.id == id);
    if (timer.status == TimerStatus.completed) {
      timer.reset();
    }
    // 新一次运行前清除旧的完成标记，避免防重复守卫残留
    _handledCompletionIds.remove(id);
    timer.start();
    _activeTimerId = id;
    _startTick();

    await _showNotification(timer);
    await _saveTimers();
    notifyListeners();
  }

  /// 暂停计时
  Future<void> pauseTimer(String id) async {
    final timer = _timers.firstWhere((t) => t.id == id);
    if (timer.status != TimerStatus.running) return;

    timer.pause();
    _stopTickIfNoActive();

    await _showNotification(timer);
    await _saveTimers();
    notifyListeners();
  }

  /// 暂停当前活跃计时器
  Future<void> pauseActiveTimer() async {
    if (_activeTimerId == null) return;
    await pauseTimer(_activeTimerId!);
  }

  /// 继续计时
  Future<void> resumeTimer(String id) async {
    // 如果有其他正在运行的，先暂停它
    if (hasRunningTimer) {
      // 如果正是自己要继续的，跳过
      final active = _timers.firstWhere((t) => t.status == TimerStatus.running,
          orElse: () => _timers.first);
      if (active.id != id) {
        await pauseTimer(active.id);
      }
    }

    final timer = _timers.firstWhere((t) => t.id == id);
    if (timer.status != TimerStatus.paused) return;

    timer.resume();
    _activeTimerId = id;
    _startTick();

    await _showNotification(timer);
    await _saveTimers();
    notifyListeners();
  }

  /// 停止计时器（结束计时）
  Future<void> stopTimer(String id) async {
    // 防止重复完成回调
    if (_handledCompletionIds.contains(id)) return;
    _handledCompletionIds.add(id);

    final timer = _timers.firstWhere((t) => t.id == id);
    final completedName = timer.name;
    final completedColor = timer.timerColor;
    final completedMax = timer.maxDuration;
    final completedActual = timer.elapsed;

    timer.complete();
    if (_activeTimerId == id) {
      _activeTimerId = null;
      _stopTickIfNoActive();
    }

    // 记录完成回调
    onTimerCompleted
        ?.call(completedName, completedColor, completedMax, completedActual);

    // 来自已保存任务 → 完成后自动从仪表盘移除
    if (timer.isFromSavedTask) {
      _timers.removeWhere((t) => t.id == timer.id);
    }

    await _notifService.cancelNotification();
    await _saveTimers();
    notifyListeners();
  }

  /// 重置计时器
  Future<void> resetTimer(String id) async {
    final timer = _timers.firstWhere((t) => t.id == id);
    _handledCompletionIds.remove(id); // 重置后允许重新计时并再次触发完成
    timer.reset();
    if (_activeTimerId == id) {
      _activeTimerId = null;
      _stopTickIfNoActive();
    }

    await _notifService.cancelNotification();
    await _saveTimers();
    notifyListeners();
  }

  /// 从仪表盘移除计时器（手动删除）
  Future<void> removeTimer(String id) async {
    _stopTickIfNoActive();
    _timers.removeWhere((t) => t.id == id);
    if (_activeTimerId == id) {
      _activeTimerId = null;
    }
    await _notifService.cancelNotification();
    await _saveTimers();
    notifyListeners();
  }

  /// 从已保存任务模板创建计时器并加入仪表盘
  Future<void> addTimerFromTemplate({
    required String name,
    required Duration maxDuration,
    required Color timerColor,
    required String savedTaskId,
  }) async {
    final timer = FocusTimerModel(
      name: name,
      maxDuration: maxDuration,
      timerColor: timerColor,
      isFromSavedTask: true,
      savedTaskId: savedTaskId,
    );
    _timers.add(timer);
    await _saveTimers();
    notifyListeners();
  }

  // ──── 内部逻辑 ────

  /// 停止当前活动计时器（内部使用）
  Future<void> _stopActiveTimer() async {
    if (_activeTimerId == null) return;
    final timer = activeTimer;
    if (timer != null) {
      timer.complete();
    }
    _activeTimerId = null;
    _stopTickIfNoActive();
    await _notifService.cancelNotification();
  }

  /// 开始每秒 tick
  void _startTick() {
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _onTick();
    });
  }

  /// 每秒触发：更新显示、检查是否完成、更新通知
  void _onTick() {
    if (_activeTimerId == null) {
      _stopTickIfNoActive();
      return;
    }

    final timer = activeTimer;
    if (timer == null) {
      _stopTickIfNoActive();
      return;
    }

    // 检查是否到达设定时长
    if (timer.elapsed >= timer.maxDuration) {
      // 防止重复完成回调
      if (_handledCompletionIds.contains(timer.id)) {
        _stopTickIfNoActive();
        return;
      }
      _handledCompletionIds.add(timer.id);

      final completedName = timer.name;
      final completedColor = timer.timerColor;
      final completedMax = timer.maxDuration;
      final completedActual = timer.elapsed;

      timer.complete();
      _activeTimerId = null;
      _stopTickIfNoActive();
      _notifService.cancelNotification();

      // 记录完成回调
      onTimerCompleted
          ?.call(completedName, completedColor, completedMax, completedActual);

      // 来自已保存任务 → 完成后自动从仪表盘移除
      if (timer.isFromSavedTask) {
        _timers.removeWhere((t) => t.id == timer.id);
      }

      _saveTimers();
      notifyListeners();
      return;
    }

    // 节流更新通知：每 5 秒刷新一次，减少 IPC 开销
    _notificationThrottle++;
    if (_notificationThrottle >= 5) {
      _notificationThrottle = 0;
      _notifService.showTimerNotification(timer);
    }
    notifyListeners();
  }

  /// 没有活跃计时器时停止 tick
  void _stopTickIfNoActive() {
    if (!_timers.any((t) => t.status == TimerStatus.running)) {
      _tickTimer?.cancel();
      _tickTimer = null;
    }
  }

  /// 显示/更新通知
  Future<void> _showNotification(FocusTimerModel timer) async {
    await _notifService.showTimerNotification(timer);
  }

  // ──── 持久化 ────

  static const String _storageKey = 'focus_timers';

  Future<void> _saveTimers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = _timers.map((t) => t.toJson()).toList();
      await prefs.setString(_storageKey, jsonEncode(jsonList));
    } catch (_) {}
  }

  Future<void> _loadTimers() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data == null || data.isEmpty) return;

      final List<dynamic> jsonList = jsonDecode(data);
      _timers.clear();
      for (final json in jsonList) {
        _timers.add(FocusTimerModel.fromJson(json as Map<String, dynamic>));
      }
      notifyListeners();
    } catch (_) {}
  }

  /// 获取预设颜色列表
  static const List<Color> presetColors = [
    Color(0xFF6C63FF), // 紫色
    Color(0xFF00D9A6), // 绿色
    Color(0xFFFF6B6B), // 红色
    Color(0xFF74B9FF), // 蓝色
    Color(0xFFFDCB6E), // 黄色
    Color(0xFFE17055), // 橙色
    Color(0xFFA29BFE), // 淡紫
    Color(0xFF55EFC4), // 薄荷
  ];

  @override
  void dispose() {
    _tickTimer?.cancel();
    _notifService.dispose();
    super.dispose();
  }
}
