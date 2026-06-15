import 'package:flutter_open_lib/features/book_details/data/repositories/book_details_repository_impl.dart';
import 'package:flutter_open_lib/features/book_details/domain/entities/book_details.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

class GetBookDetails {
  final BookDetailsRepository _repository;

  GetBookDetails(this._repository);

  Future<BookDetails> call(Book book) {
    return _repository.getBookDetails(book);
  }
}
