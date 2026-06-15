import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/features/book_details/presentation/pages/book_details_page.dart';
import 'package:flutter_open_lib/features/book_search/domain/entities/book.dart';
import 'package:flutter_open_lib/features/book_search/presentation/providers/search_providers.dart';
import 'package:flutter_open_lib/features/book_search/presentation/widgets/book_card.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final _searchController = TextEditingController();
  bool _filtersEnabled = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final query = _searchController.text.trim();
    if (query.isNotEmpty) {
      ref.read(searchQueryProvider.notifier).state = query;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Book>> searchResults = ref.watch(searchResultsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final contentType = ref.watch(contentTypeProvider);
    final fileType = ref.watch(fileTypeProvider);
    final sort = ref.watch(sortProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Books'),
        backgroundColor: colorScheme.surface,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search for books...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _onSearch(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _onSearch,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Filters'),
                  selected: _filtersEnabled,
                  onSelected: (value) {
                    setState(() => _filtersEnabled = value);
                    if (!value) {
                      ref.read(contentTypeProvider.notifier).state = '';
                      ref.read(fileTypeProvider.notifier).state = '';
                      ref.read(sortProvider.notifier).state = '';
                    }
                  },
                ),
              ],
            ),
          ),
          if (_filtersEnabled)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _FilterDropdown(
                          label: 'Content Type',
                          value: contentType,
                          items: AppConstants.contentTypes.entries
                              .map((e) => DropdownMenuItem(
                                    value: e.value,
                                    child: Text(e.key,
                                        style: const TextStyle(fontSize: 13)),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              ref.read(contentTypeProvider.notifier).state =
                                  value;
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _FilterDropdown(
                          label: 'File Type',
                          value: fileType,
                          items: AppConstants.fileTypes
                              .map((e) => DropdownMenuItem(
                                    value: e == 'All' ? '' : e.toLowerCase(),
                                    child: Text(e,
                                        style: const TextStyle(fontSize: 13)),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              ref.read(fileTypeProvider.notifier).state = value;
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _FilterDropdown(
                    label: 'Sort By',
                    value: sort,
                    isExpanded: true,
                    items: AppConstants.sortOptions.entries
                        .map((e) => DropdownMenuItem(
                              value: e.value,
                              child: Text(e.key,
                                  style: const TextStyle(fontSize: 13)),
                            ))
                        .toList(),
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(sortProvider.notifier).state = value;
                      }
                    },
                  ),
                ],
              ),
            ),
          const Divider(height: 1),
          Expanded(
            child: searchResults.when(
              data: (books) {
                if (books.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_rounded,
                            size: 64, color: colorScheme.onSurfaceVariant),
                        const SizedBox(height: 16),
                        Text(
                          'Search for books to get started',
                          style: TextStyle(
                            fontSize: 16,
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: books.length,
                  itemBuilder: (context, index) {
                    final book = books[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: BookCard(
                        book: book,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => BookDetailsPage(book: book),
                            ),
                          );
                        },
                      ),
                    );
                  },
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(),
              ),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline_rounded,
                        size: 48, color: colorScheme.error),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load results',
                      style: TextStyle(
                        fontSize: 16,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: _onSearch,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterDropdown extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.isExpanded = false,
  });

  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isDense: true,
          isExpanded: isExpanded,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
