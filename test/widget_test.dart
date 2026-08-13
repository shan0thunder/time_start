import 'package:flutter/services.dart';
import 'package:flutter_local_notifications_platform_interface/flutter_local_notifications_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:time_start/app.dart';
import 'package:time_start/features/diary/providers/diary_provider.dart';
import 'package:time_start/features/focus_timer/providers/focus_timer_provider.dart';
import 'package:time_start/features/home/presentation/pages/home_page.dart';
import 'package:time_start/features/home/providers/home_provider.dart';
import 'package:time_start/features/splash/presentation/pages/splash_page.dart';
import 'package:time_start/features/stats/providers/stats_provider.dart';
import 'package:time_start/features/task_manager/providers/task_manager_provider.dart';
import 'package:time_start/shared/providers/theme_provider.dart';

/// 测试用通知平台空实现。
///
/// 测试环境中 `defaultTargetPlatform` 为 android，插件 `initialize` 会读取
/// `FlutterLocalNotificationsPlatform.instance`，若不设置则抛 LateInitializationError。
/// 该 fake 非 Android 实现，使 `resolvePlatformSpecificImplementation` 返回 null，
/// 从而短路所有真实插件通道调用。
class _FakeNotificationsPlatform extends FlutterLocalNotificationsPlatform {}

/// flutter_local_notifications 的 MethodChannel，作为兜底 mock，
/// 防止平台无关的通道调用抛出 MissingPluginException。
const MethodChannel _notificationsChannel =
    MethodChannel('dexterous.com/flutter/local_notifications');

void main() {
  setUp(() {
    // 用内存 mock 替代 SharedPreferences，避免平台通道调用
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('应用启动：闪屏展示后跳转首页', (WidgetTester tester) async {
    // mock 通知平台实例与通道，避免测试中插件抛异常
    FlutterLocalNotificationsPlatform.instance = _FakeNotificationsPlatform();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      _notificationsChannel,
      (MethodCall call) async => null,
    );
    addTearDown(() {
      tester.binding.defaultBinaryMessenger
          .setMockMethodCallHandler(_notificationsChannel, null);
    });

    // 与 main.dart 保持一致的应用装配
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => HomeProvider()),
          ChangeNotifierProvider(create: (_) => FocusTimerProvider()),
          ChangeNotifierProvider(create: (_) => TaskManagerProvider()),
          ChangeNotifierProvider(create: (_) => StatsProvider()),
          ChangeNotifierProvider(create: (_) => DiaryProvider()),
        ],
        child: const App(),
      ),
    );

    // 首帧为闪屏，展示应用名
    expect(find.byType(SplashPage), findsOneWidget);
    expect(find.text('Time Start'), findsOneWidget);

    // 越过闪屏 2 秒延时，等待跳转与转场动画完成
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // 已进入首页
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('概览'), findsOneWidget);
  });
}
