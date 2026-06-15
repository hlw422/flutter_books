sealed class AppError implements Exception {
  final String message;
  final dynamic originalError;

  const AppError({required this.message, this.originalError});

  @override
  String toString() => message;
}

class NetworkError extends AppError {
  const NetworkError({required super.message, super.originalError});
}

class ParseError extends AppError {
  const ParseError({required super.message, super.originalError});
}

class FileError extends AppError {
  const FileError({required super.message, super.originalError});
}

class DatabaseError extends AppError {
  const DatabaseError({required super.message, super.originalError});
}

class NotFoundError extends AppError {
  const NotFoundError({required super.message, super.originalError});
}
