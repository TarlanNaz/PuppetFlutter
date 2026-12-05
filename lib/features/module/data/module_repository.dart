import 'dart:async';

import 'package:puppet/common/network/load_exception.dart';
import 'package:puppet/features/module/data/data_sources/i_local_module_data_source.dart';
import 'package:puppet/features/module/data/data_sources/i_module_data_source.dart';
import 'package:puppet/features/module/data/dto/module_dto.dart';
import 'package:puppet/features/module/data/dto/module_page_dto.dart';
import 'package:puppet/features/module/data/mappers/module_mapper.dart';
import 'package:puppet/features/module/data/mappers/stored_module_mapper.dart';
import 'package:puppet/features/module/domain/i_module_repository.dart';
import 'package:puppet/features/module/domain/module_details.dart';
import 'package:puppet/features/module/domain/module_page.dart';

final class ModuleRepository implements IModuleRepository {
  const ModuleRepository(this._network, this._local);

  final IModuleDataSource _network;
  final ILocalModuleDataSource _local;

  static const int _relatedCount = 3;

  @override
  Future<ModulePage> searchModules(
    String query, {
    required int offset,
    required int limit,
  }) async {
    final search = query.trim();
    final ModulePageDto page;
    try {
      page = await _network.getModules(
        offset: offset,
        limit: limit,
        query: search,
      );
    } on LoadException catch (error) {
      if (!_canUseCache(error)) rethrow;
      final cached = await _local.getPage(search, offset, limit);
      if (cached == null) rethrow;
      final nextOffset = offset + cached.items.length;
      final hasMore =
          cached.hasMore &&
          nextOffset > offset &&
          await _local.getPage(search, nextOffset, limit) != null;
      return ModulePage(
        items: [for (final item in cached.items) item.toModel()],
        hasMore: hasMore,
        fromCache: true,
      );
    }
    final items = [for (final dto in page.results) dto.toModel()];
    final hasMore = page.pagination.next != null;
    await _saveCache(
      () => _local.savePage(search, offset, limit, (
        items: [for (final item in items) item.toStored()],
        hasMore: hasMore,
      )),
    );
    return ModulePage(items: items, hasMore: hasMore);
  }

  @override
  Future<ModuleDetails> getDetails(String slug) async {
    final ModuleDetails details;
    try {
      details = await _getNetworkDetails(slug);
    } on LoadException catch (error) {
      if (!_canUseCache(error)) rethrow;
      final cached = await _local.getDetails(slug);
      if (cached != null) {
        return ModuleDetails(
          module: cached.module.toModel(),
          related: [for (final item in cached.related) item.toModel()],
          fromCache: true,
        );
      }
      for (final item in await _local.getFavorites()) {
        if (item.slug == slug) {
          return ModuleDetails(
            module: item.toModel(),
            related: const [],
            fromCache: true,
          );
        }
      }
      rethrow;
    }
    await _saveCache(
      () => _local.saveDetails(slug, (
        module: details.module.toStored(),
        related: [for (final item in details.related) item.toStored()],
      )),
    );
    return details;
  }

  Future<ModuleDetails> _getNetworkDetails(String slug) async {
    final dash = slug.indexOf('-');
    if (dash <= 0) throw const NotFoundException();
    final owner = slug.substring(0, dash);

    final ModuleDto module;
    final ModulePageDto sameOwner;
    try {
      (module, sameOwner) = await (
        _network.getModule(slug),
        _network.getModules(offset: 0, limit: _relatedCount + 1, owner: owner),
      ).wait;
    } on ParallelWaitError<
      (ModuleDto?, ModulePageDto?),
      (AsyncError?, AsyncError?)
    > catch (error) {
      final first = error.errors.$1;
      if (first == null) {
        return ModuleDetails(
          module: error.values.$1!.toModel(),
          related: const [],
        );
      }
      Error.throwWithStackTrace(first.error, first.stackTrace);
    }

    return ModuleDetails(
      module: module.toModel(),
      related: [
        for (final dto in sameOwner.results)
          if (dto.slug != module.slug) dto.toModel(),
      ].take(_relatedCount).toList(),
    );
  }

  bool _canUseCache(LoadException error) =>
      error is NoConnectionException || error is TimeoutLoadException;

  Future<void> _saveCache(Future<void> Function() save) async {
    try {
      await save();
    } catch (_) {
      // Данные из сети доступны даже при ошибке записи кэша.
    }
  }
}
