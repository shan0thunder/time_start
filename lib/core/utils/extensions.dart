import 'package:flutter/material.dart';

/// BuildContext 扩展方法
extension BuildContextExtensions on BuildContext {
  /// 主题快捷访问
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get screenSize => mediaQuery.size;
  double get screenWidth => screenSize.width;
  double get screenHeight => screenSize.height;

  /// 是否为深色模式
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// 安全区域
  EdgeInsets get padding => MediaQuery.of(this).padding;
}

/// DateTime 扩展方法
extension DateTimeExtensions on DateTime {
  /// 格式化日期为 "yyyy-MM-dd"
  String get yyyyMmDd =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';

  /// 格式化时间为 "HH:mm"
  String get hhMm =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  /// 是否为今天
  bool get isToday {
    final now = DateTime.now();
    return year == now.year && month == now.month && day == now.day;
  }

  /// 是否为昨天
  bool get isYesterday {
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    return year == yesterday.year &&
        month == yesterday.month &&
        day == yesterday.day;
  }
}

/// String 扩展方法
extension StringExtensions on String {
  /// 首字母大写
  String get capitalize {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1)}';
  }

  /// 截断文本
  String truncate(int maxLength) {
    if (length <= maxLength) return this;
    return '${substring(0, maxLength)}...';
  }
}

/// num 扩展方法
extension NumExtensions on num {
  /// 间距
  SizedBox get horizontalSpace => SizedBox(width: toDouble());
  SizedBox get verticalSpace => SizedBox(height: toDouble());
}
