import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/extensions.dart';
import '../../../focus_timer/providers/focus_timer_provider.dart';
import '../../../focus_timer/presentation/widgets/timer_card.dart';
import '../../../focus_timer/presentation/widgets/timer_editor_sheet.dart';
import '../../../task_manager/presentation/widgets/task_manager_page.dart';
import '../../../stats/presentation/widgets/stats_summary.dart';
import '../../../stats/providers/stats_provider.dart';
import '../../../profile/presentation/pages/profile_page.dart';
import '../../../diary/presentation/pages/diary_page.dart';

/// 首页
///
/// 应用主页面，展示计时器和核心功能入口。
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // 延迟一帧注入计时完成回调（确保 Provider 已就绪）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final focusProvider = context.read<FocusTimerProvider>();
      final statsProvider = context.read<StatsProvider>();
      focusProvider.onTimerCompleted = (name, color, max, actual) {
        statsProvider.recordSession(
          timerName: name,
          timerColor: color,
          maxDuration: max,
          actualDuration: actual,
        );
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConstants.appName),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_stories_outlined),
            tooltip: '日记',
            onPressed: () => context.push('/diary'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: const [
          _DashboardTab(),
          TaskManagerPage(),
          ProfilePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_outlined),
            activeIcon: Icon(Icons.dashboard),
            label: '概览',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_outlined),
            activeIcon: Icon(Icons.checklist),
            label: '任务',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
      // 底部悬浮按钮：新建计时器
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton(
              mini: true,
              onPressed: () => _showNewTimerSheet(context),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  void _showNewTimerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const TimerEditorSheet(),
    );
  }
}

/// 概览标签页 —— 展示计时器列表
class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FocusTimerProvider>();
    final timers = provider.timers;

    return RefreshIndicator(
      onRefresh: () async {
        await Future.delayed(const Duration(seconds: 1));
      },
      child: CustomScrollView(
        slivers: [
          // ──── 顶部统计概览 ────
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: StatsSummary(),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 10)),

          // ──── 计时器列表标题 ────
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: AppConstants.defaultPadding),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined,
                      color: Theme.of(context).colorScheme.primary, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    '计时器',
                    style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Spacer(),
                  Text(
                    '${timers.length} 个',
                    style: context.textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: SizedBox(height: 4)),

          // ──── 计时器列表 ────
          if (timers.isEmpty)
            SliverToBoxAdapter(child: _buildEmptyState(context))
          else
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => TimerCard(timer: timers[index]),
                childCount: timers.length,
              ),
            ),

          // ──── 底部间距 ────
          SliverToBoxAdapter(child: SizedBox(height: 80)),
        ],
      ),
    );
  }

    Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 40),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.timer_off_outlined,
                size: 56,
                color: context.textTheme.bodyMedium?.color?.withValues(alpha:0.3),
              ),
              const SizedBox(height: 12),
              Text(
                '暂无计时器',
                style: context.textTheme.titleMedium?.copyWith(
                  color: context.textTheme.bodyMedium?.color,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '点击右下角 + 按钮创建计时器',
                style: context.textTheme.bodyMedium?.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


