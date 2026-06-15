import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:html/parser.dart' show parse;
import 'package:html/dom.dart' as dom;

import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/core/errors/app_error.dart';
import 'package:flutter_open_lib/core/network/dio_client.dart';
import 'package:flutter_open_lib/features/book_search/data/models/book_model.dart';

final annasArchiveDatasourceProvider = Provider<AnnasArchiveDatasource>((ref) {
  final dio = ref.watch(dioProvider);
  return AnnasArchiveDatasource(dio);
});

class AnnasArchiveDatasource {
  final Dio _dio;

  AnnasArchiveDatasource(this._dio);

  String _getMd5(String url) {
    final uri = Uri.parse(url);
    final pathSegments = uri.pathSegments;
    return pathSegments.isNotEmpty ? pathSegments.last : '';
  }

  String _buildUrl({
    required String query,
    String contentType = '',
    String fileType = '',
    String sort = '',
  }) {
    final encodedQuery = Uri.encodeQueryComponent(query);
    return '${AppConstants.baseUrl}/search?index=&q=$encodedQuery&content=$contentType&ext=$fileType&sort=$sort';
  }

  Future<List<BookModel>> searchBooks({
    required String query,
    String contentType = '',
    String fileType = '',
    String sort = '',
  }) async {
    try {
      final url = _buildUrl(
        query: query,
        contentType: contentType,
        fileType: fileType,
        sort: sort,
      );

      final response = await DioClient.get(_dio, url);
      return parseSearchResults(response.data.toString(), fileType);
    } on AppError {
      rethrow;
    } catch (e) {
      throw ParseError(
        message: 'Failed to parse search results',
        originalError: e,
      );
    }
  }

  @visibleForTesting
  List<BookModel> parseSearchResults(String html, String fileType) {
    final document = parse(html);
    final containers = document.querySelectorAll('div.flex.pt-3.pb-3.border-b');
    final List<BookModel> books = [];

    for (var container in containers) {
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

      String? author = authorElement?.text.trim();
      if (author != null && author.contains('icon-')) {
        author = author.split(' ').skip(1).join(' ').trim();
      }

      final publisher = publisherElement?.text.trim();
      final infoElement = container.querySelector('div.text-gray-800');
      final info = infoElement?.text.trim();

      final hasMatchingFormat = fileType.isEmpty
          ? (info?.contains(RegExp(r'(PDF|EPUB|CBR|CBZ)', caseSensitive: false)) == true)
          : info?.toLowerCase().contains(fileType.toLowerCase()) == true;

      if (hasMatchingFormat) {
        books.add(BookModel.fromHtml(
          title: title,
          link: link,
          md5: md5,
          author: author,
          thumbnail: thumbnail,
          publisher: publisher,
          info: info,
        ));
      }
    }

    return books;
  }
}
