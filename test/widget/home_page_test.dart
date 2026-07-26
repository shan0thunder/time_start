import 'package:flutter_test/flutter_test.dart';
import 'package:time_start/features/home/presentation/pages/home_page.dart';

import 'package:flutter/material.dart';

void main() {
  group('HomePage', () {
    testWidgets('should render bottom navigation bar', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: HomePage()),
      );

      // 验证底部导航栏存在
      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('概览'), findsOneWidget);
      expect(find.text('任务'), findsOneWidget);
      expect(find.text('我的'), findsOneWidget);
    });
  });
}
