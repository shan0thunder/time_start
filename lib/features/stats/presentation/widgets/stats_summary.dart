import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../providers/stats_provider.dart';

/// 今日统计概览组件
///
/// 嵌入仪表盘顶部，显示当天和数据总览
class StatsSummary extends StatelessWidget {
  const StatsSummary({super.key});

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>();
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          // 左侧：今日专注
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '今日专注',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha:0.8),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${stats.todayDuration.inMinutes} 分钟',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          // 分隔
          Container(
            width: 1,
            height: 32,
            color: Colors.white.withValues(alpha:0.2),
          ),
          Expanded(
            child: Center(
              child: Column(
                children: [
                  Text(
                    '${stats.todaySessions}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '已完成',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha:0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            width: 1,
            height: 32,
            color: Colors.white.withValues(alpha:0.2),
          ),
          Expanded(
            child: Center(
              child: Column(
                children: [
                  Text(
                    '${stats.totalSessions}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    '累计',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha:0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
