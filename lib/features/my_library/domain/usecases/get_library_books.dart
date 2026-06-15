import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/features/my_library/domain/repositories/library_repository.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' show LibrarySort;

class GetLibraryBooks {
  final LibraryRepository _repository;

  GetLibraryBooks(this._repository);

  Future<List<LibraryBook>> call({String query = '', LibrarySort sort = LibrarySort.dateAddedDesc}) {
    if (query.trim().isNotEmpty) {
      return _repository.searchBooks(query, sort: sort);
    }
    return _repository.getAllBooks(sort: sort);
  }
}
