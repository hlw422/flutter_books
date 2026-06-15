import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_search/data/datasources/annas_archive_datasource.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';
import 'package:flutter_open_lib/features/book_search/domain/repositories/search_repository.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  final datasource = ref.watch(annasArchiveDatasourceProvider);
  return SearchRepositoryImpl(datasource);
});

class SearchRepositoryImpl implements SearchRepository {
  final AnnasArchiveDatasource _datasource;

  SearchRepositoryImpl(this._datasource);

  @override
  Future<List<Book>> searchBooks({
    required String query,
    String contentType = '',
    String fileType = '',
    String sort = '',
  }) {
    return _datasource.searchBooks(
      query: query,
      contentType: contentType,
      fileType: fileType,
      sort: sort,
    );
  }
}
