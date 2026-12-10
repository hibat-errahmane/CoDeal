import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleCubit extends Cubit<Locale> {
  static const String _storageKey = 'app_locale';
  static const Locale defaultLocale = Locale('en');

  LocaleCubit() : super(defaultLocale) {
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final code = prefs.getString(_storageKey);
      if (code != null && (code == 'en' || code == 'ar')) {
        if (!isClosed && state.languageCode != code) {
          emit(Locale(code));
        }
      }
    } catch (_) {
      // Keep English as the default language if preferences fail to load.
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (locale.languageCode != 'en' && locale.languageCode != 'ar') return;
    if (state.languageCode == locale.languageCode) return;
    emit(locale);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, locale.languageCode);
    } catch (_) {
      // Ignore persistence errors; in-memory locale is already updated.
    }
  }

  Future<void> toggleLocale() {
    final next = state.languageCode == 'ar'
        ? const Locale('en')
        : const Locale('ar');
    return setLocale(next);
  }
}
