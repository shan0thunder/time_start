import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// 已保存的正计时任务（模板）
///
/// 可从仪表盘保存，也可在任务管理中管理。
/// "使用"后会在仪表盘创建对应的正计时器。
class SavedTimerTask {
  final String id;
  String name;
  Duration maxDuration;
  Color timerColor;

  SavedTimerTask({
    String? id,
    required this.name,
    required this.maxDuration,
    this.timerColor = const Color(0xFF6C63FF),
  }) : id = id ?? const Uuid().v4();

  /// 最大时长格式化
  String get maxFormatted {
    final h = maxDuration.inHours;
    final m = maxDuration.inMinutes.remainder(60);
    if (h > 0 && m > 0) return '$h小时$m分';
    if (h > 0) return '$h小时';
    return '${m}分钟';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'maxDurationSeconds': maxDuration.inSeconds,
        'timerColorValue': timerColor.toARGB32(),
      };

  factory SavedTimerTask.fromJson(Map<String, dynamic> json) {
    return SavedTimerTask(
      id: json['id'] as String,
      name: json['name'] as String,
      maxDuration: Duration(seconds: json['maxDurationSeconds'] as int),
      timerColor: Color(json['timerColorValue'] as int),
    );
  }

  SavedTimerTask copyWith({
    String? name,
    Duration? maxDuration,
    Color? timerColor,
  }) {
    return SavedTimerTask(
      id: id,
      name: name ?? this.name,
      maxDuration: maxDuration ?? this.maxDuration,
      timerColor: timerColor ?? this.timerColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is SavedTimerTask && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
