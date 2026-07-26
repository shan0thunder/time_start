import 'package:flutter/foundation.dart';

/// 首页数据模型 —— 统计概览
class DashboardSummary {
  final int completedTasks;
  final int activeTasks;
  final int focusMinutes;

  const DashboardSummary({
    this.completedTasks = 0,
    this.activeTasks = 0,
    this.focusMinutes = 0,
  });
}

/// 首页状态管理
class HomeProvider extends ChangeNotifier {
  DashboardSummary _summary = const DashboardSummary();
  bool _isLoading = false;

  DashboardSummary get summary => _summary;
  bool get isLoading => _isLoading;

  /// 加载首页数据
  Future<void> loadDashboard() async {
    _isLoading = true;
    notifyListeners();

    try {
      // TODO: 从数据库 / API 加载数据
      await Future.delayed(const Duration(milliseconds: 500));

      _summary = const DashboardSummary(
        completedTasks: 0,
        activeTasks: 0,
        focusMinutes: 0,
      );
    } catch (e) {
      debugPrint('加载首页数据失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
