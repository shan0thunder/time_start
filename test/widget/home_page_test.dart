import 'package:flutter/material.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:time_start/features/diary/providers/diary_provider.dart';
import 'package:time_start/features/focus_timer/providers/focus_timer_provider.dart';
import 'package:time_start/features/home/presentation/pages/home_page.dart';
import 'package:time_start/features/stats/providers/stats_provider.dart';
import 'package:time_start/features/task_manager/providers/task_manager_provider.dart';

/// 测试用通知平台空实现，避免插件在测试环境中抛 LateInitializationError
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform {}

Widget _wrapWithProviders() {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => FocusTimerProvider()),
      ChangeNotifierProvider(create: (_) => TaskManagerProvider()),
      ChangeNotifierProvider(create: (_) => StatsProvider()),
      ChangeNotifierProvider(create: (_) => DiaryProvider()),
    ],
    child: const MaterialApp(home: HomePage()),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
  });

  group('HomePage', () {
    testWidgets('should render bottom navigation bar', (tester) async {
      await tester.pumpWidget(_wrapWithProviders());

      // 验证底部导航栏存在
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('概览'), findsOneWidget);
      expect(find.text('任务'), findsOneWidget);
      expect(find.text('我的'), findsOneWidget);
    });
  });
}
