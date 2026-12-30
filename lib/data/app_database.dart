import 'package:sqflite_common/sqlite_api.dart';

import 'db_platform.dart' as platform;

Database? _db;

/// 单例连接：整个 App 共用一个 notes.db 连接
Future<Database> appDatabase() async {
  return _db ??= await platform.openAppDatabase();
}
