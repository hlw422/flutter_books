import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' as db;

final localDatasourceProvider = Provider<LocalDatasource>((ref) {
  final database = ref.watch(db.databaseProvider);
  return LocalDatasource(database);
});

class LocalDatasource {
  final db.AppDatabase _db;

  LocalDatasource(this._db);

  Future<List<LibraryBook>> getAllBooks({
    db.LibrarySort sort = db.LibrarySort.dateAddedDesc,
  }) async {
    final rows = await _db.getAllBooks(sort: sort);
    return rows.map(_toEntity).toList();
  }

  Stream<List<LibraryBook>> watchAllBooks({
    db.LibrarySort sort = db.LibrarySort.dateAddedDesc,
  }) {
    return _db.watchAllBooks(sort: sort).map(
          (rows) => rows.map(_toEntity).toList(),
        );
  }

  Future<LibraryBook?> getBookById(String id) async {
    final row = await _db.getBookById(id);
    return row != null ? _toEntity(row) : null;
  }

  Future<void> insertBook(LibraryBook book) async {
    await _db.insertBook(
      db.LibraryBooksCompanion.insert(
        id: book.id,
        title: book.title,
        author: Value(book.author),
        thumbnail: Value(book.thumbnail),
        link: book.link,
        publisher: Value(book.publisher),
        info: Value(book.info),
        format: Value(book.format),
        description: Value(book.description),
        addedAt: Value(book.addedAt),
      ),
    );
  }

  Future<void> deleteBook(String id) async {
    await _db.deleteBook(id);
  }

  Future<bool> bookExists(String id) {
    return _db.bookExists(id);
  }

  Future<String?> getBookPosition(String fileName) {
    return _db.getBookPosition(fileName);
  }

  Future<void> saveBookPosition(String fileName, String position) {
    return _db.saveBookPosition(fileName, position);
  }

  Future<List<LibraryBook>> searchBooks(
    String query, {
    db.LibrarySort sort = db.LibrarySort.dateAddedDesc,
  }) async {
    final rows = await _db.searchBooks(query, sort: sort);
    return rows.map(_toEntity).toList();
  }

  LibraryBook _toEntity(db.LibraryBook row) {
    return LibraryBook(
      id: row.id,
      title: row.title,
      author: row.author,
      thumbnail: row.thumbnail,
      link: row.link,
      publisher: row.publisher,
      info: row.info,
      format: row.format,
      description: row.description,
      addedAt: row.addedAt,
    );
  }
}
