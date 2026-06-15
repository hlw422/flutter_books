import 'dart:io';
import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';

import 'package:flutter_open_lib/core/errors/app_error.dart';
import 'package:flutter_open_lib/features/book_details/data/repositories/book_details_repository_impl.dart';
import 'package:flutter_open_lib/features/book_details/domain/entities/book_details.dart';
import 'package:flutter_open_lib/features/book_details/domain/usecases/get_book_details.dart';
import 'package:flutter_open_lib/features/book_download/domain/entities/download_progress.dart';
import 'package:flutter_open_lib/features/book_download/presentation/providers/download_providers.dart';
import 'package:flutter_open_lib/features/book_reader/presentation/pages/epub_reader_page.dart';
import 'package:flutter_open_lib/features/book_reader/presentation/pages/pdf_reader_page.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';
import 'package:flutter_open_lib/features/book_search/presentation/widgets/book_card.dart';
import 'package:flutter_open_lib/features/my_library/data/repositories/library_repository_impl.dart';
import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';

final _getBookDetailsUseCaseProvider = Provider<GetBookDetails>((ref) {
  final repository = ref.watch(bookDetailsRepositoryProvider);
  return GetBookDetails(repository);
});

final bookDetailsProvider =
    FutureProvider.family<BookDetails, Book>((ref, book) async {
  final useCase = ref.watch(_getBookDetailsUseCaseProvider);
  return useCase(book);
});

class BookDetailsPage extends ConsumerWidget {
  const BookDetailsPage({super.key, required this.book});

  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookDetails = ref.watch(bookDetailsProvider(book));
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Details'),
        backgroundColor: colorScheme.surface,
      ),
      body: bookDetails.when(
        data: (details) => _BookDetailsContent(details: details),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _ErrorView(
          error: error,
          onRetry: () => ref.refresh(bookDetailsProvider(book)),
        ),
      ),
    );
  }
}

class _BookDetailsContent extends ConsumerWidget {
  const _BookDetailsContent({required this.details});

  final BookDetails details;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _BookHeader(details: details),
          const SizedBox(height: 16),
          _BookInfo(details: details),
          if (details.description != null) ...[
            const SizedBox(height: 16),
            _DescriptionSection(description: details.description!),
          ],
          const SizedBox(height: 24),
          _DownloadSection(details: details),
          if (details.relatedBooks.isNotEmpty) ...[
            const SizedBox(height: 24),
            _RelatedBooksSection(
              relatedBooks: details.relatedBooks,
              onBookTap: (book) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookDetailsPage(book: book),
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _BookHeader extends StatelessWidget {
  const _BookHeader({required this.details});

  final BookDetails details;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (details.thumbnail != null)
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: details.thumbnail!,
              width: 120,
              height: 180,
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                width: 120,
                height: 180,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                width: 120,
                height: 180,
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.book_rounded, size: 48),
              ),
            ),
          )
        else
          Container(
            width: 120,
            height: 180,
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.book_rounded, size: 48),
          ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                details.title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                details.author ?? 'unknown',
                style: TextStyle(
                  fontSize: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                details.publisher ?? 'unknown',
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (details.format != 'unknown') ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondary,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    details.format,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BookInfo extends StatelessWidget {
  const _BookInfo({required this.details});

  final BookDetails details;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (details.info == null || details.info!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        details.info!,
        style: TextStyle(
          fontSize: 14,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _DescriptionSection extends StatelessWidget {
  const _DescriptionSection({required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: TextStyle(
            fontSize: 14,
            color: colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }
}

class _DownloadSection extends ConsumerStatefulWidget {
  const _DownloadSection({required this.details});

  final BookDetails details;

  @override
  ConsumerState<_DownloadSection> createState() => _DownloadSectionState();
}

class _DownloadSectionState extends ConsumerState<_DownloadSection> {
  bool _isDownloading = false;

  Future<void> _openReader() async {
    final format = widget.details.format.toLowerCase();
    final md5 = widget.details.id;
    final fileName = '$md5.$format';
    final useCase = ref.read(downloadUseCaseProvider);
    final filePath = await useCase.getDownloadPath(fileName);

    if (!mounted) return;

    if (format == 'epub') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EpubReaderPage(
            filePath: filePath,
            title: widget.details.title,
          ),
        ),
      );
    } else if (format == 'pdf') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PdfReaderPage(
            filePath: filePath,
            title: widget.details.title,
          ),
        ),
      );
    } else {
      // 对于其他格式（mobi, txt, cbr, cbz），使用外部应用打开
      _openWithExternalApp(filePath, format);
    }
  }

  Future<void> _openWithExternalApp(String filePath, String format) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('File not found')),
          );
        }
        return;
      }

      // 使用 open_file 包打开文件
      final result = await OpenFile.open(filePath);
      if (result.type != ResultType.done && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Cannot open file: ${result.message}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening file: $e')),
        );
      }
    }
  }

  Future<void> _startDownload() async {
    final mirror = widget.details.mirror;
    if (mirror == null || mirror.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No download mirrors available')),
        );
      }
      return;
    }

    setState(() => _isDownloading = true);

    final useCase = ref.read(downloadUseCaseProvider);
    final cancelToken = CancelToken();
    ref.read(cancelTokenProvider.notifier).state = cancelToken;

    try {
      final result = await useCase(
        mirrors: [mirror],
        md5: widget.details.id,
        format: widget.details.format.toLowerCase(),
        onProgress: (progress) {
          ref.read(downloadProgressProvider.notifier).state = progress;
        },
        cancelToken: cancelToken,
      );

      if (mounted) {
        if (result.state == DownloadState.completed) {
          final libraryRepo = ref.read(libraryRepositoryProvider);
          final book = widget.details;
          await libraryRepo.insertBook(LibraryBook(
            id: book.id,
            title: book.title,
            author: book.author,
            thumbnail: book.thumbnail,
            link: book.link,
            publisher: book.publisher,
            info: book.info,
            format: book.format.toLowerCase(),
            description: book.description,
            addedAt: DateTime.now(),
          ));

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Book downloaded successfully')),
          );
        } else if (result.state == DownloadState.failed) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result.errorMessage ?? 'Download failed'),
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isDownloading = false);
        ref.read(downloadProgressProvider.notifier).state =
            const BookDownloadProgress();
      }
    }
  }

  void _cancelDownload() {
    final cancelToken = ref.read(cancelTokenProvider);
    cancelToken?.cancel('User cancelled');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final downloadProgress = ref.watch(downloadProgressProvider);
    final isDownloaded = ref.watch(bookDownloadedProvider(widget.details.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Download',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        if (_isDownloading) ...[
          _DownloadProgressView(
            progress: downloadProgress,
            onCancel: _cancelDownload,
          ),
        ] else ...[
          isDownloaded.when(
            data: (downloaded) {
              if (downloaded) {
                return SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _openReader,
                    icon: const Icon(Icons.menu_book_rounded),
                    label: const Text('Read Book'),
                  ),
                );
              }
              return SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: widget.details.format != 'unknown'
                      ? _startDownload
                      : null,
                  icon: const Icon(Icons.download_rounded),
                  label: Text(
                    'Download ${widget.details.format.toUpperCase()}',
                  ),
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, __) => SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: widget.details.format != 'unknown'
                    ? _startDownload
                    : null,
                icon: const Icon(Icons.download_rounded),
                label: Text(
                  'Download ${widget.details.format.toUpperCase()}',
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _DownloadProgressView extends StatelessWidget {
  const _DownloadProgressView({
    required this.progress,
    required this.onCancel,
  });

  final BookDownloadProgress progress;
  final VoidCallback onCancel;

  String _formatBytes(int bytes) {
    if (bytes <= 0) return '0 B';
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    final i = (bytes.bitLength - 1) ~/ 10;
    if (i >= suffixes.length) return '${bytes.toStringAsFixed(1)} B';
    return '${(bytes / pow(1024, i)).toStringAsFixed(1)} ${suffixes[i]}';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (progress.state == DownloadState.downloading)
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: colorScheme.secondary,
                  ),
                )
              else if (progress.state == DownloadState.completed)
                Icon(Icons.check_circle, size: 16, color: colorScheme.primary)
              else if (progress.state == DownloadState.failed)
                Icon(Icons.error, size: 16, color: colorScheme.error),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  progress.state == DownloadState.downloading
                      ? 'Downloading...'
                      : progress.state == DownloadState.completed
                          ? 'Download complete'
                          : progress.state == DownloadState.failed
                              ? 'Download failed'
                              : 'Preparing...',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
          if (progress.state == DownloadState.downloading) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress.progress,
                minHeight: 6,
                color: colorScheme.secondary,
                backgroundColor: colorScheme.surfaceContainerHigh,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_formatBytes(progress.receivedBytes)} / ${_formatBytes(progress.totalBytes)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '${(progress.progress * 100).toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.secondary,
                  ),
                ),
              ],
            ),
          ],
          if (progress.checksumState == ChecksumState.verifying) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: colorScheme.secondary,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Verifying file integrity...',
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ] else if (progress.checksumState == ChecksumState.failed) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.warning, size: 14, color: colorScheme.error),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Checksum verification failed - file may be corrupted',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.error,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (progress.state == DownloadState.downloading) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onCancel,
                child: const Text('Cancel'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RelatedBooksSection extends StatelessWidget {
  const _RelatedBooksSection({
    required this.relatedBooks,
    required this.onBookTap,
  });

  final List<Book> relatedBooks;
  final ValueChanged<Book> onBookTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Related Books',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: relatedBooks.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            return BookCard(
              book: relatedBooks[index],
              onTap: () => onBookTap(relatedBooks[index]),
            );
          },
        ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 64,
              color: colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to load book details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error is AppError ? error.toString() : 'An unexpected error occurred',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
