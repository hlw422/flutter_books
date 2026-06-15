import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/settings/data/repositories/settings_repository_impl.dart';

final manageSettingsProvider = Provider<ManageSettings>((ref) {
  final repository = ref.watch(settingsRepositoryProvider);
  return ManageSettings(repository);
});

final themeModeProvider = StateProvider<ThemeMode>((ref) {
  final settings = ref.watch(manageSettingsProvider);
  return settings.getThemeMode();
});

class ManageSettings {
  final SettingsRepository _repository;

  ManageSettings(this._repository);

  ThemeMode getThemeMode() => _repository.getThemeMode();

  Future<void> setThemeMode(ThemeMode mode) =>
      _repository.setThemeMode(mode);

  String getDefaultSort() => _repository.getDefaultSort();

  Future<void> setDefaultSort(String sort) =>
      _repository.setDefaultSort(sort);

  String getDefaultContentType() => _repository.getDefaultContentType();

  Future<void> setDefaultContentType(String type) =>
      _repository.setDefaultContentType(type);

  String getDefaultFileType() => _repository.getDefaultFileType();

  Future<void> setDefaultFileType(String type) =>
      _repository.setDefaultFileType(type);

  bool getLibraryViewGrid() => _repository.getLibraryViewGrid();

  Future<void> setLibraryViewGrid(bool isGrid) =>
      _repository.setLibraryViewGrid(isGrid);

  String? getStoragePath() => _repository.getStoragePath();

  Future<void> setStoragePath(String path) =>
      _repository.setStoragePath(path);

  String getUserAgent() => _repository.getUserAgent();

  Future<void> setUserAgent(String agent) =>
      _repository.setUserAgent(agent);

  String? getCookie() => _repository.getCookie();

  Future<void> setCookie(String value) => _repository.setCookie(value);

  double getFontSize() => _repository.getFontSize();

  Future<void> setFontSize(double size) => _repository.setFontSize(size);

  double getLineSpacing() => _repository.getLineSpacing();

  Future<void> setLineSpacing(double spacing) =>
      _repository.setLineSpacing(spacing);

  Future<void> clearAll() => _repository.clearAll();
}
