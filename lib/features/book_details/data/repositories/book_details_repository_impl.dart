import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_details/data/datasources/book_details_datasource.dart';
import 'package:flutter_open_lib/features/book_details/domain/entities/book_details.dart';
import 'package:flutter_open_lib/features/book_details/domain/repositories/book_details_repository.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

final bookDetailsRepositoryProvider = Provider<BookDetailsRepository>((ref) {
  final datasource = ref.watch(bookDetailsDatasourceProvider);
  return BookDetailsRepositoryImpl(datasource);
});

class BookDetailsRepositoryImpl implements BookDetailsRepository {
  final BookDetailsDatasource _datasource;

  BookDetailsRepositoryImpl(this._datasource);

  @override
  Future<BookDetails> getBookDetails(Book book) {
    return _datasource.fetchBookDetails(book);
  }
}
