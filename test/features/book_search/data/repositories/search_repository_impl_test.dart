import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:flutter_open_lib/features/book_search/data/datasources/annas_archive_datasource.dart';
import 'package:flutter_open_lib/features/book_search/data/models/book_model.dart';
import 'package:flutter_open_lib/features/book_search/data/repositories/search_repository_impl.dart';

import 'search_repository_impl_test.mocks.dart';

@GenerateMocks([AnnasArchiveDatasource])
void main() {
  late SearchRepositoryImpl repository;
  late MockAnnasArchiveDatasource mockDatasource;

  setUp(() {
    mockDatasource = MockAnnasArchiveDatasource();
    repository = SearchRepositoryImpl(mockDatasource);
  });

  const tBookModels = [
    BookModel(
      id: 'abc123',
      title: 'Test Book',
      author: 'Author',
      link: 'https://annas-archive.se/md5/abc123',
      info: 'PDF, 2.3 MB',
    ),
    BookModel(
      id: 'def456',
      title: 'Another Book',
      author: 'Author2',
      link: 'https://annas-archive.se/md5/def456',
      info: 'EPUB, 1.0 MB',
    ),
  ];

  group('SearchRepositoryImpl', () {
    test('delegates searchBooks to datasource with correct parameters', () async {
      when(mockDatasource.searchBooks(
        query: 'flutter',
        contentType: 'book_any',
        fileType: 'PDF',
        sort: 'newest',
      )).thenAnswer((_) async => tBookModels);

      final result = await repository.searchBooks(
        query: 'flutter',
        contentType: 'book_any',
        fileType: 'PDF',
        sort: 'newest',
      );

      expect(result, equals(tBookModels));
      verify(mockDatasource.searchBooks(
        query: 'flutter',
        contentType: 'book_any',
        fileType: 'PDF',
        sort: 'newest',
      ));
      verifyNoMoreInteractions(mockDatasource);
    });

    test('uses default empty strings for optional parameters', () async {
      when(mockDatasource.searchBooks(
        query: 'dart',
        contentType: '',
        fileType: '',
        sort: '',
      )).thenAnswer((_) async => tBookModels);

      await repository.searchBooks(query: 'dart');

      verify(mockDatasource.searchBooks(
        query: 'dart',
        contentType: '',
        fileType: '',
        sort: '',
      ));
    });

    test('returns empty list when datasource returns empty', () async {
      when(mockDatasource.searchBooks(
        query: 'nonexistent',
        contentType: '',
        fileType: '',
        sort: '',
      )).thenAnswer((_) async => []);

      final result = await repository.searchBooks(query: 'nonexistent');

      expect(result, isEmpty);
    });

    test('propagates datasource exceptions', () async {
      when(mockDatasource.searchBooks(
        query: 'test',
        contentType: '',
        fileType: '',
        sort: '',
      )).thenThrow(Exception('Network error'));

      expect(
        () => repository.searchBooks(query: 'test'),
        throwsException,
      );
    });

    test('returns books as Book entities', () async {
      when(mockDatasource.searchBooks(
        query: 'test',
        contentType: '',
        fileType: '',
        sort: '',
      )).thenAnswer((_) async => tBookModels);

      final result = await repository.searchBooks(query: 'test');

      expect(result, hasLength(2));
      expect(result[0].id, equals('abc123'));
      expect(result[0].title, equals('Test Book'));
      expect(result[1].id, equals('def456'));
      expect(result[1].title, equals('Another Book'));
    });
  });
}
