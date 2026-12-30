import 'package:flutter/material.dart';

import 'pages/home_page.dart';
import 'services/settings_service.dart';

/// 启动流程：先把主题读出来再 runApp，避免首帧闪一下默认主题；
/// 顺手把启动次数 +1，写回 shared_preferences。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.instance.loadThemeMode();
  await SettingsService.instance.increaseLaunchCount();
  runApp(const LocalStoreApp());
}

class LocalStoreApp extends StatelessWidget {
  const LocalStoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: SettingsService.instance.themeMode,
      builder: (context, mode, _) {
        return MaterialApp(
          title: '备忘录 · local_store',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: ThemeData(
            colorSchemeSeed: Colors.orange,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.orange,
            brightness: Brightness.dark,
          ),
          home: const HomePage(),
        );
      },
    );
  }
}
