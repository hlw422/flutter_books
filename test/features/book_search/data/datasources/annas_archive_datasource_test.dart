import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';

import 'package:flutter_open_lib/features/book_search/data/datasources/annas_archive_datasource.dart';

import 'annas_archive_datasource_test.mocks.dart';

@GenerateMocks([Dio])
void main() {
  late AnnasArchiveDatasource datasource;
  late MockDio mockDio;

  setUp(() {
    mockDio = MockDio();
    datasource = AnnasArchiveDatasource(mockDio);
  });

  group('parseSearchResults', () {
    test('parses a single book from HTML', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/abc123">Test Book Title</a>
          <a href="/search?q=Author+Name">Author Name</a>
          <a href="/search?q=Test+Publisher">Test Publisher</a>
          <div class="text-gray-800">PDF, 2.3 MB</div>
          <a href="/md5/abc123"><img src="https://example.com/thumb.jpg" /></a>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(1));
      expect(result[0].title, equals('Test Book Title'));
      expect(result[0].id, equals('abc123'));
      expect(result[0].link, equals('https://annas-archive.se/md5/abc123'));
      expect(result[0].author, equals('Author Name'));
      expect(result[0].publisher, equals('Test Publisher'));
      expect(result[0].info, equals('PDF, 2.3 MB'));
      expect(result[0].thumbnail, equals('https://example.com/thumb.jpg'));
    });

    test('parses multiple books from HTML', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/abc123">Book One</a>
          <a href="/search?q=Author1">Author1</a>
          <div class="text-gray-800">PDF, 1.5 MB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/def456">Book Two</a>
          <a href="/search?q=Author2">Author2</a>
          <div class="text-gray-800">EPUB, 800 KB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(2));
      expect(result[0].title, equals('Book One'));
      expect(result[0].id, equals('abc123'));
      expect(result[1].title, equals('Book Two'));
      expect(result[1].id, equals('def456'));
    });

    test('returns empty list when no results found', () {
      const html = '<html><body><div>No results</div></body></html>';

      final result = datasource.parseSearchResults(html, '');

      expect(result, isEmpty);
    });

    test('filters books by file type PDF', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/pdf123">PDF Book</a>
          <a href="/search?q=Author">Author</a>
          <div class="text-gray-800">PDF, 1.5 MB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/epub456">Epub Book</a>
          <a href="/search?q=Author2">Author2</a>
          <div class="text-gray-800">EPUB, 800 KB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, 'PDF');

      expect(result, hasLength(1));
      expect(result[0].title, equals('PDF Book'));
      expect(result[0].id, equals('pdf123'));
    });

    test('filters books by file type EPUB', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/pdf123">PDF Book</a>
          <a href="/search?q=Author">Author</a>
          <div class="text-gray-800">PDF, 1.5 MB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/epub456">Epub Book</a>
          <a href="/search?q=Author2">Author2</a>
          <div class="text-gray-800">EPUB, 800 KB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, 'EPUB');

      expect(result, hasLength(1));
      expect(result[0].title, equals('Epub Book'));
      expect(result[0].id, equals('epub456'));
    });

    test('sets author to unknown when missing', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/abc123">Book Without Author</a>
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(1));
      expect(result[0].author, equals('unknown'));
    });

    test('sets publisher to unknown when missing', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/abc123">Book Without Publisher</a>
          <a href="/search?q=Author">Author</a>
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(1));
      expect(result[0].publisher, equals('unknown'));
    });

    test('handles missing thumbnail gracefully', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/abc123">Book No Thumb</a>
          <a href="/search?q=Author">Author</a>
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(1));
      expect(result[0].thumbnail, isNull);
    });

    test('skips entries without main link', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/valid123">Valid Book</a>
          <a href="/search?q=Author">Author</a>
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(1));
      expect(result[0].title, equals('Valid Book'));
    });

    test('includes all supported formats when no filter applied', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/pdf1">PDF Book</a>
          <a href="/search?q=A1">A1</a>
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/epub1">EPUB Book</a>
          <a href="/search?q=A2">A2</a>
          <div class="text-gray-800">EPUB, 500 KB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/cbr1">CBR Book</a>
          <a href="/search?q=A3">A3</a>
          <div class="text-gray-800">CBR, 2.0 MB</div>
        </div>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/other1">Other Format</a>
          <a href="/search?q=A4">A4</a>
          <div class="text-gray-800">ZIP, 3.0 MB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(3));
      expect(result[0].title, equals('PDF Book'));
      expect(result[1].title, equals('EPUB Book'));
      expect(result[2].title, equals('CBR Book'));
    });

    test('extracts MD5 hash correctly from href', () {
      final html = '''
      <html><body>
        <div class="flex pt-3 pb-3 border-b">
          <a class="line-clamp-[3] js-vim-focus" href="/md5/abcdef1234567890">Book</a>
          <a href="/search?q=Author">Author</a>
          <div class="text-gray-800">PDF, 1.0 MB</div>
        </div>
      </body></html>
      ''';

      final result = datasource.parseSearchResults(html, '');

      expect(result, hasLength(1));
      expect(result[0].id, equals('abcdef1234567890'));
      expect(result[0].link, equals('https://annas-archive.se/md5/abcdef1234567890'));
    });
  });
}
