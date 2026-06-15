import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;

import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/core/errors/app_error.dart';
import 'package:flutter_open_lib/core/network/dio_client.dart';
import 'package:flutter_open_lib/features/book_details/domain/entities/book_details.dart';
import 'package:flutter_open_lib/features/book_details/domain/repositories/book_details_repository.dart';
import 'package:flutter_open_lib/features/book_search/data/models/book_model.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

final bookDetailsRepositoryProvider = Provider<BookDetailsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return BookDetailsRepositoryImpl(dio);
});

class BookDetailsRepositoryImpl implements BookDetailsRepository {
  final Dio _dio;

  BookDetailsRepositoryImpl(this._dio);

  @override
  Future<BookDetails> getBookDetails(Book book) async {
    try {
      final response = await DioClient.get(_dio, book.link);
      return _parseBookDetails(response.data.toString(), book);
    } on AppError {
      rethrow;
    } catch (e) {
      throw ParseError(
        message: 'Failed to parse book details',
        originalError: e,
      );
    }
  }

  BookDetails _parseBookDetails(String html, Book book) {
    final document = parse(html);
    final main = document.querySelector('div.main-inner');

    if (main == null) {
      return BookDetails.fromBook(book: book);
    }

    String? mirror;
    final slowDownloadLinks = main
        .querySelectorAll('ul.list-inside a[href*="/slow_download/"]');
    if (slowDownloadLinks.isNotEmpty &&
        slowDownloadLinks.first.attributes['href'] != null) {
      mirror =
          AppConstants.baseUrl + slowDownloadLinks.first.attributes['href']!;
    }

    dom.Element? descriptionElement;
    final descriptionLabel = main.querySelector(
      'div.js-md5-top-box-description div.text-xs.text-gray-500.uppercase',
    );

    if (descriptionLabel?.text.trim().toLowerCase() == 'description') {
      descriptionElement = descriptionLabel?.nextElementSibling;
    }
    final description = descriptionElement?.text.trim();

    final relatedBooks = _parseRelatedBooks(document);

    return BookDetails.fromBook(
      book: book,
      description: (description == null || description.isEmpty)
          ? null
          : description,
      mirror: mirror,
      relatedBooks: relatedBooks,
    );
  }

  List<Book> _parseRelatedBooks(dom.Document document) {
    final relatedBooks = <Book>[];

    final sections = document.querySelectorAll('h2');
    dom.Element? relatedSection;
    for (final section in sections) {
      if (section.text.trim().toLowerCase().contains('related')) {
        relatedSection = section;
        break;
      }
    }

    if (relatedSection == null) return relatedBooks;

    final parent = relatedSection.parent;
    if (parent == null) return relatedBooks;

    final bookLinks = parent.querySelectorAll('a[href*="/md5/"]');

    for (final link in bookLinks) {
      final href = link.attributes['href'];
      if (href == null || href.isEmpty) continue;

      final imgElement = link.querySelector('img');
      final title = imgElement?.attributes['alt'] ?? link.text.trim();
      if (title.isEmpty) continue;

      final fullLink = AppConstants.baseUrl + href;
      final md5 = href.split('/').last;
      final thumbnail = imgElement?.attributes['src'];

      relatedBooks.add(BookModel.fromHtml(
        title: title,
        link: fullLink,
        md5: md5,
        thumbnail: thumbnail,
      ));
    }

    return relatedBooks;
  }
}
