import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

/// 日记条目
class DiaryEntry {
  final String id;
  DateTime date;
  String title;
  String content;
  String mood; // emoji
  final DateTime createdAt;
  DateTime updatedAt;

  DiaryEntry({
    String? id,
    required this.date,
    this.title = '',
    this.content = '',
    this.mood = '😊',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  /// 日期键（用于按日查询）
  DateTime get dateKey => DateTime(date.year, date.month, date.day);

  /// 摘要
  String get summary {
    if (content.isEmpty) return '(空)';
    return content.length > 40 ? '${content.substring(0, 40)}...' : content;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'title': title,
        'content': content,
        'mood': mood,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory DiaryEntry.fromJson(Map<String, dynamic> json) {
    return DiaryEntry(
      id: json['id'] as String,
      date: DateTime.parse(json['date'] as String),
      title: json['title'] as String? ?? '',
      content: json['content'] as String? ?? '',
      mood: json['mood'] as String? ?? '😊',
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
