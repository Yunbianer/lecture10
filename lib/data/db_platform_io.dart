import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'schema.dart';

bool _inited = false;

/// 桌面/移动端：走 sqflite_common_ffi（Windows 上就是本地 .db 文件）
Future<Database> openAppDatabase() async {
  if (!_inited) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
    _inited = true;
  }
  return databaseFactory.openDatabase('notes.db', options: buildOpenOptions());
}
