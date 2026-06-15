import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' show LibrarySort;

abstract class LibraryRepository {
  Future<List<LibraryBook>> getAllBooks({LibrarySort sort});
  Future<List<LibraryBook>> searchBooks(String query, {LibrarySort sort});
  Future<void> insertBook(LibraryBook book);
  Future<void> deleteBook(LibraryBook book);
  Future<bool> bookExists(String id);
}
