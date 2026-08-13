import 'package:flutter/material.dart';

/// 应用调色板 — Soft Structuralism 风格
///
/// 设计原则：
/// - 柔和、专业、克制的色彩体系
/// - 主色传递专注与平静（indigo 紫）
/// - 辅色温暖低调（teal 绿松）
/// - 大面积留白 + 极淡的背景层次
class AppColors {
  AppColors._();

  // ──── 主色调 ────
  static const Color primary = Color(0xFF6C63FF);
  static const Color primarySoft = Color(0xFF8B85FF);
  static const Color primaryLight = Color(0xFFEEEDFF);
  static const Color primaryDark = Color(0xFF4A42D4);

  // ──── 辅助色 ────
  static const Color secondary = Color(0xFF2EC4B6); // 柔和 teal
  static const Color secondaryLight = Color(0xFFD4F5F1);
  static const Color accent = Color(0xFFFF7E6B); // 柔和珊瑚
  static const Color accentLight = Color(0xFFFFE8E5);

  // ──── 中性背景层 ────
  static const Color backgroundLight = Color(0xFFF8F9FD); // 极淡冷灰
  static const Color surfaceLight = Colors.white;
  static const Color shellLight = Color(0xFFF0F1F5); // 外壳层（double-bezel 外层）

  // ──── 暗色 ────
  static const Color backgroundDark = Color(0xFF0D1117);
  static const Color surfaceDark = Color(0xFF161B22);
  static const Color shellDark = Color(0xFF1C2333);

  // ──── 文字色 ────
  static const Color textPrimaryLight = Color(0xFF1A1A2E);
  static const Color textPrimaryDark = Color(0xFFE6EDF3);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textSecondaryDark = Color(0xFF8B949E);
  static const Color textMutedLight = Color(0xFF9CA3AF);
  static const Color textMutedDark = Color(0xFF484F58);

  // ──── 功能色（柔和版） ────
  static const Color success = Color(0xFF34D399);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color warning = Color(0xFFFBBF24);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color error = Color(0xFFF87171);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF60A5FA);
  static const Color infoLight = Color(0xFFDBEAFE);

  // ──── 渐变 ────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primarySoft],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    stops: [0.0, 1.0],
  );

  static const LinearGradient subtleGradient = LinearGradient(
    colors: [primaryLight, Color(0xFFF0EEFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ──── 阴影色 ────
  static Color shadowLight(double opacity) => Colors.black.withValues(alpha:opacity);
  static Color shadowDark(double opacity) => Colors.black.withValues(alpha:opacity);
}
