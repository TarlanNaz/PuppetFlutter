import 'package:flutter/material.dart';
import 'package:puppet/app.dart';
import 'package:puppet/common/settings/settings_storage.dart';
import 'package:puppet/features/module/data/data_sources/local_module_data_source.dart';
import 'package:puppet/features/module/data/favorites_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final settings = await SettingsStorage.create();
  final local = LocalModuleDataSource(SharedPreferencesAsync());
  final favorites = FavoritesRepository(local);
  final initialFavorites = await favorites.load();
  runApp(
    App(
      settings: settings,
      local: local,
      favorites: favorites,
      initialFavorites: initialFavorites,
    ),
  );
}
