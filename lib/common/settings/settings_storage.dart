import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class SettingsStorage {
  SettingsStorage._(this._preferences);

  static const _themeKey = 'settings.theme';
  static const _localeKey = 'settings.locale';

  final SharedPreferencesWithCache _preferences;

  static Future<SettingsStorage> create() async {
    return SettingsStorage._(
      await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_themeKey, _localeKey},
        ),
      ),
    );
  }

  ThemeMode get themeMode => _preferences.getString(_themeKey) == 'dark'
      ? ThemeMode.dark
      : ThemeMode.light;

  Locale get locale =>
      Locale(_preferences.getString(_localeKey) == 'en' ? 'en' : 'ru');

  Future<void> setThemeMode(ThemeMode mode) =>
      _preferences.setString(_themeKey, mode.name);

  Future<void> setLocale(Locale locale) =>
      _preferences.setString(_localeKey, locale.languageCode);
}
