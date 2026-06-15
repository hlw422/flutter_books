import 'dart:io';

import 'package:crypto/crypto.dart' as crypto;
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/core/network/dio_client.dart';

enum DownloadState { idle, downloading, completed, failed, cancelled }

enum ChecksumState { idle, verifying, success, failed }

class BookDownloadProgress {
  final DownloadState state;
  final double progress;
  final int receivedBytes;
  final int totalBytes;
  final ChecksumState checksumState;
  final String? errorMessage;

  const BookDownloadProgress({
    this.state = DownloadState.idle,
    this.progress = 0.0,
    this.receivedBytes = 0,
    this.totalBytes = 0,
    this.checksumState = ChecksumState.idle,
    this.errorMessage,
  });

  BookDownloadProgress copyWith({
    DownloadState? state,
    double? progress,
    int? receivedBytes,
    int? totalBytes,
    ChecksumState? checksumState,
    String? errorMessage,
  }) {
    return BookDownloadProgress(
      state: state ?? this.state,
      progress: progress ?? this.progress,
      receivedBytes: receivedBytes ?? this.receivedBytes,
      totalBytes: totalBytes ?? this.totalBytes,
      checksumState: checksumState ?? this.checksumState,
      errorMessage: errorMessage,
    );
  }
}

final downloadRepositoryProvider = Provider<DownloadRepository>((ref) {
  final dio = ref.watch(dioProvider);
  return DownloadRepositoryImpl(dio);
});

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

class DownloadRepositoryImpl implements DownloadRepository {
  final Dio _dio;

  DownloadRepositoryImpl(this._dio);

  @override
  Future<String> getDownloadPath(String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    return p.join(dir.path, 'books', fileName);
  }

  @override
  Future<bool> fileExists(String md5, String format) async {
    final path = await getDownloadPath('$md5.$format');
    return File(path).exists();
  }

  @override
  Future<BookDownloadProgress> downloadBook({
    required List<String> mirrors,
    required String md5,
    required String format,
    void Function(BookDownloadProgress progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    if (mirrors.isEmpty) {
      return const BookDownloadProgress(
        state: DownloadState.failed,
        errorMessage: 'No mirrors available',
      );
    }

    final path = await getDownloadPath('$md5.$format');
    final dir = Directory(p.dirname(path));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }

    final orderedMirrors = _reorderMirrors(mirrors);
    final workingMirror = await _getAliveMirror(orderedMirrors);

    if (workingMirror == null) {
      return const BookDownloadProgress(
        state: DownloadState.failed,
        errorMessage: 'No working mirrors available',
      );
    }

    try {
      final existingFile = File(path);
      int existingLength = 0;
      if (await existingFile.exists()) {
        existingLength = await existingFile.length();
      }

      final response = await _dio.download(
        workingMirror,
        path,
        options: Options(
          headers: {
            'User-Agent': AppConstants.defaultUserAgent,
            if (existingLength > 0) 'Range': 'bytes=$existingLength-',
          },
        ),
        onReceiveProgress: (received, total) {
          if (received.isNaN || received.isInfinite) return;
          if (total.isNaN || total.isInfinite) return;

          final totalBytes =
              total == -1 ? existingLength : existingLength + total;
          final receivedBytes = existingLength + received;
          final progress =
              totalBytes > 0 ? receivedBytes / totalBytes : 0.0;

          onProgress?.call(BookDownloadProgress(
            state: DownloadState.downloading,
            progress: progress,
            receivedBytes: receivedBytes,
            totalBytes: totalBytes,
          ));
        },
        deleteOnError: false,
        cancelToken: cancelToken,
      );

      if (response.statusCode == 200 && existingLength > 0) {
        await File(path).delete();
        existingLength = 0;
        final retryResponse = await _dio.download(
          workingMirror,
          path,
          options: Options(
            headers: {
              'User-Agent': AppConstants.defaultUserAgent,
            },
          ),
          onReceiveProgress: (received, total) {
            if (received.isNaN || received.isInfinite) return;
            if (total.isNaN || total.isInfinite) return;

            final progress = total > 0 ? received / total : 0.0;
            onProgress?.call(BookDownloadProgress(
              state: DownloadState.downloading,
              progress: progress,
              receivedBytes: received,
              totalBytes: total,
            ));
          },
          deleteOnError: false,
          cancelToken: cancelToken,
        );
        if (retryResponse.statusCode != 200) {
          return const BookDownloadProgress(
            state: DownloadState.failed,
            errorMessage: 'Download failed',
          );
        }
      }

      if (response.statusCode == 200 || response.statusCode == 206) {
        final checksumOk = await verifyChecksum(md5, format);
        return BookDownloadProgress(
          state: checksumOk ? DownloadState.completed : DownloadState.failed,
          progress: checksumOk ? 1.0 : 0.0,
          checksumState: checksumOk ? ChecksumState.success : ChecksumState.failed,
          errorMessage: checksumOk ? null : 'Checksum verification failed',
        );
      }

      return const BookDownloadProgress(
        state: DownloadState.failed,
        errorMessage: 'Download failed',
      );
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        return const BookDownloadProgress(
          state: DownloadState.cancelled,
          errorMessage: 'Download cancelled',
        );
      }
      return BookDownloadProgress(
        state: DownloadState.failed,
        errorMessage: 'Download failed: ${e.message}',
      );
    }
  }

  @override
  Future<bool> verifyChecksum(String md5, String format) async {
    try {
      final path = await getDownloadPath('$md5.$format');
      final file = File(path);
      if (!await file.exists()) return false;

      final stream = file.openRead();
      final hash = await crypto.md5.bind(stream).first;
      return md5 == hash.toString();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> deleteBook(String md5, String format) async {
    final path = await getDownloadPath('$md5.$format');
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  List<String> _reorderMirrors(List<String> mirrors) {
    final ipfsMirrors = <String>[];
    final httpsMirrors = <String>[];

    for (final mirror in mirrors) {
      if (mirror.contains('ipfs')) {
        ipfsMirrors.add(mirror);
      } else if (!mirror.startsWith('https://annas-archive.se') &&
          !mirror.startsWith('https://1lib.sk')) {
        httpsMirrors.add(mirror);
      }
    }

    return [...ipfsMirrors, ...httpsMirrors];
  }

  Future<String?> _getAliveMirror(List<String> mirrors) async {
    if (mirrors.isEmpty) return null;
    if (mirrors.length == 1) {
      await Future.delayed(const Duration(seconds: 2));
      return mirrors[0];
    }

    final checkDio = Dio();
    const timeout = Duration(seconds: 15);

    for (final url in mirrors) {
      try {
        final response = await checkDio.head(
          url,
          options: Options(receiveTimeout: timeout),
        );
        if (response.statusCode == 200) {
          checkDio.close();
          return url;
        }
      } catch (_) {}
    }

    checkDio.close();
    return null;
  }
}
