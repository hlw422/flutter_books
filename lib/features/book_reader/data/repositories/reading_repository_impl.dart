import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/features/book_reader/domain/repositories/reading_repository.dart';
import 'package:flutter_open_lib/features/my_library/data/datasources/local_datasource.dart';

final readingRepositoryProvider = Provider<ReadingRepository>((ref) {
  final datasource = ref.watch(localDatasourceProvider);
  return ReadingRepositoryImpl(datasource);
});

class ReadingRepositoryImpl implements ReadingRepository {
  final LocalDatasource _datasource;

  ReadingRepositoryImpl(this._datasource);

  @override
  Future<String?> getPosition(String fileName) {
    return _datasource.getBookPosition(fileName);
  }

  @override
  Future<void> savePosition(String fileName, String position) {
    return _datasource.saveBookPosition(fileName, position);
  }
}
