import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';
import 'package:flutter_open_lib/features/book_search/domain/repositories/search_repository.dart';
import 'package:flutter_open_lib/features/book_search/domain/usecases/search_books.dart';

import 'search_books_test.mocks.dart';

@GenerateMocks([SearchRepository])
void main() {
  late SearchBooks useCase;
  late MockSearchRepository mockRepository;

  setUp(() {
    mockRepository = MockSearchRepository();
    useCase = SearchBooks(mockRepository);
  });

  const tBooks = [
    Book(
      id: 'abc123',
      title: 'Test Book',
      author: 'Author',
      link: 'https://example.com/md5/abc123',
      info: 'PDF, 2.3 MB',
    ),
  ];

  group('SearchBooks', () {
    test('returns empty list when query is empty', () async {
      final result = await useCase.call(query: '');
      expect(result, isEmpty);
      verifyZeroInteractions(mockRepository);
    });

    test('returns empty list when query is whitespace only', () async {
      final result = await useCase.call(query: '   ');
      expect(result, isEmpty);
      verifyZeroInteractions(mockRepository);
    });

    test('delegates to repository with correct parameters', () async {
      when(mockRepository.searchBooks(
        query: 'flutter',
        contentType: 'book_any',
        fileType: 'PDF',
        sort: 'newest',
      )).thenAnswer((_) async => tBooks);

      final result = await useCase.call(
        query: 'flutter',
        contentType: 'book_any',
        fileType: 'PDF',
        sort: 'newest',
      );

      expect(result, tBooks);
      verify(mockRepository.searchBooks(
        query: 'flutter',
        contentType: 'book_any',
        fileType: 'PDF',
        sort: 'newest',
      ));
      verifyNoMoreInteractions(mockRepository);
    });

    test('uses default empty strings for optional parameters', () async {
      when(mockRepository.searchBooks(
        query: 'dart',
        contentType: '',
        fileType: '',
        sort: '',
      )).thenAnswer((_) async => tBooks);

      await useCase.call(query: 'dart');

      verify(mockRepository.searchBooks(
        query: 'dart',
        contentType: '',
        fileType: '',
        sort: '',
      ));
    });

    test('propagates repository exceptions', () async {
      when(mockRepository.searchBooks(
        query: 'test',
        contentType: '',
        fileType: '',
        sort: '',
      )).thenThrow(Exception('Network error'));

      expect(() => useCase.call(query: 'test'), throwsException);
    });
  });
}
