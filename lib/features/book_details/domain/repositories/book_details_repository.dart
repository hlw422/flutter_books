import 'package:flutter_open_lib/features/book_details/domain/entities/book_details.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

abstract class BookDetailsRepository {
  Future<BookDetails> getBookDetails(Book book);
}
