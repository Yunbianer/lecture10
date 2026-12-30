import 'package:sqflite_common/sqlite_api.dart';

import '../models/note.dart';
import 'app_database.dart';

/// 备忘录仓库：把 SQL 操作收在一处，页面层只管调用。
class NoteRepository {
  /// 条件查询用参数化占位符：结构是 SQL，值是参数，输入永远成不了代码
  Future<List<Note>> search(String keyword) async {
    final db = await appDatabase();
    final kw = keyword.trim();
    if (kw.isEmpty) {
      return _queryAll(db);
    }
    final rows = await db.query(
      'notes',
      where: 'title LIKE ? OR body LIKE ?',
      whereArgs: ['%$kw%', '%$kw%'],
      orderBy: 'pinned DESC, updatedAt DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<List<Note>> _queryAll(Database db) async {
    final rows = await db.query(
      'notes',
      orderBy: 'pinned DESC, updatedAt DESC',
    );
    return rows.map(Note.fromMap).toList();
  }

  Future<int> insert(Note note) async {
    final db = await appDatabase();
    return db.insert('notes', note.toMap());
  }

  Future<int> update(Note note) async {
    final db = await appDatabase();
    return db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await appDatabase();
    return db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> clear() async {
    final db = await appDatabase();
    return db.delete('notes');
  }
}
