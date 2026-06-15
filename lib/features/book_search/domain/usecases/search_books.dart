import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';
import 'package:flutter_open_lib/features/book_search/domain/repositories/search_repository.dart';

class SearchBooks {
  final SearchRepository _repository;

  SearchBooks(this._repository);

  Future<List<Book>> call({
    required String query,
    String contentType = '',
    String fileType = '',
    String sort = '',
  }) {
    if (query.trim().isEmpty) return Future.value([]);
    return _repository.searchBooks(
      query: query,
      contentType: contentType,
      fileType: fileType,
      sort: sort,
    );
  }
}
