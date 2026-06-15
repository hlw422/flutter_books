import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/shared/services/preferences_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final prefs = ref.watch(preferencesServiceProvider);
  return SettingsRepositoryImpl(prefs);
});

abstract class SettingsRepository {
  ThemeMode getThemeMode();
  Future<void> setThemeMode(ThemeMode mode);
  String getDefaultSort();
  Future<void> setDefaultSort(String sort);
  String getDefaultContentType();
  Future<void> setDefaultContentType(String type);
  String getDefaultFileType();
  Future<void> setDefaultFileType(String type);
  bool getLibraryViewGrid();
  Future<void> setLibraryViewGrid(bool isGrid);
  String? getStoragePath();
  Future<void> setStoragePath(String path);
  String getUserAgent();
  Future<void> setUserAgent(String agent);
  String? getCookie();
  Future<void> setCookie(String value);
  double getFontSize();
  Future<void> setFontSize(double size);
  double getLineSpacing();
  Future<void> setLineSpacing(double spacing);
  Future<void> clearAll();
}

class SettingsRepositoryImpl implements SettingsRepository {
  final PreferencesService _prefs;

  SettingsRepositoryImpl(this._prefs);

  @override
  ThemeMode getThemeMode() => _prefs.themeMode;

  @override
  Future<void> setThemeMode(ThemeMode mode) => _prefs.setThemeMode(mode);

  @override
  String getDefaultSort() => _prefs.defaultSort;

  @override
  Future<void> setDefaultSort(String sort) => _prefs.setDefaultSort(sort);

  @override
  String getDefaultContentType() => _prefs.defaultContentType;

  @override
  Future<void> setDefaultContentType(String type) =>
      _prefs.setDefaultContentType(type);

  @override
  String getDefaultFileType() => _prefs.defaultFileType;

  @override
  Future<void> setDefaultFileType(String type) =>
      _prefs.setDefaultFileType(type);

  @override
  bool getLibraryViewGrid() => _prefs.libraryViewGrid;

  @override
  Future<void> setLibraryViewGrid(bool isGrid) =>
      _prefs.setLibraryViewGrid(isGrid);

  @override
  String? getStoragePath() => _prefs.storagePath;

  @override
  Future<void> setStoragePath(String path) => _prefs.setStoragePath(path);

  @override
  String getUserAgent() => _prefs.userAgent;

  @override
  Future<void> setUserAgent(String agent) => _prefs.setUserAgent(agent);

  @override
  String? getCookie() => _prefs.cookie;

  @override
  Future<void> setCookie(String value) => _prefs.setCookie(value);

  @override
  double getFontSize() => _prefs.fontSize;

  @override
  Future<void> setFontSize(double size) => _prefs.setFontSize(size);

  @override
  double getLineSpacing() => _prefs.lineSpacing;

  @override
  Future<void> setLineSpacing(double spacing) => _prefs.setLineSpacing(spacing);

  @override
  Future<void> clearAll() => _prefs.clear();
}
