import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../stats/providers/stats_provider.dart';
import '../../../stats/models/focus_session.dart';
import '../../models/diary_entry.dart';
import '../../providers/diary_provider.dart';
import 'diary_editor_sheet.dart';

/// 日期详情视图
///
/// 显示指定日期的：日记 + 计时完成记录
class DayDetailView extends StatelessWidget {
  final DateTime date;

  const DayDetailView({super.key, required this.date});

  String get _dateTitle =>
      '${date.year}年${date.month}月${date.day}日';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final diary = context.watch<DiaryProvider>();
    final stats = context.watch<StatsProvider>();
    final entry = diary.getEntryForDate(date);
    final sessions = stats.getSessionsForDate(date);
    final totalMinutes =
        sessions.fold<int>(0, (sum, s) => sum + s.actualDuration.inMinutes);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ──── 日期标题 + 写日记按钮 ────
          Row(
            children: [
              Text(_dateTitle, style: theme.textTheme.titleLarge),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _openEditor(context, entry),
                icon: Icon(
                  entry != null ? Icons.edit_outlined : Icons.add,
                  size: 16,
                ),
                label: Text(entry != null ? '编辑日记' : '写日记'),
              ),
            ],
          ),
          const SizedBox(height: 4),

          // ──── 今日总计 ────
          if (sessions.isNotEmpty)
            _buildTotalChip(context, sessions.length, totalMinutes),

          const SizedBox(height: 12),

          // ──── 日记内容 ────
          if (entry != null) ...[
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(entry.mood, style: const TextStyle(fontSize: 20)),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            entry.title.isEmpty ? '无标题' : entry.title,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      ],
                    ),
                    if (entry.content.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        entry.content,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ] else ...[
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Column(
                    children: [
                      Icon(Icons.auto_stories_outlined,
                          size: 36,
                          color: theme.textTheme.bodyMedium?.color
                              ?.withValues(alpha:0.3)),
                      const SizedBox(height: 8),
                      Text('今天还没有写日记',
                          style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // ──── 分隔 + 计时记录标题 ────
          Text(
            '专注记录',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),

          // ──── 计时完成列表 ────
          if (sessions.isEmpty)
            Card(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text('当天无专注记录',
                      style: theme.textTheme.bodyMedium),
                ),
              ),
            )
          else
            ...sessions.map((s) => _SessionCard(session: s)),
          ],
        ),
      ),
    );
  }

  Widget _buildTotalChip(BuildContext context, int count, int minutes) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '完成 $count 项  ·  共 ${minutes} 分钟',
        style: TextStyle(fontSize: 12, color: AppColors.primary),
      ),
    );
  }

  void _openEditor(BuildContext context, DiaryEntry? entry) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => DiaryEditorSheet(
        date: date,
        existingTitle: entry?.title,
        existingContent: entry?.content,
        existingMood: entry?.mood,
      ),
    );
  }
}

/// 单次专注记录卡片
class _SessionCard extends StatelessWidget {
  final FocusSession session;

  const _SessionCard({required this.session});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = session.timerColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 4, height: 32,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(session.timerName,
                        style: theme.textTheme.bodyLarge
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 2),
                    Text(
                      '${session.actualDuration.inMinutes} 分钟  ·  完成率 ${(session.completionRate * 100).round()}%',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Icon(Icons.check_circle, color: AppColors.success, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
