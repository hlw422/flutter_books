import 'dart:io';

import 'package:epub_view/epub_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

import 'package:flutter_open_lib/shared/services/database_service.dart';

class EpubReaderPage extends ConsumerStatefulWidget {
  const EpubReaderPage({
    super.key,
    required this.filePath,
    required this.title,
  });

  final String filePath;
  final String title;

  @override
  ConsumerState<EpubReaderPage> createState() => _EpubReaderPageState();
}

class _EpubReaderPageState extends ConsumerState<EpubReaderPage> {
  late EpubController _epubController;
  String? _lastCfi;
  int _currentChapter = 0;

  String get _fileName => p.basename(widget.filePath);

  @override
  void initState() {
    super.initState();
    _epubController = EpubController(
      document: EpubDocument.openFile(File(widget.filePath)),
    );
  }

  @override
  void deactivate() {
    if (Platform.isAndroid || Platform.isIOS) {
      _savePosition();
    }
    super.deactivate();
  }

  @override
  void dispose() {
    _epubController.dispose();
    super.dispose();
  }

  Future<void> _savePosition() async {
    if (_lastCfi != null && _lastCfi!.isNotEmpty) {
      final db = ref.read(databaseProvider);
      await db.saveBookPosition(_fileName, _currentChapter.toDouble());
    }
  }

  Future<void> _openExternally() async {
    await OpenFile.open(
      widget.filePath,
      type: 'application/epub+zip',
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: colorScheme.surface,
        actions: [
          Builder(
            builder: (context) => IconButton(
              onPressed: () => Scaffold.of(context).openEndDrawer(),
              icon: const Icon(Icons.toc),
              tooltip: 'Table of contents',
            ),
          ),
          IconButton(
            onPressed: _openExternally,
            icon: const Icon(Icons.open_in_new),
            tooltip: 'Open externally',
          ),
        ],
      ),
      endDrawer: Drawer(
        child: EpubViewTableOfContents(controller: _epubController),
      ),
      body: EpubView(
        controller: _epubController,
            onChapterChanged: (value) {
              _lastCfi = _epubController.generateEpubCfi();
              if (value != null) {
                _currentChapter = value.chapterNumber;
              }
            },
        builders: EpubViewBuilders<DefaultBuilderOptions>(
          options: const DefaultBuilderOptions(),
          chapterDividerBuilder: (_) => const Divider(),
        ),
      ),
    );
  }
}
