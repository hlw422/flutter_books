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
