import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Web 端没有文档目录：生成 Blob 触发浏览器下载，返回提示文案
Future<String> exportJsonFile(String json) async {
  final blob = web.Blob(
    [json.toJS].toJS,
    web.BlobPropertyBag(type: 'application/json'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = 'notes_export.json'
    ..style.display = 'none';
  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();
  web.URL.revokeObjectURL(url);
  return '已导出 notes_export.json 到浏览器下载目录';
}
