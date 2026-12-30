import 'package:sqflite_common/sqlite_api.dart';

/// 数据库版本。升版本号是迁移的第一步：
/// openDatabase 发现「代码 version > 库 version」时才会调 onUpgrade。
const int kDbVersion = 2;

/// 最新建表语句：新用户一次到位（onCreate 只在新库第一次创建时执行）
const String kCreateNotesSql = '''
CREATE TABLE notes(
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  body TEXT,
  pinned INT DEFAULT 0,
  color TEXT DEFAULT 'orange',
  updatedAt TEXT
)
''';

Future<void> createSchema(Database db, int version) async {
  await db.execute(kCreateNotesSql);
}

/// 老用户升级：v1 → v2 补 color 列，老数据一条不丢（新列老行补默认值）。
/// 跨多个版本要逐级判断，不假设用户装过每个版本。
Future<void> upgradeSchema(Database db, int oldVersion, int newVersion) async {
  if (oldVersion < 2) {
    await db.execute(
      "ALTER TABLE notes ADD COLUMN color TEXT DEFAULT 'orange'",
    );
  }
}

OpenDatabaseOptions buildOpenOptions() {
  return OpenDatabaseOptions(
    version: kDbVersion,
    onCreate: createSchema,
    onUpgrade: upgradeSchema,
  );
}
