import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

class BookModel extends Book {
  const BookModel({
    required super.id,
    required super.title,
    super.author,
    super.thumbnail,
    required super.link,
    super.publisher,
    super.info,
  });

  factory BookModel.fromHtml({
    required String title,
    required String link,
    required String md5,
    String? author,
    String? thumbnail,
    String? publisher,
    String? info,
  }) {
    return BookModel(
      id: md5,
      title: title,
      author: (author == null || author.isEmpty) ? 'unknown' : author,
      thumbnail: thumbnail,
      link: link,
      publisher: (publisher == null || publisher.isEmpty) ? 'unknown' : publisher,
      info: info,
    );
  }
}
