import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_download/domain/repositories/download_repository.dart';
import 'package:flutter_open_lib/features/book_download/data/repositories/download_repository_impl.dart';
import 'package:flutter_open_lib/features/my_library/data/datasources/local_datasource.dart';
import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/features/my_library/domain/repositories/library_repository.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' show LibrarySort;

final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  final datasource = ref.watch(localDatasourceProvider);
  final downloadRepository = ref.watch(downloadRepositoryProvider);
  return LibraryRepositoryImpl(datasource, downloadRepository);
});

class LibraryRepositoryImpl implements LibraryRepository {
  final LocalDatasource _datasource;
  final DownloadRepository _downloadRepository;

  LibraryRepositoryImpl(this._datasource, this._downloadRepository);

  @override
  Future<List<LibraryBook>> getAllBooks({LibrarySort sort = LibrarySort.dateAddedDesc}) {
    return _datasource.getAllBooks(sort: sort);
  }

  @override
  Future<List<LibraryBook>> searchBooks(String query, {LibrarySort sort = LibrarySort.dateAddedDesc}) {
    return _datasource.searchBooks(query, sort: sort);
  }

  @override
  Future<void> insertBook(LibraryBook book) {
    return _datasource.insertBook(book);
  }

  @override
  Future<void> deleteBook(LibraryBook book) async {
    if (book.format != null && book.format!.isNotEmpty) {
      await _downloadRepository.deleteBook(book.id, book.format!.toLowerCase());
    }
    await _datasource.deleteBook(book.id);
  }

  @override
  Future<bool> bookExists(String id) {
    return _datasource.bookExists(id);
  }
}
