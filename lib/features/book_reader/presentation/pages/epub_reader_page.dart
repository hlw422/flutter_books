import 'dart:io';

import 'package:epub_view/epub_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';
import 'package:path/path.dart' as p;

import 'package:flutter_open_lib/features/book_reader/domain/usecases/manage_reading_position.dart';
import 'package:flutter_open_lib/features/settings/domain/usecases/manage_settings.dart';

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
  String? _savedCfi;
  bool _positionRestored = false;

  String get _fileName => p.basename(widget.filePath);

  @override
  void initState() {
    super.initState();
    _epubController = EpubController(
      document: EpubDocument.openFile(File(widget.filePath)),
    );
    _loadSavedPosition();
  }

  Future<void> _loadSavedPosition() async {
    final useCase = ref.read(manageReadingPositionProvider);
    final position = await useCase.getPosition(_fileName);
    if (position != null && position.isNotEmpty && mounted) {
      setState(() {
        _savedCfi = position;
      });
    }
  }

  @override
  void deactivate() {
    if (Platform.isAndroid || Platform.isIOS) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _savePosition();
      });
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
      final useCase = ref.read(manageReadingPositionProvider);
      await useCase.savePosition(_fileName, _lastCfi!);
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
    final settings = ref.watch(manageSettingsProvider);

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
        onDocumentLoaded: (document) {
          if (!_positionRestored &&
              _savedCfi != null &&
              _savedCfi!.isNotEmpty) {
            _positionRestored = true;
            Future.delayed(const Duration(milliseconds: 20), () {
              if (mounted) {
                _epubController.gotoEpubCfi(_savedCfi!);
              }
            });
          }
        },
        onChapterChanged: (value) {
          _lastCfi = _epubController.generateEpubCfi();
        },
        builders: EpubViewBuilders<DefaultBuilderOptions>(
          options: DefaultBuilderOptions(
            textStyle: TextStyle(
              fontSize: settings.getFontSize(),
              height: settings.getLineSpacing(),
            ),
          ),
          chapterDividerBuilder: (_) => const Divider(),
        ),
      ),
    );
  }
}
