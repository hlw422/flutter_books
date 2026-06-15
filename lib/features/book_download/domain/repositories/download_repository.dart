import 'package:dio/dio.dart';

import 'package:flutter_open_lib/features/book_download/domain/entities/download_progress.dart';

abstract class DownloadRepository {
  Future<String> getDownloadPath(String fileName);
  Future<bool> fileExists(String md5, String format);
  Future<BookDownloadProgress> downloadBook({
    required List<String> mirrors,
    required String md5,
    required String format,
    void Function(BookDownloadProgress progress)? onProgress,
    CancelToken? cancelToken,
  });
  Future<bool> verifyChecksum(String md5, String format);
  Future<void> deleteBook(String md5, String format);
}
