import 'dart:async';
import 'dart:js_interop';

import 'package:puppet/common/platform/export_result.dart';
import 'package:web/web.dart' as web;

Future<ExportResult> exportTextFile(String fileName, String content) async {
  try {
    final blob = web.Blob(
      [content.toJS].toJS,
      web.BlobPropertyBag(type: 'application/json;charset=utf-8'),
    );
    final url = web.URL.createObjectURL(blob);
    try {
      web.HTMLAnchorElement()
        ..href = url
        ..download = fileName
        ..click();
    } finally {
      Timer(const Duration(seconds: 1), () => web.URL.revokeObjectURL(url));
    }
    return const ExportDownloaded();
  } catch (_) {
    return const ExportFailed();
  }
}
