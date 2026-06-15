import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_search/data/repositories/search_repository_impl.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';
import 'package:flutter_open_lib/features/book_search/domain/usecases/search_books.dart';
import 'package:flutter_open_lib/features/settings/domain/usecases/manage_settings.dart';

final searchBooksUseCaseProvider = Provider<SearchBooks>((ref) {
  final repository = ref.watch(searchRepositoryProvider);
  return SearchBooks(repository);
});

final searchQueryProvider = StateProvider<String>((ref) => '');

final contentTypeProvider = StateProvider<String>((ref) {
  final settings = ref.read(manageSettingsProvider);
  return settings.getDefaultContentType();
});

final fileTypeProvider = StateProvider<String>((ref) {
  final settings = ref.read(manageSettingsProvider);
  return settings.getDefaultFileType();
});

final sortProvider = StateProvider<String>((ref) {
  final settings = ref.read(manageSettingsProvider);
  return settings.getDefaultSort();
});

final searchResultsProvider =
    FutureProvider.autoDispose<List<Book>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];

  final useCase = ref.watch(searchBooksUseCaseProvider);
  final contentType = ref.watch(contentTypeProvider);
  final fileType = ref.watch(fileTypeProvider);
  final sort = ref.watch(sortProvider);

  return useCase(
    query: query,
    contentType: contentType,
    fileType: fileType,
    sort: sort,
  );
});
