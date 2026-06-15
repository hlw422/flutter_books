import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_download/data/repositories/download_repository_impl.dart';
import 'package:flutter_open_lib/features/book_download/domain/entities/download_progress.dart';
import 'package:flutter_open_lib/features/book_download/domain/usecases/download_book.dart';

final downloadUseCaseProvider = Provider<DownloadBook>((ref) {
  final repository = ref.watch(downloadRepositoryProvider);
  return DownloadBook(repository);
});

final downloadProgressProvider =
    StateProvider.autoDispose<BookDownloadProgress>((ref) {
  return const BookDownloadProgress();
});

final cancelTokenProvider = StateProvider.autoDispose<CancelToken?>((ref) {
  return null;
});

final bookDownloadedProvider =
    FutureProvider.family.autoDispose<bool, String>((ref, md5) async {
  final useCase = ref.watch(downloadUseCaseProvider);
  final pdfExists = await useCase.fileExists(md5, 'pdf');
  if (pdfExists) return true;
  return useCase.fileExists(md5, 'epub');
});
