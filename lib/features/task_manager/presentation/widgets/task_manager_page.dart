import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/extensions.dart';
import '../../../focus_timer/providers/focus_timer_provider.dart';
import '../../models/saved_timer_task.dart';
import '../../models/timer_module.dart';
import '../../providers/task_manager_provider.dart';
import 'module_create_sheet.dart';

/// 任务管理页面
///
/// 上方两个选择块：[ 正计时任务 ] [ 模块 ]
/// 下方展示各自保存的内容。
class TaskManagerPage extends StatefulWidget {
  const TaskManagerPage({super.key});

  @override
  State<TaskManagerPage> createState() => _TaskManagerPageState();
}

class _TaskManagerPageState extends State<TaskManagerPage> {
  int _selectedTab = 0; // 0: 正计时任务, 1: 模块

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // ──── 顶部 Tab 选择块 ────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              _buildTab(
                label: '正计时任务',
                icon: Icons.timer_outlined,
                index: 0,
              ),
              const SizedBox(width: 12),
              _buildTab(
                label: '模块',
                icon: Icons.dashboard_customize_outlined,
                index: 1,
              ),
            ],
          ),
        ),

        // ──── Tab 内容 ────
        Expanded(
          child: _selectedTab == 0
              ? _SavedTasksTab()
              : _ModulesTab(),
        ),
      ],
    );
  }

  Widget _buildTab({
    required String label,
    required IconData icon,
    required int index,
  }) {
    final isSelected = _selectedTab == index;
    final color = Theme.of(context).colorScheme.primary;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : color.withValues(alpha:0.2),
              width: 1.5,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : color,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 已保存任务列表 Tab
class _SavedTasksTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final taskManager = context.watch<TaskManagerProvider>();
    final tasks = taskManager.savedTasks;
    final theme = Theme.of(context);

    if (tasks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.timer_off_outlined,
                size: 56,
                color: theme.textTheme.bodyMedium?.color?.withValues(alpha:0.3)),
            const SizedBox(height: 12),
            Text('暂无已保存的任务', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              '在计时器卡片上点击 💾 保存当前配置',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
      itemCount: tasks.length,
      itemBuilder: (context, index) => _SavedTaskCard(task: tasks[index]),
    );
  }
}

/// 单个已保存任务卡片
class _SavedTaskCard extends StatelessWidget {
  final SavedTimerTask task;

  const _SavedTaskCard({required this.task});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = task.timerColor;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.withValues(alpha:0.15)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              // 颜色标记
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 14),
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${task.maxFormatted}  ·  ${_colorName(task.timerColor)}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              // 使用按钮
              FilledButton.tonalIcon(
                onPressed: () {
                  _useTask(context);
                },
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: const Text('使用', style: TextStyle(fontSize: 12)),
                style: FilledButton.styleFrom(
                  backgroundColor: color.withValues(alpha:0.12),
                  foregroundColor: color,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // 删除
              IconButton(
                onPressed: () => _deleteTask(context),
                icon: Icon(Icons.delete_outline,
                    size: 18, color: AppColors.textMutedLight),
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _useTask(BuildContext context) {
    final focusProvider = context.read<FocusTimerProvider>();
    focusProvider.addTimerFromTemplate(
      name: task.name,
      maxDuration: task.maxDuration,
      timerColor: task.timerColor,
      savedTaskId: task.id,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已添加计时器「${task.name}」'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _deleteTask(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除任务'),
        content: Text('确定要删除「${task.name}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskManagerProvider>().deleteTask(task.id);
              Navigator.of(ctx).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  String _colorName(Color c) {
    const colors = <int, String>{
      0xFF6C63FF: '紫色',
      0xFF00D9A6: '绿色',
      0xFFFF6B6B: '红色',
      0xFF74B9FF: '蓝色',
      0xFFFDCB6E: '黄色',
      0xFFE17055: '橙色',
      0xFFA29BFE: '淡紫',
      0xFF55EFC4: '薄荷',
    };
    return colors[c.toARGB32()] ?? '';
  }
}

/// 模块列表 Tab
class _ModulesTab extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final taskManager = context.watch<TaskManagerProvider>();
    final modules = taskManager.modules;
    final theme = Theme.of(context);

    return Column(
      children: [
        // 新建模块按钮
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showModuleCreator(context),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('新建模块'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ),

        // 模块列表
        Expanded(
          child: modules.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.dashboard_customize_outlined,
                          size: 56,
                          color: theme.textTheme.bodyMedium?.color
                              ?.withValues(alpha:0.3)),
                      const SizedBox(height: 12),
                      Text('暂无模块', style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 4),
                      Text(
                        '将多个正计时任务组合成一个模块',
                        style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: modules.length,
                  itemBuilder: (context, index) =>
                      _ModuleCard(module: modules[index]),
                ),
        ),
      ],
    );
  }

  void _showModuleCreator(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => const ModuleCreateSheet(),
    );
  }
}

/// 模块卡片
class _ModuleCard extends StatelessWidget {
  final TimerModule module;

  const _ModuleCard({required this.module});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final taskManager = context.watch<TaskManagerProvider>();
    final tasksInModule = taskManager.getTasksInModule(module.id);
    final color = AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: color.withValues(alpha:0.15)),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Row(
            children: [
              // 模块图标
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha:0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.dashboard_customize,
                    color: color, size: 20),
              ),
              const SizedBox(width: 14),
              // 信息
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      module.name,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${tasksInModule.length} 个任务',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              // 使用按钮
              FilledButton.tonalIcon(
                onPressed: () => _useModule(context),
                icon: const Icon(Icons.play_arrow_rounded, size: 16),
                label: const Text('使用', style: TextStyle(fontSize: 12)),
                style: FilledButton.styleFrom(
                  backgroundColor: color.withValues(alpha:0.12),
                  foregroundColor: color,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                onPressed: () => _deleteModule(context),
                icon: Icon(Icons.delete_outline,
                    size: 18, color: AppColors.textMutedLight),
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _useModule(BuildContext context) {
    final focusProvider = context.read<FocusTimerProvider>();
    final taskManager = context.read<TaskManagerProvider>();
    final tasks = taskManager.getTasksInModule(module.id);

    for (final task in tasks) {
      focusProvider.addTimerFromTemplate(
        name: task.name,
        maxDuration: task.maxDuration,
        timerColor: task.timerColor,
        savedTaskId: task.id,
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已添加模块「${module.name}」(${tasks.length}个任务)'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _deleteModule(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除模块'),
        content: Text('确定要删除「${module.name}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<TaskManagerProvider>().deleteModule(module.id);
              Navigator.of(ctx).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
