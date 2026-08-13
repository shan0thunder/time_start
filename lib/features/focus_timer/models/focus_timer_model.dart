import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// 计时器状态
enum TimerStatus {
  /// 未开始
  idle,

  /// 正在计时
  running,

  /// 已暂停
  paused,

  /// 已完成（到达设定时长）
  completed,
}

/// 正计时器数据模型
class FocusTimerModel {
  final String id;
  String name;
  Duration maxDuration;
  Color timerColor;
  TimerStatus status;

  /// 累计已计时长（不含当前运行段）
  Duration accumulated;

  /// 当前运行段的开始时间
  DateTime? _sessionStart;

  /// 暂停时已消耗的秒数（用于恢复显示）
  int pausedElapsedSeconds;

  /// 是否来自已保存任务（完成后自动从仪表盘移除）
  bool isFromSavedTask;

  /// 关联的已保存任务 ID
  String? savedTaskId;

  FocusTimerModel({
    String? id,
    required this.name,
    required this.maxDuration,
    this.timerColor = const Color(0xFF6C63FF),
    this.status = TimerStatus.idle,
    this.accumulated = Duration.zero,
    this.pausedElapsedSeconds = 0,
    this.isFromSavedTask = false,
    this.savedTaskId,
  })  : id = id ?? const Uuid().v4(),
        _sessionStart = null;

  /// 当前总计时长（累计 + 当前会话）
  Duration get elapsed {
    if (_sessionStart == null) return accumulated;
    return accumulated + DateTime.now().difference(_sessionStart!);
  }

  /// 进度比例（0.0 ~ 1.0）
  double get progress {
    if (maxDuration.inSeconds <= 0) return 0.0;
    return (elapsed.inSeconds / maxDuration.inSeconds).clamp(0.0, 1.0);
  }

  /// 是否已完成
  bool get isCompleted => elapsed >= maxDuration;

  /// 是否正在运行
  bool get isRunning => status == TimerStatus.running;

  /// 格式化已用时间 HH:MM:SS
  String get elapsedFormatted {
    final e = elapsed;
    final h = e.inHours;
    final m = e.inMinutes.remainder(60);
    final s = e.inSeconds.remainder(60);
    if (h > 0) {
      return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
    }
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  /// 格式化最大时长（显示用）
  String get maxFormatted {
    final h = maxDuration.inHours;
    final m = maxDuration.inMinutes.remainder(60);
    if (h > 0 && m > 0) return '$h小时$m分';
    if (h > 0) return '$h小时';
    return '${m}分钟';
  }

  /// 开始计时
  void start() {
    status = TimerStatus.running;
    _sessionStart = DateTime.now();
  }

  /// 暂停计时
  void pause() {
    if (status != TimerStatus.running) return;
    accumulated = elapsed;
    _sessionStart = null;
    status = TimerStatus.paused;
  }

  /// 恢复计时
  void resume() {
    if (status != TimerStatus.paused) return;
    status = TimerStatus.running;
    _sessionStart = DateTime.now();
  }

  /// 重置计时器
  void reset() {
    accumulated = Duration.zero;
    _sessionStart = null;
    status = TimerStatus.idle;
    pausedElapsedSeconds = 0;
  }

  /// 完成计时
  void complete() {
    accumulated = elapsed;
    _sessionStart = null;
    status = TimerStatus.completed;
  }

  /// 更新设置
  void updateSettings({
    required String newName,
    required Duration newMaxDuration,
    required Color newColor,
  }) {
    name = newName;
    maxDuration = newMaxDuration;
    timerColor = newColor;
  }

  /// 序列化到 JSON（用于持久化）
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'maxDurationSeconds': maxDuration.inSeconds,
        'timerColorValue': timerColor.toARGB32(),
        'status': status.name,
        'accumulatedSeconds': accumulated.inSeconds,
        if (savedTaskId != null) 'savedTaskId': savedTaskId,
      };

  /// 从 JSON 反序列化
  factory FocusTimerModel.fromJson(Map<String, dynamic> json) {
    final model = FocusTimerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      maxDuration: Duration(seconds: json['maxDurationSeconds'] as int),
      timerColor: Color(json['timerColorValue'] as int),
      status: TimerStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => TimerStatus.idle,
      ),
      accumulated: Duration(seconds: json['accumulatedSeconds'] as int? ?? 0),
    );
    // 如果序列化前是 running 状态，恢复后改为 paused
    if (model.status == TimerStatus.running) {
      model.status = TimerStatus.paused;
    }
    return model;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is FocusTimerModel && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
