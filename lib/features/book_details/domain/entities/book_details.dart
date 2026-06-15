import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';

class BookDetails extends Book {
  final String? description;
  final String? mirror;
  final List<Book> relatedBooks;

  const BookDetails({
    required super.id,
    required super.title,
    super.author,
    super.thumbnail,
    required super.link,
    super.publisher,
    super.info,
    this.description,
    this.mirror,
    this.relatedBooks = const [],
  });

  factory BookDetails.fromBook({
    required Book book,
    String? description,
    String? mirror,
    List<Book> relatedBooks = const [],
  }) {
    return BookDetails(
      id: book.id,
      title: book.title,
      author: book.author,
      thumbnail: book.thumbnail,
      link: book.link,
      publisher: book.publisher,
      info: book.info,
      description: description,
      mirror: mirror,
      relatedBooks: relatedBooks,
    );
  }
}
