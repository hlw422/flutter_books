import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';

final shareServiceProvider = Provider<ShareService>((ref) {
  return ShareService();
});

class ShareService {
  Future<ShareResult> shareBook(LibraryBook book) {
    final text = _buildShareText(book);
    return Share.share(text, subject: book.title);
  }

  Future<ShareResult> shareBookLink(LibraryBook book) {
    return Share.share(book.link, subject: book.title);
  }

  String _buildShareText(LibraryBook book) {
    final buffer = StringBuffer();
    buffer.writeln(book.title);
    if (book.author != null) {
      buffer.writeln('by ${book.author}');
    }
    buffer.writeln();
    buffer.writeln(book.link);
    return buffer.toString();
  }
}
