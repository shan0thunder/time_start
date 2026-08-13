import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../stats/providers/stats_provider.dart';
import '../../providers/diary_provider.dart';
import '../widgets/scrollable_calendar.dart';
import '../widgets/day_detail_view.dart';

/// 日记页面
///
/// 上方：可下滑日历（默认当天居中）
/// 下方：选中日期的详情（日记 + 计时记录）
class DiaryPage extends StatefulWidget {
  const DiaryPage({super.key});

  @override
  State<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends State<DiaryPage> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final diary = context.watch<DiaryProvider>();
    final stats = context.watch<StatsProvider>();

    // 构建日期 → 是否有日记的映射
    final Map<DateTime, bool> hasEntry = {};
    for (final e in diary.entries) {
      hasEntry[e.dateKey] = true;
    }

    // 构建日期 → 会话数的映射
    final Map<DateTime, int> sessionCount = {};
    for (final s in stats.sessions) {
      final key = s.dateKey;
      sessionCount[key] = (sessionCount[key] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('日记'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // ──── 日历（上半部分） ────
          Expanded(
            flex: 5,
            child: ScrollableCalendar(
              selectedDate: _selectedDate,
              onDateSelected: (date) {
                setState(() => _selectedDate = date);
              },
              hasEntry: hasEntry,
              sessionCount: sessionCount,
            ),
          ),

          // ──── 分隔线 ────
          Container(
            height: 1,
            color: Colors.grey.withValues(alpha:0.15),
          ),

          // ──── 日期详情（下半部分，可展开） ────
          Expanded(
            flex: 6,
            child: DayDetailView(date: _selectedDate),
          ),
        ],
      ),
    );
  }
}
