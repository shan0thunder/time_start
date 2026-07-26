import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/diary_entry.dart';

/// 日记状态管理
class DiaryProvider extends ChangeNotifier {
  List<DiaryEntry> _entries = [];

  DiaryProvider() {
    _loadEntries();
  }

  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  /// 获取指定日期的日记
  DiaryEntry? getEntryForDate(DateTime date) {
    final key = DateTime(date.year, date.month, date.day);
    try {
      return _entries.firstWhere((e) => e.dateKey == key);
    } catch (_) {
      return null;
    }
  }

  /// 保存/更新日记
  Future<void> saveEntry({
    String? id,
    required DateTime date,
    required String title,
    required String content,
    required String mood,
  }) async {
    final dateKey = DateTime(date.year, date.month, date.day);
    final existingIndex = _entries.indexWhere((e) => e.dateKey == dateKey);

    if (existingIndex >= 0) {
      // 更新
      _entries[existingIndex].title = title;
      _entries[existingIndex].content = content;
      _entries[existingIndex].mood = mood;
      _entries[existingIndex].updatedAt = DateTime.now();
    } else {
      // 新建
      _entries.add(DiaryEntry(
        id: id,
        date: dateKey,
        title: title,
        content: content,
        mood: mood,
      ));
    }
    await _saveEntries();
    notifyListeners();
  }

  /// 删除日记
  Future<void> deleteEntry(String id) async {
    _entries.removeWhere((e) => e.id == id);
    await _saveEntries();
    notifyListeners();
  }

  // ──── 持久化 ────

  static const String _storageKey = 'diary_entries';

  Future<void> _saveEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _storageKey, jsonEncode(_entries.map((e) => e.toJson()).toList()));
    } catch (_) {}
  }

  Future<void> _loadEntries() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = prefs.getString(_storageKey);
      if (data != null && data.isNotEmpty) {
        final list = jsonDecode(data) as List<dynamic>;
        _entries = list
            .map((e) => DiaryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
        notifyListeners();
      }
    } catch (_) {}
  }
}
