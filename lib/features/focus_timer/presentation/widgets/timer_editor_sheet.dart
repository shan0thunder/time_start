import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/focus_timer_model.dart';
import '../../providers/focus_timer_provider.dart';

/// 计时器编辑底部弹窗
///
/// 可编辑：名称、最大时长、调色
class TimerEditorSheet extends StatefulWidget {
  final FocusTimerModel? timer;

  const TimerEditorSheet({super.key, this.timer});

  @override
  State<TimerEditorSheet> createState() => _TimerEditorSheetState();
}

class _TimerEditorSheetState extends State<TimerEditorSheet> {
  late TextEditingController _nameController;
  late int _hours;
  late int _minutes;
  late Color _selectedColor;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _isCreating = widget.timer == null;

    final timer = widget.timer;
    _nameController = TextEditingController(text: timer?.name ?? '新任务');

    final maxDuration = timer?.maxDuration ?? const Duration(hours: 1);
    _hours = maxDuration.inHours;
    _minutes = maxDuration.inMinutes.remainder(60);

    _selectedColor = timer?.timerColor ?? const Color(0xFF6C63FF);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 12 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ──── 拖拽指示条 ────
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // ──── 标题 ────
          Text(
            _isCreating ? '新建计时器' : '编辑计时器',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),

          // ──── 计时器名称 ────
          Text('任务名称', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              hintText: '输入任务名称',
              prefixIcon: Icon(Icons.edit_note),
            ),
            maxLength: 30,
          ),
          const SizedBox(height: 16),

          // ──── 最大时长 ────
          Text('最大时长', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          Row(
            children: [
              // 小时选择器
              Expanded(
                child: _buildDurationPicker(
                  label: '小时',
                  value: _hours,
                  min: 0,
                  max: 23,
                  onChanged: (v) => setState(() => _hours = v),
                ),
              ),
              const SizedBox(width: 12),
              // 分钟选择器
              Expanded(
                child: _buildDurationPicker(
                  label: '分钟',
                  value: _minutes,
                  min: 1,
                  max: 59,
                  onChanged: (v) => setState(() => _minutes = v),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // ──── 调色板 ────
          Text('计时器颜色', style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          _buildColorPicker(),
          const SizedBox(height: 24),

          // ──── 保存按钮 ────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _save,
              child: Text(_isCreating ? '创建计时器' : '保存修改'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  /// 构建时长滚轮
  Widget _buildDurationPicker({
    required String label,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Expanded(
            child: IconButton(
              icon: const Icon(Icons.remove, size: 18),
              onPressed: value > min
                  ? () => onChanged(value - 1)
                  : null,
            ),
          ),
          Text(
            '${value.toString().padLeft(2, '0')}',
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
          Expanded(
            child: IconButton(
              icon: const Icon(Icons.add, size: 18),
              onPressed: value < max
                  ? () => onChanged(value + 1)
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  /// 构建颜色选择器
  Widget _buildColorPicker() {
    final colors = FocusTimerProvider.presetColors;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: colors.map((color) {
        final isSelected = _selectedColor.toARGB32() == color.toARGB32();
        return GestureDetector(
          onTap: () => setState(() => _selectedColor = color),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: isSelected
                  ? Border.all(color: Colors.white, width: 3)
                  : null,
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha:0.5),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        );
      }).toList(),
    );
  }

  /// 保存
  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入任务名称')),
      );
      return;
    }

    final hours = _hours;
    final minutes = _minutes;
    final duration = Duration(hours: hours, minutes: minutes);
    if (duration.inMinutes < 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('时长至少为 1 分钟')),
      );
      return;
    }

    final provider = context.read<FocusTimerProvider>();

    if (_isCreating) {
      await provider.createTimer(
        name: name,
        maxDuration: duration,
        color: _selectedColor,
      );
    } else {
      await provider.updateTimerSettings(
        id: widget.timer!.id,
        name: name,
        maxDuration: duration,
        color: _selectedColor,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }
}
