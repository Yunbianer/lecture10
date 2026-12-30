import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// 桌面/移动端：把 JSON 写到应用文档目录，返回落盘路径
Future<String> exportJsonFile(String json) async {
  final dir = await getApplicationDocumentsDirectory();
  final file = File('${dir.path}/notes_export.json');
  await file.writeAsString(json);
  return file.path;
}
