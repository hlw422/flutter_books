import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:open_file/open_file.dart';

import 'package:flutter_open_lib/features/book_reader/presentation/pages/epub_reader_page.dart';
import 'package:flutter_open_lib/features/book_reader/presentation/pages/pdf_reader_page.dart';
import 'package:flutter_open_lib/features/my_library/domain/entities/library_book.dart';
import 'package:flutter_open_lib/features/my_library/presentation/providers/library_providers.dart';
import 'package:flutter_open_lib/shared/services/database_service.dart' show LibrarySort;
import 'package:flutter_open_lib/shared/services/local_book_service.dart';
import 'package:flutter_open_lib/shared/services/share_service.dart';

class MyLibraryPage extends ConsumerStatefulWidget {
  const MyLibraryPage({super.key});

  @override
  ConsumerState<MyLibraryPage> createState() => _MyLibraryPageState();
}

class _MyLibraryPageState extends ConsumerState<MyLibraryPage> {
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _isSearching = !_isSearching;
      if (!_isSearching) {
        _searchController.clear();
        ref.read(librarySearchQueryProvider.notifier).state = '';
      }
    });
  }

  void _onSearch(String query) {
    ref.read(librarySearchQueryProvider.notifier).state = query.trim();
  }

  Future<void> _deleteBook(LibraryBook book) async {
    final useCase = ref.read(deleteLibraryBookUseCaseProvider);
    await useCase(book);
    ref.invalidate(libraryBooksProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${book.title} removed from library')),
      );
    }
  }

  Future<void> _shareBook(LibraryBook book) async {
    final shareService = ref.read(shareServiceProvider);
    await shareService.shareBook(book);
  }

  void _openBook(LibraryBook book) {
    final format = (book.format ?? '').toLowerCase();
    final filePath = book.link;

    if (format == 'epub') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => EpubReaderPage(
            filePath: filePath,
            title: book.title,
          ),
        ),
      );
    } else if (format == 'pdf') {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PdfReaderPage(
            filePath: filePath,
            title: book.title,
          ),
        ),
      );
    } else {
      // 对于其他格式，使用外部应用打开
      _openWithExternalApp(filePath);
    }
  }

  Future<void> _openWithExternalApp(String filePath) async {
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

  Future<void> _importBook() async {
    try {
      final localBookService = ref.read(localBookServiceProvider);
      final book = await localBookService.importLocalBook();
      
      if (book != null && mounted) {
        ref.invalidate(libraryBooksProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported: ${book.title}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _importMultipleBooks() async {
    try {
      final localBookService = ref.read(localBookServiceProvider);
      final books = await localBookService.importMultipleBooks();
      
      if (books.isNotEmpty && mounted) {
        ref.invalidate(libraryBooksProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Imported ${books.length} book(s)'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Import failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(libraryBooksProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final currentSort = ref.watch(librarySortProvider);
    final isGrid = ref.watch(libraryViewGridProvider);

    return Scaffold(
      appBar: AppBar(
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Search library...',
                  border: InputBorder.none,
                ),
                onChanged: _onSearch,
              )
            : const Text('My Library'),
        backgroundColor: colorScheme.surface,
        actions: [
          IconButton(
            icon: Icon(_isSearching ? Icons.close : Icons.search),
            onPressed: _toggleSearch,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.add),
            onSelected: (action) {
              switch (action) {
                case 'import_single':
                  _importBook();
                case 'import_multiple':
                  _importMultipleBooks();
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'import_single',
                child: ListTile(
                  leading: Icon(Icons.file_upload),
                  title: Text('Import Book'),
                  subtitle: Text('Select a single book file'),
                ),
              ),
              const PopupMenuItem(
                value: 'import_multiple',
                child: ListTile(
                  leading: Icon(Icons.upload_file),
                  title: Text('Import Multiple'),
                  subtitle: Text('Select multiple book files'),
                ),
              ),
            ],
          ),
          PopupMenuButton<LibrarySort>(
            icon: const Icon(Icons.sort),
            onSelected: (sort) {
              ref.read(librarySortProvider.notifier).state = sort;
            },
            itemBuilder: (context) => [
              _sortMenuItem(
                LibrarySort.dateAddedDesc,
                'Newest First',
                currentSort,
              ),
              _sortMenuItem(
                LibrarySort.dateAddedAsc,
                'Oldest First',
                currentSort,
              ),
              _sortMenuItem(
                LibrarySort.titleAsc,
                'Title A-Z',
                currentSort,
              ),
              _sortMenuItem(
                LibrarySort.titleDesc,
                'Title Z-A',
                currentSort,
              ),
              _sortMenuItem(
                LibrarySort.authorAsc,
                'Author',
                currentSort,
              ),
            ],
          ),
        ],
      ),
      body: booksAsync.when(
        data: (books) {
          if (books.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.library_books_rounded,
                      size: 64, color: colorScheme.onSurfaceVariant),
                  const SizedBox(height: 16),
                  Text(
                    _isSearching
                        ? 'No books match your search'
                        : 'Your library is empty',
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  if (!_isSearching) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Download books or import from local storage',
                      style: TextStyle(
                        fontSize: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _importBook,
                      icon: const Icon(Icons.file_upload),
                      label: const Text('Import Book'),
                    ),
                  ],
                ],
              ),
            );
          }
          if (isGrid) {
            return _BookGrid(
              books: books,
              onDelete: _deleteBook,
              onShare: _shareBook,
            );
          }
          return _BookList(
            books: books,
            onDelete: _deleteBook,
            onShare: _shareBook,
            onBookTap: _openBook,
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline_rounded,
                  size: 48, color: colorScheme.error),
              const SizedBox(height: 16),
              Text(
                'Failed to load library',
                style: TextStyle(fontSize: 16, color: colorScheme.onSurface),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => ref.invalidate(libraryBooksProvider),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<LibrarySort> _sortMenuItem(
    LibrarySort value,
    String label,
    LibrarySort current,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          if (value == current)
            const Icon(Icons.check, size: 18)
          else
            const SizedBox(width: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

class _BookList extends StatefulWidget {
  const _BookList({
    required this.books,
    required this.onDelete,
    required this.onShare,
    required this.onBookTap,
  });

  final List<LibraryBook> books;
  final ValueChanged<LibraryBook> onDelete;
  final ValueChanged<LibraryBook> onShare;
  final ValueChanged<LibraryBook> onBookTap;

  @override
  State<_BookList> createState() => _BookListState();
}

class _BookListState extends State<_BookList> {
  bool _isMultiSelectMode = false;
  final Set<String> _selectedBooks = {};

  void _toggleMultiSelect() {
    setState(() {
      _isMultiSelectMode = !_isMultiSelectMode;
      if (!_isMultiSelectMode) {
        _selectedBooks.clear();
      }
    });
  }

  void _toggleBookSelection(String bookId) {
    setState(() {
      if (_selectedBooks.contains(bookId)) {
        _selectedBooks.remove(bookId);
      } else {
        _selectedBooks.add(bookId);
      }
    });
  }

  void _deleteSelected() {
    if (_selectedBooks.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Books'),
        content: Text('Delete ${_selectedBooks.length} selected book(s)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              for (final book in widget.books) {
                if (_selectedBooks.contains(book.id)) {
                  widget.onDelete(book);
                }
              }
              _toggleMultiSelect();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (_isMultiSelectMode)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Text(
                  '${_selectedBooks.length} selected',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_selectedBooks.length == widget.books.length) {
                        _selectedBooks.clear();
                      } else {
                        _selectedBooks.clear();
                        for (final book in widget.books) {
                          _selectedBooks.add(book.id);
                        }
                      }
                    });
                  },
                  child: Text(
                    _selectedBooks.length == widget.books.length
                        ? 'Deselect All'
                        : 'Select All',
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _deleteSelected,
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: widget.books.length,
            itemBuilder: (context, index) {
              final book = widget.books[index];
              final isSelected = _selectedBooks.contains(book.id);

              return Dismissible(
                key: Key(book.id),
                direction: _isMultiSelectMode
                    ? DismissDirection.none
                    : DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  color: Theme.of(context).colorScheme.error,
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                confirmDismiss: (direction) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Book'),
                      content: Text('Delete "${book.title}"?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(context, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  );
                },
                onDismissed: (direction) {
                  widget.onDelete(book);
                },
                child: _BookListTile(
                  book: book,
                  onDelete: () => widget.onDelete(book),
                  onShare: () => widget.onShare(book),
                  isMultiSelectMode: _isMultiSelectMode,
                  isSelected: isSelected,
                  onSelectionChanged: () => _toggleBookSelection(book.id),
                  onLongPress: () {
                    if (!_isMultiSelectMode) {
                      _toggleMultiSelect();
                      _toggleBookSelection(book.id);
                    }
                  },
                  onTap: () => widget.onBookTap(book),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _BookListTile extends StatelessWidget {
  const _BookListTile({
    required this.book,
    required this.onDelete,
    required this.onShare,
    this.isMultiSelectMode = false,
    this.isSelected = false,
    this.onSelectionChanged,
    this.onLongPress,
  });

  final LibraryBook book;
  final VoidCallback onDelete;
  final VoidCallback onShare;
  final bool isMultiSelectMode;
  final bool isSelected;
  final VoidCallback? onSelectionChanged;
  final VoidCallback? onLongPress;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onLongPress: onLongPress,
      onTap: onTap,
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        color: isSelected ? colorScheme.primaryContainer.withOpacity(0.3) : null,
        child: ListTile(
          leading: isMultiSelectMode
              ? Checkbox(
                  value: isSelected,
                  onChanged: (_) => onSelectionChanged?.call(),
                )
              : Container(
                  width: 40,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Center(
                    child: Text(
                      (book.format ?? '??').toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
          title: Text(
            book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            book.author ?? 'Unknown author',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: isMultiSelectMode
              ? null
              : SizedBox(
                  width: 96,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 22),
                        color: colorScheme.error,
                        onPressed: () => _confirmDelete(context),
                        tooltip: 'Delete',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.share_outlined, size: 22),
                        onPressed: onShare,
                        tooltip: 'Share',
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(
                          minWidth: 40,
                          minHeight: 40,
                        ),
                      ),
                    ],
                  ),
                ),
          onTap: isMultiSelectMode ? () => onSelectionChanged?.call() : onTap,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Book'),
        content: Text('Remove "${book.title}" from library?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onDelete();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _BookGrid extends StatelessWidget {
  const _BookGrid({
    required this.books,
    required this.onDelete,
    required this.onShare,
  });

  final List<LibraryBook> books;
  final ValueChanged<LibraryBook> onDelete;
  final ValueChanged<LibraryBook> onShare;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.55,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: books.length,
      itemBuilder: (context, index) {
        final book = books[index];
        return _BookGridItem(
          book: book,
          onDelete: () => onDelete(book),
          onShare: () => onShare(book),
        );
      },
    );
  }
}

class _BookGridItem extends StatelessWidget {
  const _BookGridItem({
    required this.book,
    required this.onDelete,
    required this.onShare,
  });

  final LibraryBook book;
  final VoidCallback onDelete;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onLongPress: () => _showActions(context),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.book_rounded,
                        size: 36, color: colorScheme.onSurfaceVariant),
                    const SizedBox(height: 4),
                    Text(
                      (book.format ?? '').toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            book.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  void _showActions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share'),
              onTap: () {
                Navigator.pop(context);
                onShare();
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                onDelete();
              },
            ),
          ],
        ),
      ),
    );
  }
}
