import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;

import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/core/errors/app_error.dart';
import 'package:flutter_open_lib/core/network/dio_client.dart';
import 'package:flutter_open_lib/features/book_details/domain/entities/book_details.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

final bookDetailsRepositoryProvider = Provider<BookDetailsRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return BookDetailsRepositoryImpl(dio);
});

abstract class BookDetailsRepository {
  Future<BookDetails> getBookDetails(Book book);
}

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

    return BookDetails.fromBook(
      book: book,
      description: (description == null || description.isEmpty)
          ? null
          : description,
      mirror: mirror,
    );
  }
}
