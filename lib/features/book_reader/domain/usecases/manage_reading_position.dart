import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_reader/data/repositories/reading_repository_impl.dart';
import 'package:flutter_open_lib/features/book_reader/domain/repositories/reading_repository.dart';

final manageReadingPositionProvider = Provider<ManageReadingPosition>((ref) {
  final repository = ref.watch(readingRepositoryProvider);
  return ManageReadingPosition(repository);
});

class ManageReadingPosition {
  final ReadingRepository _repository;

  ManageReadingPosition(this._repository);

  Future<String?> getPosition(String fileName) {
    return _repository.getPosition(fileName);
  }

  Future<void> savePosition(String fileName, String position) {
    return _repository.savePosition(fileName, position);
  }
}
