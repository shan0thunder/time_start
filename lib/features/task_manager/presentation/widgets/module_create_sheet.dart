import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../models/saved_timer_task.dart';
import '../../providers/task_manager_provider.dart';

/// 创建模块底部弹窗
///
/// 可选择多个已保存任务组成一个模块。
class ModuleCreateSheet extends StatefulWidget {
  const ModuleCreateSheet({super.key});

  @override
  State<ModuleCreateSheet> createState() => _ModuleCreateSheetState();
}

class _ModuleCreateSheetState extends State<ModuleCreateSheet> {
  late TextEditingController _nameController;
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: '新模块');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final taskManager = context.watch<TaskManagerProvider>();
    final tasks = taskManager.savedTasks;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 16, 24, 16 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 拖拽条
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text('新建模块', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),

          // 模块名称
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: '输入模块名称',
              prefixIcon: Icon(Icons.dashboard_customize),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            '选择要包含的任务（${_selectedIds.length}）',
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: 8),

          // 任务选择列表
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  '还没有已保存的任务\n请先在计时器中保存任务',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          else
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: tasks.length,
                separatorBuilder: (_, __) => const Divider(height: 1, indent: 16),
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  final isSelected = _selectedIds.contains(task.id);
                  return _TaskCheckItem(
                    task: task,
                    isSelected: isSelected,
                    onToggle: () {
                      setState(() {
                        if (isSelected) {
                          _selectedIds.remove(task.id);
                        } else {
                          _selectedIds.add(task.id);
                        }
                      });
                    },
                  );
                },
              ),
            ),

          const SizedBox(height: 16),

          // 创建按钮
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _selectedIds.isEmpty ? null : _createModule,
              child: const Text('创建模块'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _createModule() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    context.read<TaskManagerProvider>().createModule(
      name: name,
      taskIds: _selectedIds.toList(),
    );

    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('已创建模块「$name」'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// 任务选择项
class _TaskCheckItem extends StatelessWidget {
  final SavedTimerTask task;
  final bool isSelected;
  final VoidCallback onToggle;

  const _TaskCheckItem({
    required this.task,
    required this.isSelected,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final color = task.timerColor;

    return InkWell(
      onTap: onToggle,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            // 颜色标记
            Container(
              width: 4, height: 32,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 12),
            // 任务信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(task.name,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          )),
                  Text(task.maxFormatted,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 12,
                          )),
                ],
              ),
            ),
            // 复选框
            Container(
              width: 24, height: 24,
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? color : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 16, color: Colors.white)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
