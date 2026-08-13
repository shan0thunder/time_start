import 'package:flutter/material.dart';

/// 一次完成的专注会话记录
class FocusSession {
  final String id;
  final String timerName;
  final Color timerColor;
  final Duration maxDuration;
  final Duration actualDuration;
  final DateTime completedAt;

  FocusSession({
    required this.id,
    required this.timerName,
    required this.timerColor,
    required this.maxDuration,
    required this.actualDuration,
    required this.completedAt,
  });

  /// 完成日期（只看年月日）
  DateTime get dateKey =>
      DateTime(completedAt.year, completedAt.month, completedAt.day);

  double get completionRate =>
      maxDuration.inSeconds > 0
          ? (actualDuration.inSeconds / maxDuration.inSeconds).clamp(0.0, 1.0)
          : 0.0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'timerName': timerName,
        'timerColorValue': timerColor.toARGB32(),
        'maxDurationSeconds': maxDuration.inSeconds,
        'actualDurationSeconds': actualDuration.inSeconds,
        'completedAt': completedAt.toIso8601String(),
      };

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] as String,
      timerName: json['timerName'] as String,
      timerColor: Color(json['timerColorValue'] as int),
      maxDuration: Duration(seconds: json['maxDurationSeconds'] as int),
      actualDuration: Duration(seconds: json['actualDurationSeconds'] as int),
      completedAt: DateTime.parse(json['completedAt'] as String),
    );
  }
}
