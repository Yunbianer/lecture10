import 'package:flutter/material.dart';

import '../data/note_repository.dart';
import '../services/settings_service.dart';

/// 设置页：主题记忆（shared_preferences）+ 启动次数 + 清空数据
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  int _launchCount = 0;

  @override
  void initState() {
    super.initState();
    SettingsService.instance.readLaunchCount().then((value) {
      if (mounted) {
        setState(() => _launchCount = value);
      }
    });
  }

  Future<void> _clearNotes() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清空备忘录'),
        content: const Text('会删掉 notes 表里的全部记录，确定吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('清空'),
          ),
        ],
      ),
    );
    if (ok != true) {
      return;
    }
    await NoteRepository().clear();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('备忘录已清空，回列表页下拉刷新看看')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '主题模式',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '切换后写进 shared_preferences，关掉再开还是这个颜色',
                    style: TextStyle(
                      fontSize: 12,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: SettingsService.instance.themeMode,
                    builder: (context, mode, _) {
                      return SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            label: Text('跟随系统'),
                            icon: Icon(Icons.brightness_auto),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            label: Text('浅色'),
                            icon: Icon(Icons.light_mode),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            label: Text('深色'),
                            icon: Icon(Icons.dark_mode),
                          ),
                        ],
                        selected: {mode},
                        onSelectionChanged: (selection) {
                          SettingsService.instance.setThemeMode(selection.first);
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.rocket_launch_outlined),
              title: const Text('启动次数'),
              subtitle: const Text('存在 shared_preferences 里的一个 int'),
              trailing: Text(
                '$_launchCount 次',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.delete_sweep_outlined),
              title: const Text('清空全部备忘录'),
              subtitle: const Text('会真的删库里的记录，慎点'),
              trailing: const Icon(Icons.chevron_right),
              onTap: _clearNotes,
            ),
          ),
          const SizedBox(height: 24),
          Text(
            '存储选型：配置类（主题、启动次数）走 shared_preferences；'
            '结构化记录（备忘录）走 sqflite，支持条件查询与置顶排序；'
            '导出用文件', 
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
