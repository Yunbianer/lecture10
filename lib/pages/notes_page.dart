import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/note_repository.dart';
import '../models/note.dart';
import '../services/export_service.dart';
import 'note_edit_page.dart';

/// 备忘录主列表：关键词搜索 + 置顶优先 + 增删改 + 全量导出
class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final _repo = NoteRepository();
  final _searchCtrl = TextEditingController();

  List<Note> _notes = const [];
  bool _loading = true;

  static const _noteColors = <String, Color>{
    'orange': Color(0xFFFFE0B2),
    'green': Color(0xFFC8E6C9),
    'blue': Color(0xFFB3E5FC),
  };

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final notes = await _repo.search(_searchCtrl.text);
    if (!mounted) {
      return;
    }
    setState(() {
      _notes = notes;
      _loading = false;
    });
  }

  Future<void> _openEditor([Note? note]) async {
    final result = await Navigator.push<Note>(
      context,
      MaterialPageRoute(builder: (_) => NoteEditPage(note: note)),
    );
    if (result == null) {
      return;
    }
    if (result.id == null) {
      await _repo.insert(result);
    } else {
      await _repo.update(result);
    }
    await _load();
  }

  Future<void> _togglePin(Note note) async {
    await _repo.update(note.copyWith(pinned: !note.pinned));
    await _load();
  }

  Future<void> _delete(Note note) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除备忘录'),
        content: Text('确定删除「${note.title}」吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('删除'),
          ),
        ],
      ),
    );
    if (ok != true) {
      return;
    }
    await _repo.delete(note.id!);
    await _load();
  }

  Future<void> _export() async {
    final all = await _repo.search('');
    final json = const JsonEncoder.withIndent('  ')
        .convert(all.map((n) => n.toJson()).toList());
    final where = await exportJsonFile(json);
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('已导出 ${all.length} 条备忘录：$where')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('备忘录'),
        actions: [
          IconButton(
            tooltip: '导出全部为 JSON',
            onPressed: _export,
            icon: const Icon(Icons.ios_share),
          ),
          IconButton(
            tooltip: '刷新',
            onPressed: _load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: '搜标题或正文，比如：买书',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _load();
                        },
                      ),
                border: const OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (_) => _load(),
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openEditor(),
        icon: const Icon(Icons.add),
        label: const Text('新建'),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_notes.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _searchCtrl.text.isEmpty
                    ? Icons.sticky_note_2_outlined
                    : Icons.search_off,
                size: 56,
                color: Theme.of(context).colorScheme.outline,
              ),
              const SizedBox(height: 12),
              Text(
                _searchCtrl.text.isEmpty
                    ? '还没有备忘录，点右下角「新建」写一条'
                    : '没有匹配「${_searchCtrl.text}」的备忘录',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      itemCount: _notes.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final note = _notes[index];
        return Card(
          color: _noteColors[note.color] ?? _noteColors['orange'],
          elevation: 0,
          child: ListTile(
            onTap: () => _openEditor(note),
            leading: IconButton(
              tooltip: note.pinned ? '取消置顶' : '置顶',
              onPressed: () => _togglePin(note),
              icon: Icon(
                note.pinned ? Icons.push_pin : Icons.push_pin_outlined,
              ),
            ),
            title: Text(
              note.title,
              style: TextStyle(
                fontWeight: note.pinned ? FontWeight.bold : FontWeight.w600,
              ),
            ),
            subtitle: Text(
              note.body.isEmpty ? '（无正文）' : note.body,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              tooltip: '删除',
              onPressed: () => _delete(note),
              icon: const Icon(Icons.delete_outline),
            ),
          ),
        );
      },
    );
  }
}
