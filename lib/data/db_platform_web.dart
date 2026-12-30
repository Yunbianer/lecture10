import 'package:sqflite_common/sqlite_api.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'schema.dart';

/// Web 端：SQLite 编译成 WebAssembly 跑在 shared worker 里，
/// 数据库落在浏览器的 IndexedDB，刷新页面数据不丢。
Future<Database> openAppDatabase() async {
  return databaseFactoryFfiWebNoWebWorker.openDatabase(
    'notes.db',
    options: buildOpenOptions(),
  );
}
