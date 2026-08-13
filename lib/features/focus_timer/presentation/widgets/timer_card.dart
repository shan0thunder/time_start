import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../models/focus_timer_model.dart';
import '../../providers/focus_timer_provider.dart';
import '../../../task_manager/providers/task_manager_provider.dart';
import 'timer_editor_sheet.dart';

/// 计时器卡片 — Double-Bezel 嵌套架构
///
/// ┌─ 外壳（shell）─────────────────┐
/// │  ┌─ 内芯（core）─────────────┐  │
/// │  │ ▶ 写周报     01:12:00    │  │
/// │  │   ██████████████░░  80%  │  │
/// │  └──────────────────────────┘  │
/// └────────────────────────────────┘
///
/// 间距：每卡 ~100px，一屏可见约 4 张
class TimerCard extends StatelessWidget {
  final FocusTimerModel timer;

  const TimerCard({super.key, required this.timer});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FocusTimerProvider>();
    final isRunning = timer.status == TimerStatus.running;
    final isCompleted = timer.status == TimerStatus.completed;
    final color = timer.timerColor;
    final progress = timer.progress;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // 外壳阴影：柔和、扩散
    final shellShadow = isRunning
        ? [
            BoxShadow(
              color: color.withValues(alpha:0.15),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
            BoxShadow(
              color: color.withValues(alpha:0.08),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ]
        : [
            BoxShadow(
              color: Colors.black.withValues(alpha:isDark ? 0.2 : 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ];

    // 外壳背景色
    final shellBg = isCompleted
        ? AppColors.successLight.withValues(alpha:0.4)
        : isRunning
            ? color.withValues(alpha:0.06)
            : isDark
                ? AppColors.shellDark
                : AppColors.shellLight;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        decoration: BoxDecoration(
          color: shellBg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: shellShadow,
        ),
        padding: const EdgeInsets.all(2), // bezel 厚度
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onLongPress: () => _showEditor(context),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 10, 14, 10),
              child: Row(
                children: [
                  // ──── 左侧：控制按钮 ────
                  _ControlButton(
                    timer: timer,
                    size: 38,
                    iconSize: 22,
                  ),
                  const SizedBox(width: 10),

                  // ──── 右侧：信息区 ────
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 名称 + 保存按钮 + 时间
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                timer.name,
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            // 保存按钮（仅未保存的任务显示）
                            if (!timer.isFromSavedTask)
                              GestureDetector(
                                onTap: () => _saveToTaskManager(context),
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  margin: const EdgeInsets.only(right: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.bookmark_border,
                                    size: 14,
                                    color: AppColors.primarySoft,
                                  ),
                                ),
                              ),
                            const SizedBox(width: 6),
                            Text(
                              timer.elapsedFormatted,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: 'monospace',
                                letterSpacing: 0.3,
                                height: 1.2,
                                color: isCompleted
                                    ? AppColors.success
                                    : isRunning
                                        ? color
                                        : theme.colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // 进度条 + 百分比
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(2),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  minHeight: 4,
                                  backgroundColor: color.withValues(alpha:0.1),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    isCompleted ? AppColors.success : color,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            SizedBox(
                              width: 34,
                              child: Text(
                                isCompleted
                                    ? '✓'
                                    : '${(progress * 100).round()}%',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isCompleted
                                      ? AppColors.success
                                      : color.withValues(alpha:0.8),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditor(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => TimerEditorSheet(timer: timer),
    );
  }

  /// 将当前计时器配置保存到任务管理
  void _saveToTaskManager(BuildContext context) {
    final taskManager = context.read<TaskManagerProvider>();
    taskManager.saveTask(
      name: timer.name,
      maxDuration: timer.maxDuration,
      timerColor: timer.timerColor,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已保存「${timer.name}」到任务管理'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// 圆形控制按钮（播放/暂停/勾选）
class _ControlButton extends StatelessWidget {
  final FocusTimerModel timer;
  final double size;
  final double iconSize;

  const _ControlButton({
    required this.timer,
    required this.size,
    required this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.read<FocusTimerProvider>();
    final color = timer.timerColor;
    final status = timer.status;

    IconData icon;
    VoidCallback? onPressed;
    Color bgColor;
    Color iconColor;

    switch (status) {
      case TimerStatus.running:
        icon = Icons.pause_rounded;
        onPressed = () => provider.pauseTimer(timer.id);
        bgColor = color;
        iconColor = Colors.white;
        break;
      case TimerStatus.paused:
        icon = Icons.play_arrow_rounded;
        onPressed = () => provider.resumeTimer(timer.id);
        bgColor = color.withValues(alpha:0.1);
        iconColor = color;
        break;
      case TimerStatus.completed:
        icon = Icons.check_circle_rounded;
        onPressed = null;
        bgColor = AppColors.successLight;
        iconColor = AppColors.success;
        break;
      case TimerStatus.idle:
      default:
        icon = Icons.play_arrow_rounded;
        onPressed = () => provider.startTimer(timer.id);
        bgColor = color.withValues(alpha:0.1);
        iconColor = color;
        break;
    }

    return Material(
      color: Colors.transparent,
      child: Ink(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          boxShadow: status == TimerStatus.running
              ? [
                  BoxShadow(
                    color: color.withValues(alpha:0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Center(
            child: Icon(icon, size: iconSize, color: iconColor),
          ),
        ),
      ),
    );
  }
}
