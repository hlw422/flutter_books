import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:flutter_open_lib/core/constants/app_constants.dart';
import 'package:flutter_open_lib/features/settings/domain/usecases/manage_settings.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(manageSettingsProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: colorScheme.surface,
      ),
      body: ListView(
        children: [
          _SectionHeader(title: 'Appearance'),
          _ThemeTile(
            currentMode: themeMode,
            onChanged: (mode) async {
              await settings.setThemeMode(mode);
              ref.read(themeModeProvider.notifier).state = mode;
            },
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Library'),
          _SwitchTile(
            icon: Icons.grid_view,
            title: 'Grid View',
            subtitle: 'Show books as grid instead of list',
            value: settings.getLibraryViewGrid(),
            onChanged: (value) async {
              await settings.setLibraryViewGrid(value);
            },
          ),
          _DropdownTile(
            icon: Icons.sort,
            title: 'Default Sort',
            value: _sortLabel(settings.getDefaultSort()),
            items: const {
              '': 'Date Added (Newest)',
              'date_added_asc': 'Date Added (Oldest)',
              'title_asc': 'Title A-Z',
              'title_desc': 'Title Z-A',
              'author_asc': 'Author',
            },
            onChanged: (value) async {
              await settings.setDefaultSort(value ?? '');
            },
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Search Defaults'),
          _DropdownTile(
            icon: Icons.category,
            title: 'Content Type',
            value: _contentTypeLabel(settings.getDefaultContentType()),
            items: AppConstants.contentTypes,
            onChanged: (value) async {
              await settings.setDefaultContentType(value ?? '');
            },
          ),
          _DropdownTile(
            icon: Icons.file_present,
            title: 'File Type',
            value: settings.getDefaultFileType().isEmpty
                ? 'All'
                : settings.getDefaultFileType().toUpperCase(),
            items: {
              for (final type in AppConstants.fileTypes)
                type == 'All' ? '' : type.toLowerCase(): type,
            },
            onChanged: (value) async {
              await settings.setDefaultFileType(value ?? '');
            },
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Data'),
          ListTile(
            leading: Icon(Icons.delete_sweep, color: colorScheme.error),
            title: Text(
              'Clear All Data',
              style: TextStyle(color: colorScheme.error),
            ),
            subtitle: const Text('Remove all preferences and reset to defaults'),
            onTap: () => _confirmClear(context, ref, settings),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  String _sortLabel(String value) {
    return switch (value) {
      'date_added_asc' => 'Date Added (Oldest)',
      'title_asc' => 'Title A-Z',
      'title_desc' => 'Title Z-A',
      'author_asc' => 'Author',
      _ => 'Date Added (Newest)',
    };
  }

  String _contentTypeLabel(String value) {
    return AppConstants.contentTypes.entries
        .where((e) => e.value == value)
        .map((e) => e.key)
        .firstOrNull ?? 'All';
  }

  void _confirmClear(
    BuildContext context,
    WidgetRef ref,
    ManageSettings settings,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'This will reset all preferences to their defaults. '
          'Downloaded books will not be affected.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await settings.clearAll();
              ref.read(themeModeProvider.notifier).state =
                  settings.getThemeMode();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Settings cleared')),
                );
              }
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.currentMode,
    required this.onChanged,
  });

  final ThemeMode currentMode;
  final ValueChanged<ThemeMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(
            value: ThemeMode.system,
            label: Text('System'),
            icon: Icon(Icons.brightness_auto),
          ),
          ButtonSegment(
            value: ThemeMode.light,
            label: Text('Light'),
            icon: Icon(Icons.light_mode),
          ),
          ButtonSegment(
            value: ThemeMode.dark,
            label: Text('Dark'),
            icon: Icon(Icons.dark_mode),
          ),
        ],
        selected: {currentMode},
        onSelectionChanged: (selected) => onChanged(selected.first),
      ),
    );
  }
}

class _SwitchTile extends StatelessWidget {
  const _SwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
    );
  }
}

class _DropdownTile extends StatelessWidget {
  const _DropdownTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: DropdownButton<String>(
        value: items.containsValue(value) ? value : items.values.first,
        underline: const SizedBox.shrink(),
        items: items.entries
            .map((e) => DropdownMenuItem(
                  value: e.value,
                  child: Text(e.key),
                ))
            .toList(),
        onChanged: onChanged,
      ),
    );
  }
}
