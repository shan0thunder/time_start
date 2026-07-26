import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'shared/providers/theme_provider.dart';
import 'features/home/providers/home_provider.dart';
import 'features/settings/providers/settings_provider.dart';
import 'features/focus_timer/providers/focus_timer_provider.dart';
import 'features/task_manager/providers/task_manager_provider.dart';
import 'features/stats/providers/stats_provider.dart';
import 'features/diary/providers/diary_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => FocusTimerProvider()),
        ChangeNotifierProvider(create: (_) => TaskManagerProvider()),
        ChangeNotifierProvider(create: (_) => StatsProvider()),
        ChangeNotifierProvider(create: (_) => DiaryProvider()),
      ],
      child: const App(),
    ),
  );
}
