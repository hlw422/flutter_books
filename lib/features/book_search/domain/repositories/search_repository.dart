import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

abstract class SearchRepository {
  Future<List<Book>> searchBooks({
    required String query,
    String contentType,
    String fileType,
    String sort,
  });
}
