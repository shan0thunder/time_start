import 'package:uuid/uuid.dart';

/// 任务模块
///
/// 由多个正计时任务组成的集合，可一键启动全部。
class TimerModule {
  final String id;
  String name;
  List<String> taskIds; // 引用的 SavedTimerTask.id 列表

  TimerModule({
    String? id,
    required this.name,
    List<String>? taskIds,
  })  : id = id ?? const Uuid().v4(),
        taskIds = taskIds ?? [];

  /// 模块中包含的任务数
  int get taskCount => taskIds.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'taskIds': taskIds,
      };

  factory TimerModule.fromJson(Map<String, dynamic> json) {
    return TimerModule(
      id: json['id'] as String,
      name: json['name'] as String,
      taskIds: (json['taskIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is TimerModule && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
