import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/focus_session.dart';

/// 专注统计状态管理
///
/// 记录每次完成的专注会话，提供统计数据。
class StatsProvider extends ChangeNotifier {
  List<FocusSession> _sessions = [];

  StatsProvider() {
    _loadSessions();
  }

  List<FocusSession> get sessions => List.unmodifiable(_sessions);

  // ──── 统计指标 ────

  /// 总会话数
  int get totalSessions => _sessions.length;

  /// 今日会话数
  int get todaySessions {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    return _sessions.where((s) => s.dateKey == todayKey).length;
  }

  /// 总专注时长（格式化）
  String get totalDurationFormatted {
    final totalSec =
        _sessions.fold<int>(0, (sum, s) => sum + s.actualDuration.inSeconds);
    final h = totalSec ~/ 3600;
    final m = (totalSec % 3600) ~/ 60;
    if (h > 0) return '${h}小时${m}分';
    return '${m}分钟';
  }

  /// 今日专注时长
  Duration get todayDuration {
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    return _sessions
        .where((s) => s.dateKey == todayKey)
        .fold<Duration>(Duration.zero,
            (sum, s) => sum + s.actualDuration);
  }

  /// 获取指定日期的会话
  List<FocusSession> getSessionsForDate(DateTime date) {
    final key = DateTime(date.year, date.month, date.day);
    return _sessions.where((s) => s.dateKey == key).toList();
  }

  /// 记录一次完成的会话
  Future<void> recordSession({
    required String timerName,
    required Color timerColor,
    required Duration maxDuration,
    required Duration actualDuration,
  }) async {
    final session = FocusSession(
      id: const Uuid().v4(),
      timerName: timerName,
      timerColor: timerColor,
      maxDuration: maxDuration,
      actualDuration: actualDuration,
      completedAt: DateTime.now(),
    );
    _sessions.add(session);
    await _saveSessions();
    notifyListeners();
  }

  // ──── 持久化 ────

  static const String _storageKey = 'focus_sessions';

  Future<void> _saveSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _storageKey, jsonEncode(_sessions.map((s) => s.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> _loadSessions() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data != null && data.isNotEmpty) {
        final list = jsonDecode(data) as List<dynamic>;
        _sessions = list
            .map((e) => FocusSession.fromJson(e as Map<String, dynamic>))
            .toList();
      }
    } catch (_) {}
  }
}
