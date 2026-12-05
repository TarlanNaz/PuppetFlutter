import 'dart:convert';

import 'package:puppet/features/module/data/data_sources/i_local_module_data_source.dart';
import 'package:puppet/features/module/data/dto/stored_module_dto.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class LocalModuleDataSource implements ILocalModuleDataSource {
  LocalModuleDataSource(this._preferences);

  static const _pagePrefix = 'modules.page';
  static const _detailPrefix = 'modules.detail';
  static const _favoritesKey = 'modules.favorites';

  final SharedPreferencesAsync _preferences;

  String _pageKey(String query, int offset, int limit) =>
      '$_pagePrefix.$limit.$offset.${Uri.encodeComponent(query)}';

  @override
  Future<StoredModulePage?> getPage(String query, int offset, int limit) {
    return _read(_pageKey(query, offset, limit), (json) {
      final page = json as Map<String, dynamic>;
      return (
        items: _decodeModules(page['items']),
        hasMore: page['hasMore'] as bool,
      );
    });
  }

  @override
  Future<void> savePage(
    String query,
    int offset,
    int limit,
    StoredModulePage page,
  ) => _preferences.setString(
    _pageKey(query, offset, limit),
    jsonEncode({'items': page.items, 'hasMore': page.hasMore}),
  );

  @override
  Future<StoredModuleDetails?> getDetails(String slug) {
    return _read('$_detailPrefix.$slug', (json) {
      final details = json as Map<String, dynamic>;
      return (
        module: StoredModuleDto.fromJson(
          details['module'] as Map<String, dynamic>,
        ),
        related: _decodeModules(details['related']),
      );
    });
  }

  @override
  Future<void> saveDetails(String slug, StoredModuleDetails details) =>
      _preferences.setString(
        '$_detailPrefix.$slug',
        jsonEncode({'module': details.module, 'related': details.related}),
      );

  @override
  Future<List<StoredModuleDto>> getFavorites() async =>
      await _read(_favoritesKey, _decodeModules) ?? [];

  @override
  Future<void> saveFavorites(List<StoredModuleDto> items) =>
      _preferences.setString(_favoritesKey, jsonEncode(items));

  Future<T?> _read<T>(String key, T Function(Object?) decode) async {
    try {
      final text = await _preferences.getString(key);
      return text == null ? null : decode(jsonDecode(text));
    } catch (_) {
      // Повреждённую или недоступную запись считаем отсутствующей.
      return null;
    }
  }

  List<StoredModuleDto> _decodeModules(Object? json) => [
    for (final item in json as List<dynamic>)
      StoredModuleDto.fromJson(item as Map<String, dynamic>),
  ];
}
