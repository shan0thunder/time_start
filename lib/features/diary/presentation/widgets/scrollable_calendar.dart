import 'package:flutter/material.dart';

/// 可下滑日历组件
///
/// 按月显示，默认滚动到当天所在的月份居中展示。
/// 点击日期可查看该天的计时记录和日记。
class ScrollableCalendar extends StatefulWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final Map<DateTime, bool> hasEntry; // 有日记的日期
  final Map<DateTime, int> sessionCount; // 有计时记录的日期

  const ScrollableCalendar({
    super.key,
    this.selectedDate,
    required this.onDateSelected,
    this.hasEntry = const {},
    this.sessionCount = const {},
  });

  @override
  State<ScrollableCalendar> createState() => _ScrollableCalendarState();
}

class _ScrollableCalendarState extends State<ScrollableCalendar> {
  late ScrollController _scrollController;
  late int _todayMonthIndex;
  double _monthHeight = 300.0;

  // 月份范围：前后 24 个月
  static const int _monthRange = 24;
  late final DateTime _baseDate;

  @override
  void initState() {
    super.initState();
    _baseDate = DateTime(DateTime.now().year, DateTime.now().month - _monthRange, 1);
    _todayMonthIndex = _monthRange; // 当前月在列表中间

    _scrollController = ScrollController();
    // 在首帧后调整到当天位置（此时能获取屏幕尺寸）
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final width = context.size?.width ?? 360;
      _monthHeight = _computeMonthHeight(width);
      _scrollController.jumpTo(_todayMonthIndex * _monthHeight);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  int get _totalMonths => _monthRange * 2 + 1;

  DateTime _monthAt(int index) =>
      DateTime(_baseDate.year, _baseDate.month + index, 1);

  /// 根据屏幕宽度计算月份高度
  /// 公式：68 + 6 * cellWidth，cellWidth ≈ (屏幕宽 - 32px padding) / 7
  double _computeMonthHeight(double screenWidth) {
    final cellSize = (screenWidth - 32) / 7;
    return 68 + 6 * cellSize;
  }

  @override
  Widget build(BuildContext context) {
    // 实时计算以响应屏幕变化
    final width = MediaQuery.of(context).size.width;
    _monthHeight = _computeMonthHeight(width);

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _totalMonths,
      itemExtent: _monthHeight,
      itemBuilder: (context, index) {
        final month = _monthAt(index);
        return _MonthGrid(
          month: month,
          selectedDate: widget.selectedDate,
          onDateSelected: widget.onDateSelected,
          hasEntry: widget.hasEntry,
          sessionCount: widget.sessionCount,
        );
      },
    );
  }
}

/// 单月网格
class _MonthGrid extends StatelessWidget {
  final DateTime month;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final Map<DateTime, bool> hasEntry;
  final Map<DateTime, int> sessionCount;

  const _MonthGrid({
    required this.month,
    this.selectedDate,
    required this.onDateSelected,
    required this.hasEntry,
    required this.sessionCount,
  });

  static const List<String> _weekdayHeaders = ['一', '二', '三', '四', '五', '六', '日'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final today = DateTime.now();
    final todayKey = DateTime(today.year, today.month, today.day);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // 当月第一天是周几 (1=周一, 7=周日)
    final firstWeekday = DateTime(month.year, month.month, 1).weekday;
    // 上月补齐天数
    final prevMonthDays = firstWeekday - 1;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        children: [
          // 月份标题
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              '${month.year}年${month.month}月',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          // 星期头
          Row(
            children: _weekdayHeaders
                .map((d) => Expanded(
                      child: Center(
                        child: Text(d,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontSize: 11, fontWeight: FontWeight.w500)),
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 4),
          // 日期网格
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              childAspectRatio: 1.0,
              mainAxisSpacing: 2,
              crossAxisSpacing: 2,
            ),
            itemCount: prevMonthDays + daysInMonth,
            itemBuilder: (context, index) {
              final day = index - prevMonthDays + 1;
              if (day < 1 || day > daysInMonth) {
                // 空白占位
                return const SizedBox.shrink();
              }
              final date = DateTime(month.year, month.month, day);
              final dateKey = DateTime(date.year, date.month, date.day);
              final isToday = dateKey == todayKey;
              final isSelected = selectedDate != null &&
                  dateKey ==
                      DateTime(selectedDate!.year, selectedDate!.month,
                          selectedDate!.day);

              return _DayCell(
                day: day,
                isToday: isToday,
                isSelected: isSelected,
                hasEntry: hasEntry[dateKey] ?? false,
                sessionCount: sessionCount[dateKey] ?? 0,
                onTap: () => onDateSelected(date),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// 单日单元格
class _DayCell extends StatelessWidget {
  final int day;
  final bool isToday;
  final bool isSelected;
  final bool hasEntry;
  final int sessionCount;
  final VoidCallback onTap;

  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.hasEntry,
    required this.sessionCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : isToday
                  ? color.withValues(alpha:0.08)
                  : null,
          shape: BoxShape.circle,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected || isToday ? FontWeight.w600 : FontWeight.normal,
                color: isSelected
                    ? Colors.white
                    : isToday
                        ? color
                        : null,
              ),
            ),
            // 底部小点：有日记
            if (hasEntry)
              Positioned(
                bottom: 6,
                child: Container(
                  width: 4, height: 4,
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white70 : color.withValues(alpha:0.5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            // 右上角数字：会话数
            if (sessionCount > 0)
              Positioned(
                top: 2,
                right: 2,
                child: Container(
                  padding: const EdgeInsets.all(1),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white.withValues(alpha:0.3)
                        : color.withValues(alpha:0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$sessionCount',
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : color,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
