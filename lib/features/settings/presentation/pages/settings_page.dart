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
          _SectionHeader(title: 'Reading Preferences'),
          _SliderTile(
            icon: Icons.format_size,
            title: 'Font Size',
            value: settings.getFontSize(),
            min: 10,
            max: 32,
            divisions: 22,
            suffix: 'px',
            onChanged: (value) async {
              await settings.setFontSize(value);
            },
          ),
          _SliderTile(
            icon: Icons.format_line_spacing,
            title: 'Line Spacing',
            value: settings.getLineSpacing(),
            min: 1.0,
            max: 3.0,
            divisions: 20,
            suffix: 'x',
            onChanged: (value) async {
              await settings.setLineSpacing(value);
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
            value: settings.getDefaultSort(),
            items: const {
              'Date Added (Newest)': '',
              'Date Added (Oldest)': 'date_added_asc',
              'Title A-Z': 'title_asc',
              'Title Z-A': 'title_desc',
              'Author': 'author_asc',
            },
            onChanged: (value) async {
              await settings.setDefaultSort(value ?? '');
            },
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Storage'),
          ListTile(
            leading: const Icon(Icons.folder),
            title: const Text('Storage Path'),
            subtitle: Text(
              settings.getStoragePath() ?? 'Default',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _pickStoragePath(context, settings),
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Browser Options'),
          _TextTile(
            icon: Icons.language,
            title: 'User Agent',
            value: settings.getUserAgent(),
            onSubmitted: (value) async {
              await settings.setUserAgent(value);
            },
          ),
          _TextTile(
            icon: Icons.cookie,
            title: 'Cookie',
            value: settings.getCookie() ?? '',
            onSubmitted: (value) async {
              await settings.setCookie(value);
            },
          ),
          const Divider(height: 1),
          _SectionHeader(title: 'Search Defaults'),
          _DropdownTile(
            icon: Icons.category,
            title: 'Content Type',
            value: settings.getDefaultContentType(),
            items: AppConstants.contentTypes,
            onChanged: (value) async {
              await settings.setDefaultContentType(value ?? '');
            },
          ),
          _DropdownTile(
            icon: Icons.file_present,
            title: 'File Type',
            value: settings.getDefaultFileType(),
            items: {
              for (final type in AppConstants.fileTypes)
                type: type == 'All' ? '' : type.toLowerCase(),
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

  Future<void> _pickStoragePath(
    BuildContext context,
    ManageSettings settings,
  ) async {
    final controller = TextEditingController(text: settings.getStoragePath() ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Storage Path'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Enter storage path or leave empty for default',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (result != null) {
      await settings.setStoragePath(result);
    }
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
    final safeValue = items.containsValue(value) ? value : items.values.first;
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: DropdownButton<String>(
        value: safeValue,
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

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.suffix,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String suffix;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        divisions: divisions,
        label: '${value.toStringAsFixed(1)}$suffix',
        onChanged: onChanged,
      ),
      trailing: Text(
        '${value.toStringAsFixed(1)}$suffix',
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}

class _TextTile extends StatelessWidget {
  const _TextTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onSubmitted,
  });

  final IconData icon;
  final String title;
  final String value;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(
        value.isEmpty ? 'Default' : value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: const Icon(Icons.edit),
      onTap: () async {
        final controller = TextEditingController(text: value);
        final result = await showDialog<String>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(title),
            content: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: 'Enter $title',
                border: const OutlineInputBorder(),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, controller.text),
                child: const Text('Save'),
              ),
            ],
          ),
        );
        if (result != null) {
          onSubmitted(result);
        }
      },
    );
  }
}
