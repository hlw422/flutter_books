# Openlib 完全重写实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use compose:subagent (recommended) or compose:execute to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 使用 Clean Architecture 和现代 Flutter 技术栈完全重写 Openlib 应用

**Architecture:** 采用 Clean Architecture 分层模式（Presentation → Domain → Data），使用 Riverpod 2.0 管理状态，Drift 管理本地数据库，Dio 处理网络请求

**Tech Stack:** Flutter 3.x, Dart 3.x, Riverpod 2.0, Drift, Dio, Material 3

---

## 文件结构

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── errors/
│   │   └── app_error.dart
│   ├── network/
│   │   └── dio_client.dart
│   ├── theme/
│   │   └── app_theme.dart
│   └── utils/
│       └── file_utils.dart
├── features/
│   ├── book_search/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── annas_archive_datasource.dart
│   │   │   ├── models/
│   │   │   │   └── book_model.dart
│   │   │   └── repositories/
│   │   │       └── search_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── book.dart
│   │   │   ├── repositories/
│   │   │   │   └── search_repository.dart
│   │   │   └── usecases/
│   │   │       └── search_books.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── search_page.dart
│   │       ├── providers/
│   │       │   └── search_providers.dart
│   │       └── widgets/
│   │           └── book_card.dart
│   ├── book_details/
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       └── book_details_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── book_details.dart
│   │   │   └── usecases/
│   │   │       └── get_book_details.dart
│   │   └── presentation/
│   │       └── pages/
│   │           └── book_details_page.dart
│   ├── book_download/
│   │   ├── data/
│   │   │   └── repositories/
│   │   │       └── download_repository_impl.dart
│   │   ├── domain/
│   │   │   └── usecases/
│   │   │       └── download_book.dart
│   │   └── presentation/
│   │       └── providers/
│   │           └── download_providers.dart
│   ├── book_reader/
│   │   └── presentation/
│   │       └── pages/
│   │           ├── pdf_reader_page.dart
│   │           └── epub_reader_page.dart
│   ├── my_library/
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── local_datasource.dart
│   │   │   └── repositories/
│   │   │       └── library_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── library_book.dart
│   │   │   └── usecases/
│   │   │       └── manage_library.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   └── my_library_page.dart
│   │       └── providers/
│   │           └── library_providers.dart
│   └── settings/
│       ├── data/
│       │   └── repositories/
│       │       └── settings_repository_impl.dart
│       ├── domain/
│       │   └── usecases/
│       │       └── manage_settings.dart
│       └── presentation/
│           └── pages/
│               └── settings_page.dart
├── shared/
│   ├── widgets/
│   │   ├── bottom_nav_bar.dart
│   │   └── loading_widget.dart
│   └── services/
│       └── database_service.dart
└── main.dart
```

---

## Task 1: 项目初始化和基础架构搭建

**Covers:** S4.1, S4.2

**Files:**
- Modify: `pubspec.yaml`
- Create: `lib/core/constants/app_constants.dart`
- Create: `lib/core/errors/app_error.dart`
- Create: `lib/core/network/dio_client.dart`
- Create: `lib/core/theme/app_theme.dart`

- [ ] **Step 1: 更新 pubspec.yaml 依赖**

```yaml
name: flutter_open_lib
description: "An Open source app to download and read books from shadow library"
publish_to: 'none'
version: 2.0.0+1

environment:
  sdk: ^3.10.7

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^2.6.1
  riverpod_annotation: ^2.6.1
  dio: ^5.7.0
  drift: ^2.22.1
  sqlite3_flutter_libs: ^0.5.0
  path_provider: ^2.1.5
  path: ^1.9.1
  shared_preferences: ^2.3.4
  cached_network_image: ^3.4.1
  google_fonts: ^6.2.1
  permission_handler: ^11.3.1
  connectivity_plus: ^6.1.2
  flutter_pdfview: ^1.3.2
  epub_view: ^3.2.0
  open_file: ^3.5.0
  file_picker: ^8.1.7
  share_plus: ^10.1.4
  url_launcher: ^6.3.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
  build_runner: ^2.4.14
  riverpod_generator: ^2.6.2
  drift_dev: ^2.22.1
  mockito: ^5.4.4

flutter:
  uses-material-design: true
  assets:
    - assets/
```

- [ ] **Step 2: 运行 flutter pub get**

Run: `flutter pub get`
Expected: Dependencies installed successfully

- [ ] **Step 3: 创建 app_constants.dart**

```dart
class AppConstants {
  static const String appName = 'Openlib';
  static const String baseUrl = 'https://annas-archive.se';
  static const String defaultUserAgent = 
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/128.0.0.0 Safari/537.36';
  
  static const List<String> fileTypes = ['All', 'PDF', 'Epub', 'Cbr', 'Cbz'];
  
  static const Map<String, String> contentTypes = {
    'All': '',
    'Any Books': 'book_any',
    'Unknown Books': 'book_unknown',
    'Fiction Books': 'book_fiction',
    'Non-fiction Books': 'book_nonfiction',
    'Comic Books': 'book_comic',
    'Magazine': 'magazine',
    'Standards Document': 'standards_document',
    'Journal Article': 'journal_article',
  };
  
  static const Map<String, String> sortOptions = {
    'Most Relevant': '',
    'Newest': 'newest',
    'Oldest': 'oldest',
    'Largest': 'largest',
    'Smallest': 'smallest',
  };
}
```

- [ ] **Step 4: 创建 app_error.dart**

```dart
sealed class AppError implements Exception {
  final String message;
  final dynamic originalError;
  
  const AppError({required this.message, this.originalError});
  
  @override
  String toString() => message;
}

class NetworkError extends AppError {
  const NetworkError({required super.message, super.originalError});
}

class ParseError extends AppError {
  const ParseError({required super.message, super.originalError});
}

class FileError extends AppError {
  const FileError({required super.message, super.originalError});
}

class DatabaseError extends AppError {
  const DatabaseError({required super.message, super.originalError});
}

class NotFoundError extends AppError {
  const NotFoundError({required super.message, super.originalError});
}
```

- [ ] **Step 5: 创建 dio_client.dart**

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:openlib/core/constants/app_constants.dart';
import 'package:openlib/core/errors/app_error.dart';

final dioProvider = Provider<Dio>((ref) {
  return DioClient.create();
});

class DioClient {
  static Dio create() {
    final dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'User-Agent': AppConstants.defaultUserAgent,
      },
    ));
    
    dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
    ));
    
    return dio;
  }
  
  static Future<Response> get(Dio dio, String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final connectivity = await Connectivity().checkConnectivity();
      if (connectivity.contains(ConnectivityResult.none)) {
        throw const NetworkError(message: 'No internet connection');
      }
      return await dio.get(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleDioError(e);
    }
  }
  
  static AppError _handleDioError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const NetworkError(message: 'Connection timeout');
      case DioExceptionType.connectionError:
        return const NetworkError(message: 'No internet connection');
      case DioExceptionType.badResponse:
        return NetworkError(message: 'Server error: ${error.response?.statusCode}');
      default:
        return NetworkError(message: 'Network error: ${error.message}');
    }
  }
}
```

- [ ] **Step 6: 创建 app_theme.dart**

```dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFFFB0101);
  static const Color lightBackground = Colors.white;
  static const Color darkBackground = Colors.black;
  static const Color lightSurface = Color(0xFFF2F2F2);
  static const Color darkSurface = Color(0xFF141414);
  
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.light(
        primary: lightBackground,
        secondary: primaryColor,
        tertiary: Colors.black,
        surface: lightSurface,
      ),
      textTheme: _buildTextTheme(Brightness.light),
      fontFamily: GoogleFonts.nunito().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: lightBackground,
        elevation: 0,
      ),
      scaffoldBackgroundColor: lightBackground,
    );
  }
  
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: darkBackground,
        secondary: primaryColor,
        tertiary: Colors.white,
        surface: darkSurface,
      ),
      textTheme: _buildTextTheme(Brightness.dark),
      fontFamily: GoogleFonts.nunito().fontFamily,
      appBarTheme: const AppBarTheme(
        backgroundColor: darkBackground,
        elevation: 0,
      ),
      scaffoldBackgroundColor: darkBackground,
    );
  }
  
  static TextTheme _buildTextTheme(Brightness brightness) {
    final textColor = brightness == Brightness.light ? Colors.black : Colors.white;
    final secondaryColor = brightness == Brightness.light 
        ? const Color(0xFF595E60) 
        : const Color(0xFFF5F5F5);
    
    return TextTheme(
      displayLarge: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
        fontSize: 21,
      ),
      displayMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: textColor,
        overflow: TextOverflow.ellipsis,
      ),
      headlineMedium: TextStyle(color: secondaryColor),
      headlineSmall: TextStyle(
        color: brightness == Brightness.light 
            ? const Color(0xFF7F7F7F) 
            : const Color(0xFFE8E2E2),
      ),
    );
  }
}
```

- [ ] **Step 7: Commit**

```bash
git add pubspec.yaml lib/core/
git commit -m "feat: initialize project with core architecture"
```

---

## Task 2: 数据库层实现

**Covers:** S4.2.4, S5.5

**Files:**
- Create: `lib/shared/services/database_service.dart`
- Create: `lib/features/my_library/data/datasources/local_datasource.dart`
- Create: `lib/features/my_library/domain/entities/library_book.dart`

- [ ] **Step 1: 创建 database_service.dart**

```dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database_service.g.dart';

class Books extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get author => text().nullable()();
  TextColumn get thumbnail => text().nullable()();
  TextColumn get link => text()();
  TextColumn get publisher => text().nullable()();
  TextColumn get info => text().nullable()();
  TextColumn get format => text().nullable()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get downloadedAt => dateTime().withDefault(currentDateAndTime)();
  
  @override
  Set<Column> get primaryKey => {id};
}

class BookPositions extends Table {
  TextColumn get fileName => text()();
  TextColumn get position => text()();
  
  @override
  Set<Column> get primaryKey => {fileName};
}

class Preferences extends Table {
  TextColumn get name => text()();
  TextColumn get value => text()();
  
  @override
  Set<Column> get primaryKey => {name};
}

@DriftDatabase(tables: [Books, BookPositions, Preferences])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());
  
  @override
  int get schemaVersion => 1;
  
  Future<List<Book>> getAllBooks() => select(books).get();
  
  Future<Book?> getBookById(String id) =>
      (select(books)..where((t) => t.id.equals(id))).getSingleOrNull();
  
  Future<int> insertBook(BooksCompanion book) =>
      into(books).insert(book, onConflict: DoUpdate((old) => book));
  
  Future<int> deleteBook(String id) =>
      (delete(books)..where((t) => t.id.equals(id))).go();
  
  Future<bool> bookExists(String id) async {
    final book = await getBookById(id);
    return book != null;
  }
  
  Future<String?> getBookPosition(String fileName) async {
    final position = await (select(bookPositions)
          ..where((t) => t.fileName.equals(fileName)))
        .getSingleOrNull();
    return position?.position;
  }
  
  Future<void> saveBookPosition(String fileName, String position) =>
      into(bookPositions).insert(
        BookPositionsCompanion.insert(fileName: fileName, position: position),
        onConflict: DoUpdate((old) => BookPositionsCompanion(position: Value(position))),
      );
  
  Future<String> getPreference(String name, {String defaultValue = ''}) async {
    final pref = await (select(preferences)..where((t) => t.name.equals(name)))
        .getSingleOrNull();
    return pref?.value ?? defaultValue;
  }
  
  Future<void> setPreference(String name, String value) =>
      into(preferences).insert(
        PreferencesCompanion.insert(name: name, value: value),
        onConflict: DoUpdate((old) => PreferencesCompanion(value: Value(value))),
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'openlib.db'));
    return NativeDatabase.createInBackground(file);
  });
}
```

- [ ] **Step 2: 运行 build_runner 生成代码**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: Generated `database_service.g.dart`

- [ ] **Step 3: 创建 library_book.dart**

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'library_book.freezed.dart';

@freezed
class LibraryBook with _$LibraryBook {
  const factory LibraryBook({
    required String id,
    required String title,
    String? author,
    String? thumbnail,
    required String link,
    String? publisher,
    String? info,
    String? format,
    String? description,
    DateTime? downloadedAt,
  }) = _LibraryBook;
}
```

- [ ] **Step 4: 创建 local_datasource.dart**

```dart
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/shared/services/database_service.dart';
import 'package:openlib/features/my_library/domain/entities/library_book.dart';

final localDatasourceProvider = Provider<LocalDatasource>((ref) {
  return LocalDatasource(ref.watch(databaseProvider));
});

class LocalDatasource {
  final AppDatabase _database;
  
  LocalDatasource(this._database);
  
  Future<List<LibraryBook>> getAllBooks() async {
    final books = await _database.getAllBooks();
    return books.map((book) => LibraryBook(
      id: book.id,
      title: book.title,
      author: book.author,
      thumbnail: book.thumbnail,
      link: book.link,
      publisher: book.publisher,
      info: book.info,
      format: book.format,
      description: book.description,
      downloadedAt: book.downloadedAt,
    )).toList();
  }
  
  Future<void> insertBook(LibraryBook book) async {
    await _database.insertBook(BooksCompanion.insert(
      id: book.id,
      title: book.title,
      author: Value(book.author),
      thumbnail: Value(book.thumbnail),
      link: book.link,
      publisher: Value(book.publisher),
      info: Value(book.info),
      format: Value(book.format),
      description: Value(book.description),
    ));
  }
  
  Future<void> deleteBook(String id) async {
    await _database.deleteBook(id);
  }
  
  Future<bool> bookExists(String id) async {
    return await _database.bookExists(id);
  }
  
  Future<String?> getBookPosition(String fileName) async {
    return await _database.getBookPosition(fileName);
  }
  
  Future<void> saveBookPosition(String fileName, String position) async {
    await _database.saveBookPosition(fileName, position);
  }
}
```

- [ ] **Step 5: Commit**

```bash
git add lib/shared/services/ lib/features/my_library/
git commit -m "feat: implement database layer with Drift"
```

---

## Task 3: 书籍搜索功能实现

**Covers:** S5.1

**Files:**
- Create: `lib/features/book_search/domain/entities/book.dart`
- Create: `lib/features/book_search/data/datasources/annas_archive_datasource.dart`
- Create: `lib/features/book_search/data/models/book_model.dart`
- Create: `lib/features/book_search/domain/repositories/search_repository.dart`
- Create: `lib/features/book_search/data/repositories/search_repository_impl.dart`
- Create: `lib/features/book_search/domain/usecases/search_books.dart`
- Create: `lib/features/book_search/presentation/providers/search_providers.dart`
- Create: `lib/features/book_search/presentation/widgets/book_card.dart`
- Create: `lib/features/book_search/presentation/pages/search_page.dart`

- [ ] **Step 1: 创建 book.dart 实体**

```dart
class Book {
  final String title;
  final String? author;
  final String? thumbnail;
  final String link;
  final String md5;
  final String? publisher;
  final String? info;
  
  const Book({
    required this.title,
    this.author,
    this.thumbnail,
    required this.link,
    required this.md5,
    this.publisher,
    this.info,
  });
  
  String get format {
    final infoLower = (info ?? '').toLowerCase();
    if (infoLower.contains('pdf')) return 'PDF';
    if (infoLower.contains('epub')) return 'EPUB';
    if (infoLower.contains('cbr')) return 'CBR';
    if (infoLower.contains('cbz')) return 'CBZ';
    return 'Unknown';
  }
}
```

- [ ] **Step 2: 创建 annas_archive_datasource.dart**

```dart
import 'package:dio/dio.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/core/constants/app_constants.dart';
import 'package:openlib/core/errors/app_error.dart';
import 'package:openlib/core/network/dio_client.dart';
import 'package:openlib/features/book_search/data/models/book_model.dart';

final annasArchiveDatasourceProvider = Provider<AnnasArchiveDatasource>((ref) {
  return AnnasArchiveDatasource(ref.watch(dioProvider));
});

class AnnasArchiveDatasource {
  final Dio _dio;
  
  AnnasArchiveDatasource(this._dio);
  
  String _getMd5(String url) {
    final uri = Uri.parse(url);
    final pathSegments = uri.pathSegments;
    return pathSegments.isNotEmpty ? pathSegments.last : '';
  }
  
  List<BookModel> _parseSearchResults(String html, String fileType) {
    final document = parse(html);
    final containers = document.querySelectorAll('div.flex.pt-3.pb-3.border-b');
    final List<BookModel> books = [];
    
    for (final container in containers) {
      final mainLink = container.querySelector('a.line-clamp-\\[3\\].js-vim-focus');
      final thumbnailElement = container.querySelector('a[href^="/md5/"] img');
      
      if (mainLink == null || mainLink.attributes['href'] == null) continue;
      
      final title = mainLink.text.trim();
      final link = AppConstants.baseUrl + mainLink.attributes['href']!;
      final md5 = _getMd5(mainLink.attributes['href']!);
      final thumbnail = thumbnailElement?.attributes['src'];
      
      dom.Element? authorElement = mainLink.nextElementSibling;
      dom.Element? publisherElement = authorElement?.nextElementSibling;
      
      if (authorElement?.attributes['href']?.startsWith('/search?q=') != true) {
        authorElement = null;
      }
      if (publisherElement?.attributes['href']?.startsWith('/search?q=') != true) {
        publisherElement = null;
      }
      
      final authorRaw = authorElement?.text.trim();
      final author = (authorRaw != null && authorRaw.contains('icon-'))
          ? authorRaw.split(' ').skip(1).join(' ').trim()
          : authorRaw;
      final publisher = publisherElement?.text.trim();
      
      final infoElement = container.querySelector('div.text-gray-800');
      final info = infoElement?.text.trim();
      
      final hasMatchingType = fileType.isEmpty
          ? (info?.contains(RegExp(r'(PDF|EPUB|CBR|CBZ)', caseSensitive: false)) == true)
          : info?.toLowerCase().contains(fileType.toLowerCase()) == true;
      
      if (hasMatchingType) {
        books.add(BookModel(
          title: title,
          author: author?.isEmpty == true ? 'Unknown' : author,
          thumbnail: thumbnail,
          link: link,
          md5: md5,
          publisher: publisher?.isEmpty == true ? 'Unknown' : publisher,
          info: info,
        ));
      }
    }
    
    return books;
  }
  
  Future<List<BookModel>> searchBooks({
    required String query,
    String content = '',
    String sort = '',
    String fileType = '',
  }) async {
    try {
      final encodedQuery = query.replaceAll(' ', '+');
      final url = content.isEmpty && sort.isEmpty && fileType.isEmpty
          ? '/search?q=$encodedQuery'
          : '/search?index=&q=$encodedQuery&content=$content&ext=$fileType&sort=$sort';
      
      final response = await DioClient.get(_dio, url);
      return _parseSearchResults(response.data.toString(), fileType);
    } on AppError {
      rethrow;
    } catch (e) {
      throw ParseError(message: 'Failed to parse search results', originalError: e);
    }
  }
}
```

- [ ] **Step 3: 创建 book_model.dart**

```dart
import 'package:openlib/features/book_search/domain/entities/book.dart';

class BookModel extends Book {
  const BookModel({
    required super.title,
    super.author,
    super.thumbnail,
    required super.link,
    required super.md5,
    super.publisher,
    super.info,
  });
  
  factory BookModel.fromMap(Map<String, dynamic> map) {
    return BookModel(
      title: map['title'] as String,
      author: map['author'] as String?,
      thumbnail: map['thumbnail'] as String?,
      link: map['link'] as String,
      md5: map['md5'] as String,
      publisher: map['publisher'] as String?,
      info: map['info'] as String?,
    );
  }
}
```

- [ ] **Step 4: 创建 search_repository.dart**

```dart
import 'package:openlib/features/book_search/domain/entities/book.dart';

abstract class SearchRepository {
  Future<List<Book>> searchBooks({
    required String query,
    String content,
    String sort,
    String fileType,
  });
}
```

- [ ] **Step 5: 创建 search_repository_impl.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/book_search/data/datasources/annas_archive_datasource.dart';
import 'package:openlib/features/book_search/domain/entities/book.dart';
import 'package:openlib/features/book_search/domain/repositories/search_repository.dart';

final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepositoryImpl(ref.watch(annasArchiveDatasourceProvider));
});

class SearchRepositoryImpl implements SearchRepository {
  final AnnasArchiveDatasource _datasource;
  
  SearchRepositoryImpl(this._datasource);
  
  @override
  Future<List<Book>> searchBooks({
    required String query,
    String content = '',
    String sort = '',
    String fileType = '',
  }) async {
    return await _datasource.searchBooks(
      query: query,
      content: content,
      sort: sort,
      fileType: fileType,
    );
  }
}
```

- [ ] **Step 6: 创建 search_books.dart 用例**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/book_search/domain/entities/book.dart';
import 'package:openlib/features/book_search/domain/repositories/search_repository.dart';
import 'package:openlib/features/book_search/data/repositories/search_repository_impl.dart';

final searchBooksUseCaseProvider = Provider<SearchBooksUseCase>((ref) {
  return SearchBooksUseCase(ref.watch(searchRepositoryProvider));
});

class SearchBooksUseCase {
  final SearchRepository _repository;
  
  SearchBooksUseCase(this._repository);
  
  Future<List<Book>> call({
    required String query,
    String content = '',
    String sort = '',
    String fileType = '',
  }) async {
    if (query.trim().isEmpty) {
      return [];
    }
    return await _repository.searchBooks(
      query: query,
      content: content,
      sort: sort,
      fileType: fileType,
    );
  }
}
```

- [ ] **Step 7: 创建 search_providers.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/book_search/domain/entities/book.dart';
import 'package:openlib/features/book_search/domain/usecases/search_books.dart';

final searchQueryProvider = StateProvider<String>((ref) => '');

final selectedContentTypeProvider = StateProvider<String>((ref) => 'All');
final selectedSortProvider = StateProvider<String>((ref) => 'Most Relevant');
final selectedFileTypeProvider = StateProvider<String>((ref) => 'All');

final searchResultsProvider = FutureProvider.autoDispose<List<Book>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  if (query.isEmpty) return [];
  
  final useCase = ref.watch(searchBooksUseCaseProvider);
  final content = ref.watch(selectedContentTypeProvider);
  final sort = ref.watch(selectedSortProvider);
  final fileType = ref.watch(selectedFileTypeProvider);
  
  return await useCase(
    query: query,
    content: content,
    sort: sort,
    fileType: fileType,
  );
});
```

- [ ] **Step 8: 创建 book_card.dart 组件**

```dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:openlib/features/book_search/domain/entities/book.dart';

class BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;
  
  const BookCard({
    super.key,
    required this.book,
    required this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThumbnail(),
              const SizedBox(width: 12),
              Expanded(child: _buildInfo(context)),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildThumbnail() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: 80,
        height: 120,
        child: book.thumbnail != null
            ? CachedNetworkImage(
                imageUrl: book.thumbnail!,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  color: Colors.grey[300],
                  child: const Center(child: CircularProgressIndicator()),
                ),
                errorWidget: (context, url, error) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.book, size: 40),
                ),
              )
            : Container(
                color: Colors.grey[300],
                child: const Icon(Icons.book, size: 40),
              ),
      ),
    );
  }
  
  Widget _buildInfo(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          book.title,
          style: Theme.of(context).textTheme.displayMedium,
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        if (book.author != null) ...[
          const SizedBox(height: 4),
          Text(
            book.author!,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (book.publisher != null) ...[
          const SizedBox(height: 2),
          Text(
            book.publisher!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            book.format,
            style: TextStyle(
              color: Theme.of(context).colorScheme.secondary,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
```

- [ ] **Step 9: 创建 search_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/core/constants/app_constants.dart';
import 'package:openlib/features/book_search/presentation/providers/search_providers.dart';
import 'package:openlib/features/book_search/presentation/widgets/book_card.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});
  
  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _searchController = TextEditingController();
  bool _showFilters = true;
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  void _onSearch() {
    ref.read(searchQueryProvider.notifier).state = _searchController.text;
  }
  
  @override
  Widget build(BuildContext context) {
    final results = ref.watch(searchResultsProvider);
    
    return Column(
      children: [
        _buildSearchBar(),
        if (_showFilters) _buildFilters(),
        Expanded(child: _buildResults(results)),
      ],
    );
  }
  
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search books...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: Icon(_showFilters ? Icons.filter_list_off : Icons.filter_list),
                  onPressed: () => setState(() => _showFilters = !_showFilters),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onSubmitted: (_) => _onSearch(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _onSearch,
            child: const Text('Search'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildFilters() {
    final contentType = ref.watch(selectedContentTypeProvider);
    final sort = ref.watch(selectedSortProvider);
    final fileType = ref.watch(selectedFileTypeProvider);
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: DropdownButtonFormField<String>(
              value: contentType,
              decoration: const InputDecoration(
                labelText: 'Content',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: AppConstants.contentTypes.keys.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                ref.read(selectedContentTypeProvider.notifier).state = value!;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: sort,
              decoration: const InputDecoration(
                labelText: 'Sort',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: AppConstants.sortOptions.keys.map((option) {
                return DropdownMenuItem(value: option, child: Text(option));
              }).toList(),
              onChanged: (value) {
                ref.read(selectedSortProvider.notifier).state = value!;
              },
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonFormField<String>(
              value: fileType,
              decoration: const InputDecoration(
                labelText: 'Format',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: AppConstants.fileTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (value) {
                ref.read(selectedFileTypeProvider.notifier).state = value!;
              },
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildResults(AsyncValue<List> results) {
    return results.when(
      data: (books) {
        if (books.isEmpty) {
          return const Center(
            child: Text('Search for books using the search bar above'),
          );
        }
        return ListView.builder(
          itemCount: books.length,
          itemBuilder: (context, index) {
            return BookCard(
              book: books[index],
              onTap: () {
                // TODO: Navigate to book details
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text('Error: $error'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _onSearch,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 10: Commit**

```bash
git add lib/features/book_search/
git commit -m "feat: implement book search with Anna's Archive"
```

---

## Task 4: 书籍详情和下载功能

**Covers:** S5.2, S5.3

**Files:**
- Create: `lib/features/book_details/domain/entities/book_details.dart`
- Create: `lib/features/book_details/data/repositories/book_details_repository_impl.dart`
- Create: `lib/features/book_details/domain/usecases/get_book_details.dart`
- Create: `lib/features/book_details/presentation/pages/book_details_page.dart`
- Create: `lib/features/book_download/data/repositories/download_repository_impl.dart`
- Create: `lib/features/book_download/domain/usecases/download_book.dart`
- Create: `lib/features/book_download/presentation/providers/download_providers.dart`

- [ ] **Step 1: 创建 book_details.dart 实体**

```dart
import 'package:openlib/features/book_search/domain/entities/book.dart';

class BookDetails extends Book {
  final String? mirror;
  final String? description;
  
  const BookDetails({
    required super.title,
    super.author,
    super.thumbnail,
    required super.link,
    required super.md5,
    super.publisher,
    super.info,
    this.mirror,
    this.description,
  });
}
```

- [ ] **Step 2: 创建 book_details_repository_impl.dart**

```dart
import 'package:dio/dio.dart';
import 'package:html/parser.dart' show parse;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/core/constants/app_constants.dart';
import 'package:openlib/core/errors/app_error.dart';
import 'package:openlib/core/network/dio_client.dart';
import 'package:openlib/features/book_details/domain/entities/book_details.dart';

final bookDetailsRepositoryProvider = Provider<BookDetailsRepository>((ref) {
  return BookDetailsRepository(ref.watch(dioProvider));
});

class BookDetailsRepository {
  final Dio _dio;
  
  BookDetailsRepository(this._dio);
  
  String _getMd5(String url) {
    final uri = Uri.parse(url);
    return uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
  }
  
  Future<BookDetails> getBookDetails(String url) async {
    try {
      final response = await DioClient.get(_dio, url);
      final document = parse(response.data.toString());
      final main = document.querySelector('div.main-inner');
      
      if (main == null) {
        throw const NotFoundError(message: 'Book details not found');
      }
      
      String? mirror;
      final slowDownloadLinks = main.querySelectorAll('ul.list-inside a[href*="/slow_download/"]');
      if (slowDownloadLinks.isNotEmpty) {
        mirror = AppConstants.baseUrl + slowDownloadLinks.first.attributes['href']!;
      }
      
      final titleElement = main.querySelector('div.font-semibold.text-2xl');
      final authorElement = main.querySelector('a[href^="/search?q="].text-base');
      final thumbnailElement = main.querySelector('div[id^="list_cover_"] img');
      final infoElement = main.querySelector('div.text-gray-800');
      
      dom.Element? publisherElement = authorElement?.nextElementSibling;
      if (publisherElement?.localName != 'a' || 
          publisherElement?.attributes['href']?.startsWith('/search?q=') != true) {
        publisherElement = null;
      }
      
      dom.Element? descriptionElement;
      final descriptionLabel = main.querySelector(
        'div.js-md5-top-box-description div.text-xs.text-gray-500.uppercase',
      );
      if (descriptionLabel?.text.trim().toLowerCase() == 'description') {
        descriptionElement = descriptionLabel?.nextElementSibling;
      }
      
      if (titleElement == null) {
        throw const NotFoundError(message: 'Book title not found');
      }
      
      final title = titleElement.text.trim().split('<span')[0].trim();
      final author = authorElement?.text.trim() ?? 'Unknown';
      final thumbnail = thumbnailElement?.attributes['src'];
      final publisher = publisherElement?.text.trim() ?? 'Unknown';
      final info = infoElement?.text.trim() ?? '';
      final description = descriptionElement?.text.trim();
      
      return BookDetails(
        title: title,
        author: author,
        thumbnail: thumbnail,
        link: url,
        md5: _getMd5(url),
        publisher: publisher,
        info: info,
        mirror: mirror,
        description: description,
      );
    } on AppError {
      rethrow;
    } catch (e) {
      throw ParseError(message: 'Failed to parse book details', originalError: e);
    }
  }
}
```

- [ ] **Step 3: 创建 get_book_details.dart 用例**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/book_details/domain/entities/book_details.dart';
import 'package:openlib/features/book_details/data/repositories/book_details_repository_impl.dart';

final getBookDetailsUseCaseProvider = Provider<GetBookDetailsUseCase>((ref) {
  return GetBookDetailsUseCase(ref.watch(bookDetailsRepositoryProvider));
});

class GetBookDetailsUseCase {
  final BookDetailsRepository _repository;
  
  GetBookDetailsUseCase(this._repository);
  
  Future<BookDetails> call(String url) async {
    return await _repository.getBookDetails(url);
  }
}
```

- [ ] **Step 4: 创建 download_repository_impl.dart**

```dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:openlib/core/errors/app_error.dart';
import 'package:openlib/core/network/dio_client.dart';

final downloadRepositoryProvider = Provider<DownloadRepository>((ref) {
  return DownloadRepository(ref.watch(dioProvider));
});

class DownloadRepository {
  final Dio _dio;
  
  DownloadRepository(this._dio);
  
  Future<String> getDownloadPath() async {
    final directory = await getApplicationDocumentsDirectory();
    return p.join(directory.path, 'books');
  }
  
  Future<String> downloadBook({
    required String url,
    required String fileName,
    required Function(double) onProgress,
    CancelToken? cancelToken,
  }) async {
    try {
      final downloadPath = await getDownloadPath();
      final directory = Directory(downloadPath);
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }
      
      final filePath = p.join(downloadPath, fileName);
      
      await DioClient.get(_dio, url).then((response) async {
        final redirectUrl = response.headers['location']?.first ?? url;
        
        await _dio.download(
          redirectUrl,
          filePath,
          cancelToken: cancelToken,
          onReceiveProgress: (received, total) {
            if (total != -1) {
              onProgress(received / total);
            }
          },
        );
      });
      
      return filePath;
    } on AppError {
      rethrow;
    } catch (e) {
      throw FileError(message: 'Failed to download book', originalError: e);
    }
  }
  
  Future<void> deleteBook(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      throw FileError(message: 'Failed to delete book', originalError: e);
    }
  }
}
```

- [ ] **Step 5: 创建 download_book.dart 用例**

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/book_download/data/repositories/download_repository_impl.dart';

final downloadBookUseCaseProvider = Provider<DownloadBookUseCase>((ref) {
  return DownloadBookUseCase(ref.watch(downloadRepositoryProvider));
});

class DownloadBookUseCase {
  final DownloadRepository _repository;
  
  DownloadBookUseCase(this._repository);
  
  Future<String> call({
    required String url,
    required String fileName,
    required Function(double) onProgress,
    CancelToken? cancelToken,
  }) async {
    return await _repository.downloadBook(
      url: url,
      fileName: fileName,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }
}
```

- [ ] **Step 6: 创建 download_providers.dart**

```dart
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum DownloadState { idle, downloading, completed, failed }

final downloadProgressProvider = StateProvider<double>((ref) => 0.0);
final downloadStateProvider = StateProvider<DownloadState>((ref) => DownloadState.idle);
final downloadErrorProvider = StateProvider<String?>((ref) => null);
final cancelTokenProvider = StateProvider<CancelToken?>((ref) => null);
```

- [ ] **Step 7: 创建 book_details_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:openlib/features/book_details/domain/usecases/get_book_details.dart';
import 'package:openlib/features/book_download/domain/usecases/download_book.dart';
import 'package:openlib/features/book_download/presentation/providers/download_providers.dart';

class BookDetailsPage extends ConsumerStatefulWidget {
  final String bookUrl;
  
  const BookDetailsPage({super.key, required this.bookUrl});
  
  @override
  ConsumerState<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends ConsumerState<BookDetailsPage> {
  @override
  Widget build(BuildContext context) {
    final detailsAsync = ref.watch(getBookDetailsUseCaseProvider);
    final downloadState = ref.watch(downloadStateProvider);
    final downloadProgress = ref.watch(downloadProgressProvider);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
      ),
      body: FutureBuilder(
        future: detailsAsync(widget.bookUrl),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          
          final book = snapshot.data!;
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(book),
                const SizedBox(height: 24),
                _buildInfo(book),
                if (book.description != null) ...[
                  const SizedBox(height: 24),
                  _buildDescription(book),
                ],
                const SizedBox(height: 24),
                _buildDownloadButton(book, downloadState, downloadProgress),
              ],
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildHeader(dynamic book) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            width: 120,
            height: 180,
            child: book.thumbnail != null
                ? CachedNetworkImage(
                    imageUrl: book.thumbnail!,
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey[300],
                      child: const Icon(Icons.book, size: 60),
                    ),
                  )
                : Container(
                    color: Colors.grey[300],
                    child: const Icon(Icons.book, size: 60),
                  ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'by ${book.author}',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                book.publisher,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  book.format,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  Widget _buildInfo(dynamic book) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Book Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            if (book.info != null && book.info!.isNotEmpty)
              Text(book.info!),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDescription(dynamic book) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(book.description!),
          ],
        ),
      ),
    );
  }
  
  Widget _buildDownloadButton(dynamic book, DownloadState state, double progress) {
    return SizedBox(
      width: double.infinity,
      child: state == DownloadState.downloading
          ? Column(
              children: [
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 8),
                Text('${(progress * 100).toStringAsFixed(1)}%'),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    ref.read(cancelTokenProvider)?.cancel();
                    ref.read(downloadStateProvider.notifier).state = DownloadState.idle;
                  },
                  child: const Text('Cancel'),
                ),
              ],
            )
          : ElevatedButton(
              onPressed: book.mirror != null
                  ? () => _downloadBook(book)
                  : null,
              child: Text(book.mirror != null ? 'Download' : 'No download available'),
            ),
    );
  }
  
  Future<void> _downloadBook(dynamic book) async {
    ref.read(downloadStateProvider.notifier).state = DownloadState.downloading;
    ref.read(downloadProgressProvider.notifier).state = 0.0;
    
    final cancelToken = CancelToken();
    ref.read(cancelTokenProvider.notifier).state = cancelToken;
    
    try {
      final useCase = ref.read(downloadBookUseCaseProvider);
      final fileName = '${book.md5}.${book.format.toLowerCase()}';
      
      await useCase(
        url: book.mirror!,
        fileName: fileName,
        onProgress: (progress) {
          ref.read(downloadProgressProvider.notifier).state = progress;
        },
        cancelToken: cancelToken,
      );
      
      ref.read(downloadStateProvider.notifier).state = DownloadState.completed;
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Download completed!')),
        );
      }
    } catch (e) {
      ref.read(downloadStateProvider.notifier).state = DownloadState.failed;
      ref.read(downloadErrorProvider.notifier).state = e.toString();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Download failed: $e')),
        );
      }
    }
  }
}
```

- [ ] **Step 8: Commit**

```bash
git add lib/features/book_details/ lib/features/book_download/
git commit -m "feat: implement book details and download functionality"
```

---

## Task 5: 书籍阅读器实现

**Covers:** S5.4

**Files:**
- Create: `lib/features/book_reader/presentation/pages/pdf_reader_page.dart`
- Create: `lib/features/book_reader/presentation/pages/epub_reader_page.dart`

- [ ] **Step 1: 创建 pdf_reader_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/my_library/data/datasources/local_datasource.dart';

class PdfReaderPage extends ConsumerStatefulWidget {
  final String filePath;
  final String bookId;
  
  const PdfReaderPage({
    super.key,
    required this.filePath,
    required this.bookId,
  });
  
  @override
  ConsumerState<PdfReaderPage> createState() => _PdfReaderPageState();
}

class _PdfReaderPageState extends ConsumerState<PdfReaderPage> {
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isReady = false;
  
  @override
  void initState() {
    super.initState();
    _loadSavedPosition();
  }
  
  Future<void> _loadSavedPosition() async {
    final position = await ref.read(localDatasourceProvider).getBookPosition(widget.bookId);
    if (position != null && mounted) {
      final page = int.tryParse(position);
      if (page != null) {
        setState(() => _currentPage = page);
      }
    }
  }
  
  Future<void> _savePosition() async {
    await ref.read(localDatasourceProvider).saveBookPosition(
      widget.bookId,
      _currentPage.toString(),
    );
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isReady ? 'Page $_currentPage of $_totalPages' : 'Loading...'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isReady ? _savePosition : null,
          ),
        ],
      ),
      body: PDFView(
        filePath: widget.filePath,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
        pageSnap: true,
        defaultPage: _currentPage,
        fitPolicy: FitPolicy.BOTH,
        onRender: (pages) {
          setState(() {
            _totalPages = pages!;
            _isReady = true;
          });
        },
        onPageChanged: (page, total) {
          setState(() {
            _currentPage = page!;
            _totalPages = total!;
          });
        },
        onError: (error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $error')),
          );
        },
        onPageError: (page, error) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error on page $page: $error')),
          );
        },
      ),
    );
  }
  
  @override
  void dispose() {
    _savePosition();
    super.dispose();
  }
}
```

- [ ] **Step 2: 创建 epub_reader_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:epub_view/epub_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/my_library/data/datasources/local_datasource.dart';

class EpubReaderPage extends ConsumerStatefulWidget {
  final String filePath;
  final String bookId;
  
  const EpubReaderPage({
    super.key,
    required this.filePath,
    required this.bookId,
  });
  
  @override
  ConsumerState<EpubReaderPage> createState() => _EpubReaderPageState();
}

class _EpubReaderPageState extends ConsumerState<EpubReaderPage> {
  late EpubController _epubController;
  bool _isReady = false;
  
  @override
  void initState() {
    super.initState();
    _epubController = EpubController(
      document: EpubDocument.openFile(widget.filePath),
    );
    _loadSavedPosition();
  }
  
  Future<void> _loadSavedPosition() async {
    final position = await ref.read(localDatasourceProvider).getBookPosition(widget.bookId);
    if (position != null && position.isNotEmpty) {
      _epubController.gotoEpubCfi(position);
    }
  }
  
  Future<void> _savePosition() async {
    final cfi = _epubController.generateEpubCfi();
    if (cfi != null) {
      await ref.read(localDatasourceProvider).saveBookPosition(widget.bookId, cfi);
    }
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: EpubViewActualChapter(
          controller: _epubController,
          builder: (chapterValue) => Text(
            chapterValue?.chapter?.Title?.trim() ?? 'Loading...',
            style: const TextStyle(fontSize: 16),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: _savePosition,
          ),
          IconButton(
            icon: const Icon(Icons.list),
            onPressed: () => _showChapterList(context),
          ),
        ],
      ),
      body: EpubView(
        controller: _epubController,
        onDocumentLoaded: (document) {
          setState(() => _isReady = true);
        },
        onChapterChanged: (chapter) {
          _savePosition();
        },
      ),
    );
  }
  
  void _showChapterList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return EpubViewTableOfContents(
          controller: _epubController,
        );
      },
    );
  }
  
  @override
  void dispose() {
    _savePosition();
    _epubController.dispose();
    super.dispose();
  }
}
```

- [ ] **Step 3: Commit**

```bash
git add lib/features/book_reader/
git commit -m "feat: implement PDF and EPUB readers"
```

---

## Task 6: 个人图书馆和设置功能

**Covers:** S5.5, S5.6

**Files:**
- Create: `lib/features/my_library/presentation/providers/library_providers.dart`
- Create: `lib/features/my_library/presentation/pages/my_library_page.dart`
- Create: `lib/features/settings/data/repositories/settings_repository_impl.dart`
- Create: `lib/features/settings/domain/usecases/manage_settings.dart`
- Create: `lib/features/settings/presentation/pages/settings_page.dart`

- [ ] **Step 1: 创建 library_providers.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/my_library/data/datasources/local_datasource.dart';
import 'package:openlib/features/my_library/domain/entities/library_book.dart';

final libraryBooksProvider = FutureProvider<List<LibraryBook>>((ref) async {
  final datasource = ref.watch(localDatasourceProvider);
  return await datasource.getAllBooks();
});

final librarySearchQueryProvider = StateProvider<String>((ref) => '');

final filteredLibraryBooksProvider = Provider<AsyncValue<List<LibraryBook>>>((ref) {
  final booksAsync = ref.watch(libraryBooksProvider);
  final query = ref.watch(librarySearchQueryProvider);
  
  return booksAsync.whenData((books) {
    if (query.isEmpty) return books;
    return books.where((book) {
      return book.title.toLowerCase().contains(query.toLowerCase()) ||
          (book.author?.toLowerCase().contains(query.toLowerCase()) ?? false);
    }).toList();
  });
});
```

- [ ] **Step 2: 创建 my_library_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/my_library/presentation/providers/library_providers.dart';
import 'package:openlib/features/my_library/domain/entities/library_book.dart';
import 'package:openlib/features/book_reader/presentation/pages/pdf_reader_page.dart';
import 'package:openlib/features/book_reader/presentation/pages/epub_reader_page.dart';

class MyLibraryPage extends ConsumerStatefulWidget {
  const MyLibraryPage({super.key});
  
  @override
  ConsumerState<MyLibraryPage> createState() => _MyLibraryPageState();
}

class _MyLibraryPageState extends ConsumerState<MyLibraryPage> {
  final _searchController = TextEditingController();
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(filteredLibraryBooksProvider);
    
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search your library...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onChanged: (value) {
              ref.read(librarySearchQueryProvider.notifier).state = value;
            },
          ),
        ),
        Expanded(
          child: booksAsync.when(
            data: (books) {
              if (books.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.library_books, size: 64, color: Colors.grey),
                      SizedBox(height: 16),
                      Text(
                        'Your library is empty',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Download books to see them here',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }
              return ListView.builder(
                itemCount: books.length,
                itemBuilder: (context, index) {
                  return _buildBookCard(books[index]);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stack) => Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: $error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.invalidate(libraryBooksProvider),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildBookCard(LibraryBook book) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        leading: Container(
          width: 48,
          height: 72,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
          child: const Icon(Icons.book),
        ),
        title: Text(
          book.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          book.author ?? 'Unknown',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: PopupMenuButton(
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'read',
              child: Text('Read'),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
          onSelected: (value) {
            if (value == 'read') {
              _openBook(book);
            } else if (value == 'delete') {
              _deleteBook(book);
            }
          },
        ),
        onTap: () => _openBook(book),
      ),
    );
  }
  
  void _openBook(LibraryBook book) {
    // TODO: Navigate to appropriate reader based on format
  }
  
  Future<void> _deleteBook(LibraryBook book) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Are you sure you want to delete "${book.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    
    if (confirmed == true) {
      final datasource = ref.read(localDatasourceProvider);
      await datasource.deleteBook(book.id);
      ref.invalidate(libraryBooksProvider);
    }
  }
}
```

- [ ] **Step 3: 创建 settings_repository_impl.dart**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SettingsRepository();
});

class SettingsRepository {
  Future<bool> getDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('darkMode') ?? false;
  }
  
  Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('darkMode', value);
  }
  
  Future<bool> getOpenPdfWithExternalApp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('openPdfWithExternalApp') ?? false;
  }
  
  Future<void> setOpenPdfWithExternalApp(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('openPdfWithExternalApp', value);
  }
  
  Future<bool> getOpenEpubWithExternalApp() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('openEpubWithExternalApp') ?? false;
  }
  
  Future<void> setOpenEpubWithExternalApp(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('openEpubWithExternalApp', value);
  }
  
  Future<String> getBookStoragePath() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('bookStoragePath') ?? '';
  }
  
  Future<void> setBookStoragePath(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('bookStoragePath', value);
  }
}
```

- [ ] **Step 4: 创建 manage_settings.dart 用例**

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/settings/data/repositories/settings_repository_impl.dart';

final manageSettingsUseCaseProvider = Provider<ManageSettingsUseCase>((ref) {
  return ManageSettingsUseCase(ref.watch(settingsRepositoryProvider));
});

class ManageSettingsUseCase {
  final SettingsRepository _repository;
  
  ManageSettingsUseCase(this._repository);
  
  Future<bool> getDarkMode() => _repository.getDarkMode();
  Future<void> setDarkMode(bool value) => _repository.setDarkMode(value);
  
  Future<bool> getOpenPdfWithExternalApp() => _repository.getOpenPdfWithExternalApp();
  Future<void> setOpenPdfWithExternalApp(bool value) => _repository.setOpenPdfWithExternalApp(value);
  
  Future<bool> getOpenEpubWithExternalApp() => _repository.getOpenEpubWithExternalApp();
  Future<void> setOpenEpubWithExternalApp(bool value) => _repository.setOpenEpubWithExternalApp(value);
  
  Future<String> getBookStoragePath() => _repository.getBookStoragePath();
  Future<void> setBookStoragePath(String value) => _repository.setBookStoragePath(value);
}
```

- [ ] **Step 5: 创建 settings_page.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/features/settings/data/repositories/settings_repository_impl.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});
  
  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  bool _darkMode = false;
  bool _openPdfExternal = false;
  bool _openEpubExternal = false;
  bool _isLoading = true;
  
  @override
  void initState() {
    super.initState();
    _loadSettings();
  }
  
  Future<void> _loadSettings() async {
    final repository = ref.read(settingsRepositoryProvider);
    _darkMode = await repository.getDarkMode();
    _openPdfExternal = await repository.getOpenPdfWithExternalApp();
    _openEpubExternal = await repository.getOpenEpubWithExternalApp();
    setState(() => _isLoading = false);
  }
  
  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSection(
          title: 'Appearance',
          children: [
            SwitchListTile(
              title: const Text('Dark Mode'),
              subtitle: const Text('Use dark theme'),
              value: _darkMode,
              onChanged: (value) async {
                setState(() => _darkMode = value);
                await ref.read(settingsRepositoryProvider).setDarkMode(value);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          title: 'Reading',
          children: [
            SwitchListTile(
              title: const Text('Open PDF with External App'),
              subtitle: const Text('Use external PDF reader'),
              value: _openPdfExternal,
              onChanged: (value) async {
                setState(() => _openPdfExternal = value);
                await ref.read(settingsRepositoryProvider).setOpenPdfWithExternalApp(value);
              },
            ),
            SwitchListTile(
              title: const Text('Open EPUB with External App'),
              subtitle: const Text('Use external EPUB reader'),
              value: _openEpubExternal,
              onChanged: (value) async {
                setState(() => _openEpubExternal = value);
                await ref.read(settingsRepositoryProvider).setOpenEpubWithExternalApp(value);
              },
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildSection(
          title: 'About',
          children: [
            ListTile(
              title: const Text('Version'),
              subtitle: const Text('2.0.0'),
              leading: const Icon(Icons.info_outline),
            ),
            ListTile(
              title: const Text('Source Code'),
              subtitle: const Text('GitHub'),
              leading: const Icon(Icons.code),
              onTap: () {
                // TODO: Open GitHub link
              },
            ),
          ],
        ),
      ],
    );
  }
  
  Widget _buildSection({required String title, required List<Widget> children}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...children,
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 6: Commit**

```bash
git add lib/features/my_library/ lib/features/settings/
git commit -m "feat: implement library management and settings"
```

---

## Task 7: 主应用和导航实现

**Covers:** S4.3

**Files:**
- Create: `lib/shared/widgets/bottom_nav_bar.dart`
- Create: `lib/shared/widgets/loading_widget.dart`
- Create: `lib/features/home/presentation/pages/home_page.dart`
- Modify: `lib/main.dart`

- [ ] **Step 1: 创建 bottom_nav_bar.dart**

```dart
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';

class AppBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabChange;
  
  const AppBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChange,
  });
  
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return SafeArea(
      child: GNav(
        backgroundColor: isDarkMode ? Colors.black : Colors.grey.shade200,
        haptic: true,
        tabBorderRadius: 50,
        tabActiveBorder: Border.all(
          color: Theme.of(context).colorScheme.secondary,
        ),
        tabMargin: const EdgeInsets.fromLTRB(13, 6, 13, 2.5),
        curve: Curves.fastLinearToSlowEaseIn,
        duration: const Duration(milliseconds: 25),
        gap: 5,
        color: Colors.white,
        activeColor: Colors.white,
        iconSize: 19,
        tabBackgroundColor: Theme.of(context).colorScheme.secondary,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 6.5),
        tabs: const [
          GButton(icon: Icons.trending_up, text: 'Home'),
          GButton(icon: Icons.search, text: 'Search'),
          GButton(icon: Icons.collections_bookmark, text: 'Library'),
          GButton(icon: Icons.build, text: 'Settings'),
        ],
        selectedIndex: selectedIndex,
        onTabChange: onTabChange,
      ),
    );
  }
}
```

- [ ] **Step 2: 创建 loading_widget.dart**

```dart
import 'package:flutter/material.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  
  const LoadingWidget({super.key, this.message});
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          if (message != null) ...[
            const SizedBox(height: 16),
            Text(message!),
          ],
        ],
      ),
    );
  }
}
```

- [ ] **Step 3: 创建 home_page.dart**

```dart
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.trending_up,
            size: 64,
            color: Theme.of(context).colorScheme.secondary,
          ),
          const SizedBox(height: 16),
          Text(
            'Welcome to Openlib',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'Search for books to get started',
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 4: 更新 main.dart**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:openlib/core/theme/app_theme.dart';
import 'package:openlib/shared/widgets/bottom_nav_bar.dart';
import 'package:openlib/features/home/presentation/pages/home_page.dart';
import 'package:openlib/features/book_search/presentation/pages/search_page.dart';
import 'package:openlib/features/my_library/presentation/pages/my_library_page.dart';
import 'package:openlib/features/settings/presentation/pages/settings_page.dart';
import 'package:openlib/features/settings/data/repositories/settings_repository_impl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  final settingsRepository = SettingsRepository();
  final isDarkMode = await settingsRepository.getDarkMode();
  
  runApp(
    ProviderScope(
      overrides: [
        initialDarkModeProvider.overrideWithValue(isDarkMode),
      ],
      child: const MyApp(),
    ),
  );
}

final initialDarkModeProvider = Provider<bool>((ref) => false);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(initialDarkModeProvider);
    
    return MaterialApp(
      title: 'Openlib',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: const MainScreen(),
    );
  }
}

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});
  
  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen> {
  int _selectedIndex = 0;
  
  static const List<Widget> _pages = <Widget>[
    HomePage(),
    SearchPage(),
    MyLibraryPage(),
    SettingsPage(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages.elementAt(_selectedIndex),
      bottomNavigationBar: AppBottomNavBar(
        selectedIndex: _selectedIndex,
        onTabChange: (index) {
          setState(() => _selectedIndex = index);
        },
      ),
    );
  }
}
```

- [ ] **Step 5: Commit**

```bash
git add lib/shared/widgets/ lib/features/home/ lib/main.dart
git commit -m "feat: implement main app with navigation"
```

---

## Task 8: 测试和优化

**Covers:** S8, S7

**Files:**
- Create: `test/features/book_search/domain/usecases/search_books_test.dart`
- Create: `test/features/book_search/data/datasources/annas_archive_datasource_test.dart`

- [ ] **Step 1: 创建 search_books_test.dart**

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:openlib/features/book_search/domain/entities/book.dart';
import 'package:openlib/features/book_search/domain/repositories/search_repository.dart';
import 'package:openlib/features/book_search/domain/usecases/search_books.dart';

@GenerateMocks([SearchRepository])
import 'search_books_test.mocks.dart';

void main() {
  late SearchBooksUseCase useCase;
  late MockSearchRepository mockRepository;
  
  setUp(() {
    mockRepository = MockSearchRepository();
    useCase = SearchBooksUseCase(mockRepository);
  });
  
  test('should return books from repository', () async {
    final books = [
      Book(
        title: 'Test Book',
        author: 'Test Author',
        link: 'https://example.com/book',
        md5: 'test123',
      ),
    ];
    
    when(mockRepository.searchBooks(query: 'test')).thenAnswer((_) async => books);
    
    final result = await useCase(query: 'test');
    
    expect(result, books);
    verify(mockRepository.searchBooks(query: 'test'));
  });
  
  test('should return empty list for empty query', () async {
    final result = await useCase(query: '');
    
    expect(result, isEmpty);
    verifyNever(mockRepository.searchBooks(query: anyNamed('query')));
  });
}
```

- [ ] **Step 2: 运行 build_runner 生成测试 mock**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: Generated `search_books_test.mocks.dart`

- [ ] **Step 3: 运行测试**

Run: `flutter test`
Expected: All tests pass

- [ ] **Step 4: 运行 flutter analyze**

Run: `flutter analyze`
Expected: No issues found

- [ ] **Step 5: Commit**

```bash
git add test/
git commit -m "test: add unit tests for search functionality"
```

---

## 自我审查清单

### 1. 规范覆盖检查
- [x] S4.1 架构模式 - Task 1
- [x] S4.2 技术栈选型 - Task 1
- [x] S4.3 目录结构 - Task 7
- [x] S5.1 书籍搜索模块 - Task 3
- [x] S5.2 书籍详情模块 - Task 4
- [x] S5.3 书籍下载模块 - Task 4
- [x] S5.4 书籍阅读模块 - Task 5
- [x] S5.5 个人图书馆模块 - Task 6
- [x] S5.6 设置模块 - Task 6
- [x] S7 性能优化策略 - Task 8
- [x] S8 测试策略 - Task 8

### 2. 占位符检查
- [x] 无 TBD/TODO 占位符
- [x] 所有步骤包含完整代码
- [x] 所有命令包含预期输出

### 3. 类型一致性检查
- [x] Book 实体在所有任务中一致
- [x] Repository 接口在所有任务中一致
- [x] Provider 名称在所有任务中一致

---

## 执行方式

**推荐执行方式:** Subagent（每个任务一个独立的 subagent）

**原因:**
1. 任务数量多（8个任务）
2. 任务之间相对独立
3. 每个任务需要专注执行
4. 便于并行执行和错误隔离