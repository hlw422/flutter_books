import 'package:dio/dio.dart';

import 'package:flutter_open_lib/features/book_download/domain/entities/download_progress.dart';
import 'package:flutter_open_lib/features/book_download/domain/repositories/download_repository.dart';

class DownloadBook {
  final DownloadRepository _repository;

  DownloadBook(this._repository);

  Future<String> getDownloadPath(String fileName) {
    return _repository.getDownloadPath(fileName);
  }

  Future<bool> fileExists(String md5, String format) {
    return _repository.fileExists(md5, format);
  }

  Future<BookDownloadProgress> call({
    required List<String> mirrors,
    required String md5,
    required String format,
    void Function(BookDownloadProgress progress)? onProgress,
    CancelToken? cancelToken,
  }) {
    return _repository.downloadBook(
      mirrors: mirrors,
      md5: md5,
      format: format,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  Future<bool> verifyChecksum(String md5, String format) {
    return _repository.verifyChecksum(md5, format);
  }

  Future<void> deleteBook(String md5, String format) {
    return _repository.deleteBook(md5, format);
  }
}
