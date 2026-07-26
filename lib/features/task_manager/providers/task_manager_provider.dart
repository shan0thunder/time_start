import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/saved_timer_task.dart';
import '../models/timer_module.dart';

/// 任务管理器状态
///
/// 管理已保存的正计时任务模板和模块。
class TaskManagerProvider extends ChangeNotifier {
  List<SavedTimerTask> _savedTasks = [];
  List<TimerModule> _modules = [];

  TaskManagerProvider() {
    _loadData();
  }

  // ──── Getter ────

  List<SavedTimerTask> get savedTasks => List.unmodifiable(_savedTasks);
  List<TimerModule> get modules => List.unmodifiable(_modules);

  // ──── CRUD：已保存任务 ────

  /// 保存一个任务模板
  Future<SavedTimerTask> saveTask({
    required String name,
    required Duration maxDuration,
    required Color timerColor,
  }) async {
    final existingIndex = _savedTasks.indexWhere((t) => t.name == name);
    if (existingIndex >= 0) {
      // 同名则更新
      _savedTasks[existingIndex] = _savedTasks[existingIndex].copyWith(
        maxDuration: maxDuration,
        timerColor: timerColor,
      );
      await _saveData();
      notifyListeners();
      return _savedTasks[existingIndex];
    }

    final task = SavedTimerTask(
      name: name,
      maxDuration: maxDuration,
      timerColor: timerColor,
    );
    _savedTasks.add(task);
    await _saveData();
    notifyListeners();
    return task;
  }

  /// 删除一个已保存任务
  Future<void> deleteTask(String id) async {
    _savedTasks.removeWhere((t) => t.id == id);
    // 同时从所有模块中移除引用
    for (final module in _modules) {
      module.taskIds.remove(id);
    }
    _modules.removeWhere((m) => m.taskIds.isEmpty);
    await _saveData();
    notifyListeners();
  }

  /// 更新一个已保存任务
  Future<void> updateTask({
    required String id,
    String? name,
    Duration? maxDuration,
    Color? timerColor,
  }) async {
    final index = _savedTasks.indexWhere((t) => t.id == id);
    if (index < 0) return;

    _savedTasks[index] = _savedTasks[index].copyWith(
      name: name,
      maxDuration: maxDuration,
      timerColor: timerColor,
    );
    await _saveData();
    notifyListeners();
  }

  // ──── CRUD：模块 ────

  /// 创建模块
  Future<void> createModule({
    required String name,
    required List<String> taskIds,
  }) async {
    final module = TimerModule(name: name, taskIds: taskIds);
    _modules.add(module);
    await _saveData();
    notifyListeners();
  }

  /// 删除模块
  Future<void> deleteModule(String id) async {
    _modules.removeWhere((m) => m.id == id);
    await _saveData();
    notifyListeners();
  }

  /// 更新模块
  Future<void> updateModule({
    required String id,
    String? name,
    List<String>? taskIds,
  }) async {
    final index = _modules.indexWhere((m) => m.id == id);
    if (index < 0) return;

    final module = _modules[index];
    if (name != null) module.name = name;
    if (taskIds != null) module.taskIds = taskIds;
    await _saveData();
    notifyListeners();
  }

  // ──── 查询 ────

  /// 根据 ID 获取已保存任务
  SavedTimerTask? getTaskById(String id) {
    try {
      return _savedTasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }

  /// 获取模块中的任务列表
  List<SavedTimerTask> getTasksInModule(String moduleId) {
    final module = _modules.cast<TimerModule?>().firstWhere(
          (m) => m!.id == moduleId,
          orElse: () => null,
        );
    if (module == null) return [];
    return module.taskIds
        .map((id) => getTaskById(id))
        .whereType<SavedTimerTask>()
        .toList();
  }

  // ──── 持久化 ────

  static const String _tasksKey = 'saved_timer_tasks';
  static const String _modulesKey = 'timer_modules';

  Future<void> _saveData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _tasksKey,
        jsonEncode(_savedTasks.map((t) => t.toJson()).toList()),
      );
      await prefs.setString(
        _modulesKey,
        jsonEncode(_modules.map((m) => m.toJson()).toList()),
      );
    } catch (_) {}
  }

  Future<void> _loadData() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final tasksData = prefs.getString(_tasksKey);
      if (tasksData != null && tasksData.isNotEmpty) {
        final list = jsonDecode(tasksData) as List<dynamic>;
        _savedTasks =
            list.map((e) => SavedTimerTask.fromJson(e as Map<String, dynamic>)).toList();
      }

      final modulesData = prefs.getString(_modulesKey);
      if (modulesData != null && modulesData.isNotEmpty) {
        final list = jsonDecode(modulesData) as List<dynamic>;
        _modules =
            list.map((e) => TimerModule.fromJson(e as Map<String, dynamic>)).toList();
      }

      notifyListeners();
    } catch (_) {}
  }
}
