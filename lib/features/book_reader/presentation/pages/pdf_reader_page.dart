import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

import 'package:flutter_open_lib/features/book_reader/domain/usecases/manage_reading_position.dart';

class PdfReaderPage extends ConsumerStatefulWidget {
  const PdfReaderPage({
    super.key,
    required this.filePath,
    required this.title,
  });

  final String filePath;
  final String title;

  @override
  ConsumerState<PdfReaderPage> createState() => _PdfReaderPageState();
}

class _PdfReaderPageState extends ConsumerState<PdfReaderPage> {
  PDFViewController? _controller;
  int _currentPage = 0;
  int _totalPages = 0;
  bool _isReady = false;

  String get _fileName => p.basename(widget.filePath);

  @override
  void deactivate() {
    if (Platform.isAndroid || Platform.isIOS) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _savePosition();
      });
    }
    super.deactivate();
  }

  Future<void> _savePosition() async {
    if (_currentPage > 0) {
      final useCase = ref.read(manageReadingPositionProvider);
      await useCase.savePosition(_fileName, _currentPage.toString());
    }
  }

  Future<void> _openExternally() async {
    await OpenFile.open(widget.filePath, type: 'application/pdf');
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isMobile = Platform.isAndroid || Platform.isIOS;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: colorScheme.surface,
        actions: [
          if (_isReady && isMobile) ...[
            IconButton(
              onPressed: () {
                if (_currentPage > 0) {
                  final page = _currentPage - 1;
                  setState(() => _currentPage = page);
                  _controller?.setPage(page);
                }
              },
              icon: const Icon(Icons.chevron_left),
            ),
            Center(
              child: Text(
                '${_currentPage + 1} / $_totalPages',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
            IconButton(
              onPressed: () {
                if (_currentPage + 1 < _totalPages) {
                  final page = _currentPage + 1;
                  setState(() => _currentPage = page);
                  _controller?.setPage(page);
                }
              },
              icon: const Icon(Icons.chevron_right),
            ),
          ],
          if (!isMobile)
            IconButton(
              onPressed: _openExternally,
              icon: const Icon(Icons.open_in_new),
              tooltip: 'Open externally',
            ),
        ],
      ),
      body: isMobile ? _buildPdfViewer(context) : _buildDesktopFallback(context),
    );
  }

  Widget _buildPdfViewer(BuildContext context) {
    final useCase = ref.watch(manageReadingPositionProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return FutureBuilder<String?>(
      future: useCase.getPosition(_fileName),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: CircularProgressIndicator(color: colorScheme.secondary),
          );
        }

        final initialPage = snapshot.hasData ? int.tryParse(snapshot.data!) ?? 0 : 0;

        return PDFView(
          filePath: widget.filePath,
          swipeHorizontal: true,
          fitEachPage: true,
          fitPolicy: FitPolicy.BOTH,
          defaultPage: initialPage,
          onViewCreated: (controller) {
            _controller = controller;
          },
          onRender: (pages) {
            setState(() {
              _totalPages = pages ?? 0;
              _isReady = true;
            });
          },
          onPageChanged: (page, total) {
            setState(() {
              _currentPage = page ?? 0;
              _totalPages = total ?? 0;
            });
          },
          onError: (error) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: $error')),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildDesktopFallback(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.picture_as_pdf_rounded,
            size: 64,
            color: colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            widget.title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _openExternally,
            icon: const Icon(Icons.open_in_new),
            label: const Text('Open with system PDF viewer'),
          ),
        ],
      ),
    );
  }
}
