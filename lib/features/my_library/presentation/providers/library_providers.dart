import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/my_library/data/datasources/local_datasource.dart';
import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/features/settings/domain/usecases/manage_settings.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' show LibrarySort;

final librarySortProvider = StateProvider<LibrarySort>(
  (ref) => LibrarySort.dateAddedDesc,
);

final librarySearchQueryProvider = StateProvider<String>((ref) => '');

final libraryBooksProvider =
    FutureProvider.autoDispose<List<LibraryBook>>((ref) {
  final datasource = ref.watch(localDatasourceProvider);
  final sort = ref.watch(librarySortProvider);
  final query = ref.watch(librarySearchQueryProvider);

  if (query.trim().isNotEmpty) {
    return datasource.searchBooks(query, sort: sort);
  }

  return datasource.getAllBooks(sort: sort);
});

final libraryViewGridProvider = Provider<bool>((ref) {
  final settings = ref.watch(manageSettingsProvider);
  return settings.getLibraryViewGrid();
});
