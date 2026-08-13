import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../stats/providers/stats_provider.dart';

/// 个人中心页面
///
/// 本地数据展示：专注统计、版本信息、快捷入口
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = context.watch<StatsProvider>();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ──── 头像 + 名称 ────
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primary.withValues(alpha:0.1),
                child: const Icon(Icons.person, size: 40, color: AppColors.primary),
              ),
              const SizedBox(height: 10),
              Text(
                '本地用户',
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'v${AppConstants.appVersion}  ·  数据仅保存在本地',
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // ──── 数据统计卡片 ────
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  context,
                  icon: Icons.check_circle_outline,
                  value: '${stats.totalSessions}',
                  label: '总完成',
                ),
                _buildStatItem(
                  context,
                  icon: Icons.timer_outlined,
                  value: stats.totalDurationFormatted,
                  label: '总专注',
                ),
                _buildStatItem(
                  context,
                  icon: Icons.today,
                  value: '${stats.todaySessions}',
                  label: '今日',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),

        // ──── 快捷入口 ────
        Text('快捷入口', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        _buildMenuTile(context, Icons.bar_chart_outlined, '专注统计',
            subtitle: '查看每日/每周统计', onTap: () {}),
        const Divider(height: 1, indent: 56),
        _buildMenuTile(context, Icons.auto_graph_outlined, '效率趋势',
            subtitle: '分析你的专注模式', onTap: () {}),
        const Divider(height: 1, indent: 56),
        _buildMenuTile(context, Icons.settings_outlined, '设置',
            subtitle: '主题、通知、数据管理', onTap: () => context.push('/settings')),
      ],
    );
  }

  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 6),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 12)),
      ],
    );
  }

  Widget _buildMenuTile(
    BuildContext context,
    IconData icon,
    String title, {
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha:0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(title),
      subtitle: subtitle != null ? Text(subtitle) : null,
      trailing: const Icon(Icons.chevron_right, size: 18),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}
