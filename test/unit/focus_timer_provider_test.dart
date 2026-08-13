import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:time_start/features/focus_timer/providers/focus_timer_provider.dart';

/// 测试用通知平台空实现，避免插件在测试环境中抛 LateInitializationError
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform {}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
  });

  test('计时器 stop 后可重新 start 并再次触发完成回调', () async {
    final provider = FocusTimerProvider();
    final completedNames = <String>[];
    provider.onTimerCompleted = (name, color, max, actual) {
      completedNames.add(name);
    };

    await provider.createTimer(
      name: '专注',
      maxDuration: const Duration(minutes: 25),
    );
    final id = provider.timers.first.id;

    // 第一次运行 → 完成
    await provider.startTimer(id);
    await provider.stopTimer(id);
    expect(completedNames, ['专注']);

    // 重新运行：startTimer 应清除旧的完成标记，使第二次 stop 能再次完成。
    // 修复前 _handledCompletionIds 永不清除，第二次 stop 会直接 return，完成回调只触发一次。
    await provider.startTimer(id);
    await provider.stopTimer(id);
    expect(completedNames, ['专注', '专注']);
  });
}
