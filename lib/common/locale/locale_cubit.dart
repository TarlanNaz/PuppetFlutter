import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:puppet/common/settings/settings_storage.dart';

class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._settings) : super(_settings.locale);

  final SettingsStorage _settings;

  Future<void> toggle() async {
    final locale = Locale(state.languageCode == 'ru' ? 'en' : 'ru');
    emit(locale);
    await _settings.setLocale(locale);
  }
}
