import 'dart:convert';

import 'package:puppet/common/platform/export_result.dart';
import 'package:puppet/common/platform/file_export.dart';
import 'package:puppet/features/module/data/data_sources/i_local_module_data_source.dart';
import 'package:puppet/features/module/data/mappers/stored_module_mapper.dart';
import 'package:puppet/features/module/domain/module_model.dart';

final class FavoritesRepository {
  const FavoritesRepository(this._local);

  final ILocalModuleDataSource _local;

  Future<List<ModuleModel>> load() async => [
    for (final item in await _local.getFavorites()) item.toModel(),
  ];

  Future<void> save(List<ModuleModel> items) =>
      _local.saveFavorites([for (final item in items) item.toStored()]);

  Future<ExportResult> export(List<ModuleModel> items) {
    final content = const JsonEncoder.withIndent('  ')
        .convert([for (final item in items) item.toStored()]);
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    return exportTextFile('puppet-favorites-$timestamp.json', content);
  }
}
