import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 设置服务：主题模式 + 启动次数，全部落在 shared_preferences。
///
/// getInstance() 是异步的 —— 所以读写都包成 Future，
/// 启动时先 await 再 runApp，避免 build 里同步取值拿到 null。
class SettingsService {
  SettingsService._();

  static final SettingsService instance = SettingsService._();

  static const String _kThemeMode = 'themeMode';
  static const String _kLaunchCount = 'launchCount';

  /// 界面监听这个 ValueNotifier，改主题就会整棵树重建
  final ValueNotifier<ThemeMode> themeMode = ValueNotifier(ThemeMode.system);

  Future<ThemeMode> loadThemeMode() async {
    final sp = await SharedPreferences.getInstance();
    final saved = sp.getString(_kThemeMode);
    themeMode.value = switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    return themeMode.value;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode.value = mode;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kThemeMode, mode.name);
  }

  /// 启动计数：读不到就当 0，读到的值 +1 再写回
  Future<int> increaseLaunchCount() async {
    final sp = await SharedPreferences.getInstance();
    final next = (sp.getInt(_kLaunchCount) ?? 0) + 1;
    await sp.setInt(_kLaunchCount, next);
    return next;
  }

  Future<int> readLaunchCount() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getInt(_kLaunchCount) ?? 0;
  }
}
