import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/diary_provider.dart';

/// 日记编辑弹窗
class DiaryEditorSheet extends StatefulWidget {
  final DateTime date;
  final String? existingTitle;
  final String? existingContent;
  final String? existingMood;

  const DiaryEditorSheet({
    super.key,
    required this.date,
    this.existingTitle,
    this.existingContent,
    this.existingMood,
  });

  @override
  State<DiaryEditorSheet> createState() => _DiaryEditorSheetState();
}

class _DiaryEditorSheetState extends State<DiaryEditorSheet> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late String _selectedMood;

  static const List<String> _moods = ['😊', '😌', '😐', '😢', '😤', '🥱', '🎉', '💪'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.existingTitle ?? '');
    _contentController =
        TextEditingController(text: widget.existingContent ?? '');
    _selectedMood = widget.existingMood ?? '😊';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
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
          const SizedBox(height: 12),

          // 标题行：日期 + 保存
          Row(
            children: [
              Text(
                '${widget.date.month}月${widget.date.day}日',
                style: theme.textTheme.titleLarge,
              ),
              const Spacer(),
              FilledButton(
                onPressed: _save,
                child: const Text('保存'),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 心情选择
          Row(
            children: _moods.map((m) {
              final isSelected = _selectedMood == m;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () => setState(() => _selectedMood = m),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? theme.colorScheme.primary.withValues(alpha:0.1)
                          : null,
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: theme.colorScheme.primary)
                          : null,
                    ),
                    child: Text(m, style: const TextStyle(fontSize: 22)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 12),

          // 标题输入
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              hintText: '标题（可选）',
              border: InputBorder.none,
              filled: false,
            ),
            style: theme.textTheme.titleMedium,
          ),
          const Divider(height: 1),

          // 内容输入
          Expanded(
            child: TextField(
              controller: _contentController,
              decoration: const InputDecoration(
                hintText: '写下你的想法...',
                border: InputBorder.none,
                filled: false,
              ),
              style: theme.textTheme.bodyLarge,
              maxLines: null,
              expands: true,
              textAlignVertical: TextAlignVertical.top,
            ),
          ),
        ],
      ),
    );
  }

  void _save() {
    context.read<DiaryProvider>().saveEntry(
          date: widget.date,
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          mood: _selectedMood,
        );
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('日记已保存'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
