import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'database_service.g.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

class LibraryBooks extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get thumbnail => text().nullable()();
  TextColumn get link => text()();
  TextColumn get publisher => text().nullable()();
  TextColumn get info => text().nullable()();
  TextColumn get format => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get addedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class BookPositions extends Table {
  TextColumn get fileName => text()();
  TextColumn get position => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {fileName};
}

@DriftDatabase(tables: [LibraryBooks, BookPositions])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.deleteTable('book_positions');
            await m.createTable(bookPositions);
          }
        },
      );

  Future<List<LibraryBook>> getAllBooks({
    LibrarySort sort = LibrarySort.dateAddedDesc,
  }) {
    final query = select(libraryBooks);
    _applySort(query, sort);
    return query.get();
  }

  Stream<List<LibraryBook>> watchAllBooks({
    LibrarySort sort = LibrarySort.dateAddedDesc,
  }) {
    final query = select(libraryBooks);
    _applySort(query, sort);
    return query.watch();
  }

  Future<LibraryBook?> getBookById(String id) {
    return (select(libraryBooks)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  Future<int> insertBook(LibraryBooksCompanion entry) {
    return into(libraryBooks).insert(
      entry,
      onConflict: DoUpdate((old) => entry),
    );
  }

  Future<int> deleteBook(String id) {
    return (delete(libraryBooks)..where((t) => t.id.equals(id))).go();
  }

  Future<bool> bookExists(String id) async {
    final book = await getBookById(id);
    return book != null;
  }

  Future<List<LibraryBook>> searchBooks(
    String query, {
    LibrarySort sort = LibrarySort.dateAddedDesc,
  }) {
    final searchQuery = select(libraryBooks)
      ..where(
        (t) =>
            t.title.like('%$query%') |
            t.author.like('%$query%') |
            t.description.like('%$query%'),
      );
    _applySort(searchQuery, sort);
    return searchQuery.get();
  }

  Future<String?> getBookPosition(String fileName) async {
    final row = await (select(bookPositions)
          ..where((t) => t.fileName.equals(fileName)))
        .getSingleOrNull();
    return row?.position;
  }

  Future<void> saveBookPosition(String fileName, String position) async {
    await into(bookPositions).insert(
      BookPositionsCompanion.insert(
        fileName: fileName,
        position: Value(position),
      ),
      onConflict: DoUpdate((old) => BookPositionsCompanion(
        position: Value(position),
      )),
    );
  }

  void _applySort(
    SimpleSelectStatement<LibraryBooks, LibraryBook> query,
    LibrarySort sort,
  ) {
    switch (sort) {
      case LibrarySort.dateAddedDesc:
        query.orderBy([(t) => OrderingTerm.desc(t.addedAt)]);
      case LibrarySort.dateAddedAsc:
        query.orderBy([(t) => OrderingTerm.asc(t.addedAt)]);
      case LibrarySort.titleAsc:
        query.orderBy([(t) => OrderingTerm.asc(t.title)]);
      case LibrarySort.titleDesc:
        query.orderBy([(t) => OrderingTerm.desc(t.title)]);
      case LibrarySort.authorAsc:
        query.orderBy([
          (t) => OrderingTerm.asc(t.author),
          (t) => OrderingTerm.asc(t.title),
        ]);
    }
  }
}

enum LibrarySort {
  dateAddedDesc,
  dateAddedAsc,
  titleAsc,
  titleDesc,
  authorAsc,
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'openlib.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
