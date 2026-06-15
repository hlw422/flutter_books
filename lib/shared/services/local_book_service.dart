import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:flutter_open_lib/shared/services/database_service.dart';

final localBookServiceProvider = Provider<LocalBookService>((ref) {
  return LocalBookService(ref.watch(databaseProvider));
});

class LocalBookService {
  final AppDatabase _database;

  LocalBookService(this._database);

  /// 选择并导入本地书籍
  Future<LibraryBook?> importLocalBook() async {
    try {
      // 选择文件
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'epub', 'cbr', 'cbz', 'txt', 'mobi'],
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        return null;
      }

      final file = result.files.first;
      if (file.path == null) {
        return null;
      }

      return await importBookFromPath(file.path!);
    } catch (e) {
      print('Error importing book: $e');
      rethrow;
    }
  }

  /// 从指定路径导入书籍
  Future<LibraryBook> importBookFromPath(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw Exception('File not found: $filePath');
    }

    // 获取文件信息
    final fileName = p.basename(filePath);
    final extension = p.extension(filePath).toLowerCase().replaceAll('.', '');
    final fileSize = await file.length();

    // 生成唯一 ID（基于文件内容的 MD5）
    final bytes = await file.readAsBytes();
    final md5Hash = md5.convert(bytes).toString();

    // 检查是否已存在
    final exists = await _database.bookExists(md5Hash);
    if (exists) {
      throw Exception('Book already exists in library');
    }

    // 复制文件到应用存储目录
    final appDir = await getApplicationDocumentsDirectory();
    final booksDir = Directory(p.join(appDir.path, 'books'));
    if (!await booksDir.exists()) {
      await booksDir.create(recursive: true);
    }

    final destinationPath = p.join(booksDir.path, '$md5Hash.$extension');
    await file.copy(destinationPath);

    // 从文件名提取书名（去掉扩展名）
    final title = p.basenameWithoutExtension(filePath);

    // 插入数据库
    final bookEntry = LibraryBooksCompanion.insert(
      id: md5Hash,
      title: title,
      link: destinationPath,
      format: Value(extension.toUpperCase()),
      info: Value('${_formatFileSize(fileSize)} • $extension'),
      description: Value('Imported from local storage'),
    );

    await _database.insertBook(bookEntry);

    // 返回导入的书籍
    return LibraryBook(
      id: md5Hash,
      title: title,
      link: destinationPath,
      format: extension.toUpperCase(),
      info: '${_formatFileSize(fileSize)} • $extension',
      description: 'Imported from local storage',
      addedAt: DateTime.now(),
    );
  }

  /// 批量导入书籍
  Future<List<LibraryBook>> importMultipleBooks() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'epub', 'cbr', 'cbz', 'txt', 'mobi'],
        allowMultiple: true,
      );

      if (result == null || result.files.isEmpty) {
        return [];
      }

      final importedBooks = <LibraryBook>[];
      for (final file in result.files) {
        if (file.path != null) {
          try {
            final book = await importBookFromPath(file.path!);
            importedBooks.add(book);
          } catch (e) {
            print('Failed to import ${file.name}: $e');
            // 继续导入其他文件
          }
        }
      }

      return importedBooks;
    } catch (e) {
      print('Error importing books: $e');
      rethrow;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}