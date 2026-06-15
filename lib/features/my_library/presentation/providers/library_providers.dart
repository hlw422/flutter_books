import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/my_library/data/repositories/library_repository_impl.dart';
import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/features/my_library/domain/usecases/delete_library_book.dart';
import 'package:flutter_open_lib/features/my_library/domain/usecases/get_library_books.dart';
import 'package:flutter_open_lib/features/settings/domain/usecases/manage_settings.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' show LibrarySort;

final getLibraryBooksUseCaseProvider = Provider<GetLibraryBooks>((ref) {
  final repository = ref.watch(libraryRepositoryProvider);
  return GetLibraryBooks(repository);
});

final deleteLibraryBookUseCaseProvider = Provider<DeleteLibraryBook>((ref) {
  final repository = ref.watch(libraryRepositoryProvider);
  return DeleteLibraryBook(repository);
});

final librarySortProvider = StateProvider<LibrarySort>(
  (ref) => LibrarySort.dateAddedDesc,
);

final librarySearchQueryProvider = StateProvider<String>((ref) => '');

final libraryBooksProvider =
    FutureProvider.autoDispose<List<LibraryBook>>((ref) {
  final useCase = ref.watch(getLibraryBooksUseCaseProvider);
  final sort = ref.watch(librarySortProvider);
  final query = ref.watch(librarySearchQueryProvider);

  return useCase(query: query, sort: sort);
});

final libraryViewGridProvider = Provider<bool>((ref) {
  final settings = ref.watch(manageSettingsProvider);
  return settings.getLibraryViewGrid();
});
