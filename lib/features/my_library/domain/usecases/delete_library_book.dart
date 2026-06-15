import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/features/my_library/domain/repositories/library_repository.dart';

class DeleteLibraryBook {
  final LibraryRepository _repository;

  DeleteLibraryBook(this._repository);

  Future<void> call(LibraryBook book) {
    return _repository.deleteBook(book);
  }
}
