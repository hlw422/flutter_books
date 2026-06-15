import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_open_lib/core/constants/app_constants.dart';

final preferencesServiceProvider = Provider<PreferencesService>((ref) {
  throw UnimplementedError('Initialize PreferencesService before use');
});

class PreferencesService {
  static const _keyThemeMode = 'theme_mode';
  static const _keyDefaultSort = 'default_sort';
  static const _keyDefaultContentType = 'default_content_type';
  static const _keyDefaultFileType = 'default_file_type';
  static const _keyLastSearchQuery = 'last_search_query';
  static const _keyLibraryViewGrid = 'library_view_grid';
  static const _keyStoragePath = 'storage_path';
  static const _keyUserAgent = 'user_agent';
  static const _keyCookie = 'cookie';
  static const _keyFontSize = 'font_size';
  static const _keyLineSpacing = 'line_spacing';

  final SharedPreferences _prefs;

  PreferencesService(this._prefs);

  static Future<PreferencesService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return PreferencesService(prefs);
  }

  ThemeMode get themeMode {
    final value = _prefs.getString(_keyThemeMode);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setThemeMode(ThemeMode mode) {
    return _prefs.setString(_keyThemeMode, mode.name);
  }

  String get defaultSort => _prefs.getString(_keyDefaultSort) ?? '';

  Future<void> setDefaultSort(String sort) {
    return _prefs.setString(_keyDefaultSort, sort);
  }

  String get defaultContentType =>
      _prefs.getString(_keyDefaultContentType) ?? 'book_any';

  Future<void> setDefaultContentType(String type) {
    return _prefs.setString(_keyDefaultContentType, type);
  }

  String get defaultFileType => _prefs.getString(_keyDefaultFileType) ?? '';

  Future<void> setDefaultFileType(String type) {
    return _prefs.setString(_keyDefaultFileType, type);
  }

  String? get lastSearchQuery => _prefs.getString(_keyLastSearchQuery);

  Future<void> setLastSearchQuery(String query) {
    return _prefs.setString(_keyLastSearchQuery, query);
  }

  bool get libraryViewGrid => _prefs.getBool(_keyLibraryViewGrid) ?? false;

  Future<void> setLibraryViewGrid(bool isGrid) {
    return _prefs.setBool(_keyLibraryViewGrid, isGrid);
  }

  String? get storagePath => _prefs.getString(_keyStoragePath);

  Future<void> setStoragePath(String path) {
    return _prefs.setString(_keyStoragePath, path);
  }

  String get userAgent =>
      _prefs.getString(_keyUserAgent) ?? AppConstants.defaultUserAgent;

  Future<void> setUserAgent(String agent) {
    return _prefs.setString(_keyUserAgent, agent);
  }

  String? get cookie => _prefs.getString(_keyCookie);

  Future<void> setCookie(String value) {
    return _prefs.setString(_keyCookie, value);
  }

  double get fontSize => _prefs.getDouble(_keyFontSize) ?? 16.0;

  Future<void> setFontSize(double size) {
    return _prefs.setDouble(_keyFontSize, size);
  }

  double get lineSpacing => _prefs.getDouble(_keyLineSpacing) ?? 1.5;

  Future<void> setLineSpacing(double spacing) {
    return _prefs.setDouble(_keyLineSpacing, spacing);
  }

  Future<void> clear() => _prefs.clear();
}
