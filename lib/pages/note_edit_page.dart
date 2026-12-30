import 'package:flutter/material.dart';

import '../models/note.dart';

/// 新建 / 编辑备忘录。返回 true 表示有改动，列表页据此刷新。
class NoteEditPage extends StatefulWidget {
  const NoteEditPage({super.key, this.note});

  final Note? note;

  @override
  State<NoteEditPage> createState() => _NoteEditPageState();
}

class _NoteEditPageState extends State<NoteEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _bodyCtrl;
  late String _color;
  late bool _pinned;

  static const _colors = <String, Color>{
    'orange': Color(0xFFFFE0B2),
    'green': Color(0xFFC8E6C9),
    'blue': Color(0xFFB3E5FC),
  };

  @override
  void initState() {
    super.initState();
    final note = widget.note;
    _titleCtrl = TextEditingController(text: note?.title ?? '');
    _bodyCtrl = TextEditingController(text: note?.body ?? '');
    _color = note?.color ?? 'orange';
    _pinned = note?.pinned ?? false;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final now = DateTime.now().toIso8601String();
    final note = (widget.note ?? Note(title: '', body: '', updatedAt: now))
        .copyWith(
          title: _titleCtrl.text.trim(),
          body: _bodyCtrl.text.trim(),
          color: _color,
          pinned: _pinned,
          updatedAt: now,
        );
    Navigator.pop(context, note);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.note != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? '编辑备忘录' : '新建备忘录'),
        actions: [
          TextButton(onPressed: _save, child: const Text('保存')),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: '标题',
                hintText: '必填，比如：买书',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return '标题不能为空';
                }
                if (value.trim().length > 30) {
                  return '标题最多 30 个字';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _bodyCtrl,
              maxLines: 6,
              decoration: const InputDecoration(
                labelText: '正文',
                hintText: '写点什么…',
                border: OutlineInputBorder(),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('便签颜色'),
                const SizedBox(width: 12),
                ..._colors.entries.map(
                  (entry) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(switch (entry.key) {
                        'green' => '绿',
                        'blue' => '蓝',
                        _ => '橙',
                      }),
                      selected: _color == entry.key,
                      selectedColor: entry.value,
                      onSelected: (_) => setState(() => _color = entry.key),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('置顶'),
              subtitle: const Text('置顶的备忘录排在列表最前'),
              value: _pinned,
              onChanged: (value) => setState(() => _pinned = value),
            ),
          ],
        ),
      ),
    );
  }
}
