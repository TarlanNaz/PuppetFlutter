import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:puppet/common/platform/export_result.dart';

Future<ExportResult> exportTextFile(String fileName, String content) async {
  try {
    final directory =
        await getDownloadsDirectory() ??
        await getApplicationDocumentsDirectory();
    await directory.create(recursive: true);
    final file = File('${directory.path}${Platform.pathSeparator}$fileName');
    await file.writeAsString(content, flush: true);
    return ExportSaved(file.path);
  } on MissingPluginException {
    return const ExportUnsupported();
  } on UnsupportedError {
    return const ExportUnsupported();
  } catch (_) {
    return const ExportFailed();
  }
}
