import 'package:flutter/material.dart';

import 'data/note_repository.dart';
import 'models/note.dart';
import 'pages/home_page.dart';
import 'services/settings_service.dart';

/// 启动流程：先把主题读出来再 runApp，避免首帧闪一下默认主题；
/// 顺手把启动次数 +1，写回 shared_preferences。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SettingsService.instance.loadThemeMode();
  await SettingsService.instance.increaseLaunchCount();
  await _seedDemoNotesIfNeeded();
  runApp(const LocalStoreApp());
}

/// 演示入口：带 ?seed=1 打开时，如果库里还没有数据就塞 4 条示例备忘录，
/// 方便直接展示列表、置顶排序和关键词搜索。
Future<void> _seedDemoNotesIfNeeded() async {
  if (Uri.base.queryParameters['seed'] != '1') {
    return;
  }
  final repo = NoteRepository();
  if ((await repo.search('')).isNotEmpty) {
    return;
  }
  final now = DateTime.now();
  final samples = <Note>[
    Note(
      title: '买书',
      body: '去书店取《Flutter实战》第二版',
      pinned: true,
      color: 'orange',
      updatedAt: now.toIso8601String(),
    ),
    Note(
      title: '第10课作业',
      body: 'local_store 三步三提交：主题记忆、备忘录 CRUD、搜索导出',
      color: 'green',
      updatedAt: now.subtract(const Duration(minutes: 30)).toIso8601String(),
    ),
    Note(
      title: '密码不要存明文',
      body: '敏感数据不落盘，必须存就用 secure storage',
      color: 'blue',
      updatedAt: now.subtract(const Duration(hours: 2)).toIso8601String(),
    ),
    Note(
      title: '迁移三件套',
      body: '升 version、onCreate 同步最新 DDL、onUpgrade 补列',
      color: 'orange',
      updatedAt: now.subtract(const Duration(days: 1)).toIso8601String(),
    ),
  ];
  for (final note in samples) {
    await repo.insert(note);
  }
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
