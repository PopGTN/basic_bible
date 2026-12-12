import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/app_info.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/prayer/presentation/prayer_backup_actions.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_overview_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/data/sync_usage.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/features/sync/presentation/delete_data_screen.dart';
import 'package:basic_bible/src/features/sync/presentation/notes_backup_tiles.dart';
import 'package:basic_bible/src/features/sync/presentation/sync_choices_screen.dart';
import 'package:basic_bible/src/features/sync/presentation/sync_settings_section.dart';
import 'package:basic_bible/src/platform/runtime_support.dart';
import 'package:basic_bible/src/utils/readable_colors.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Settings → Sync & Backup: sign-in and sync controls, what is synced and how
/// much space each kind of data uses on this device and in Google Drive, the
/// notes and prayer list backup tools, and "Delete your data".
class SyncBackupScreen extends ConsumerWidget {
  const SyncBackupScreen({super.key});

  /// The kinds of data this build shows. Hymn data only exists when the Hymns
  /// tab is on.
  static List<SyncDataType> get _types => [
    SyncDataType.notes,
    SyncDataType.prayerList,
    SyncDataType.settings,
    SyncDataType.readingPosition,
    if (kShowHymnsTab) ...[
      SyncDataType.hymnFavorites,
      SyncDataType.hymnBooks,
      SyncDataType.importedHymnBooks,
    ],
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final signedIn = ref.watch(
      syncControllerProvider.select((s) => s.isSignedIn),
    );
    final choices = ref.watch(syncChoicesProvider);
    final usage = ref.watch(syncUsageProvider);
    final report = usage.asData?.value;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/home'),
        title: const Text('Sync & Backup'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: SyncSettingsSection(),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  'What is synced',
                  style: theme.textTheme.titleLarge,
                ),
              ),
              TextButton(
                onPressed: () => context.push(SyncChoicesScreen.routePath),
                child: Text(t.syncChooseTitle),
              ),
            ],
          ),
          Text(
            signedIn
                ? 'Stored in a hidden app folder in your own Google Drive. '
                      'Only this app can see it.'
                : 'Sign in above to sync. Until then everything stays on '
                      'this device only.',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          for (final type in _types)
            _SyncCard(
              type: type,
              syncing: choices.isOn(type),
              signedIn: signedIn,
              cloud: report?.of(type),
              cloudLoading: usage.isLoading,
            ),
          if (signedIn)
            Card(
              child: ListTile(
                leading: const Icon(Icons.cloud_outlined),
                title: const Text('Total in Google Drive'),
                subtitle: usage.hasError
                    ? const Text('Could not read Drive usage. Try Sync now.')
                    : null,
                trailing: report != null
                    ? Text(
                        formatBytes(report.totalBytes),
                        style: theme.textTheme.labelLarge,
                      )
                    : usage.isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(t.deleteDataTitle),
              subtitle: Text(t.deleteDataEntrySubtitle),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(DeleteDataScreen.routePath),
            ),
          ),
        ],
      ),
    );
  }
}

class _SyncCard extends ConsumerWidget {
  const _SyncCard({
    required this.type,
    required this.syncing,
    required this.signedIn,
    required this.cloud,
    required this.cloudLoading,
  });

  final SyncDataType type;
  final bool syncing;
  final bool signedIn;
  final TypeUsage? cloud;
  final bool cloudLoading;

  IconData get _icon => switch (type) {
    SyncDataType.notes => Icons.sticky_note_2_outlined,
    SyncDataType.prayerList => Icons.volunteer_activism_outlined,
    SyncDataType.settings => Icons.tune_outlined,
    SyncDataType.readingPosition => Icons.bookmark_outline,
    SyncDataType.hymnFavorites => Icons.star_border,
    SyncDataType.hymnBooks => Icons.library_music_outlined,
    SyncDataType.importedHymnBooks => Icons.upload_file,
    SyncDataType.memoryVerses => Icons.psychology_outlined,
  };

  String? _local(WidgetRef ref) {
    switch (type) {
      case SyncDataType.notes:
        final notes = ref.watch(annotationStorageSummaryProvider).asData?.value;
        if (notes == null) return 'Calculating…';
        return '${notes.activeNotes} '
            '${notes.activeNotes == 1 ? 'note' : 'notes'}'
            ' • ${formatBytes(notes.databaseBytes)}';
      case SyncDataType.prayerList:
        final f = ref.watch(localSyncFactsProvider).prayer;
        return '${f.items} ${f.items == 1 ? 'prayer' : 'prayers'}'
            ' • ${formatBytes(f.bytes)}';
      case SyncDataType.settings:
        final f = ref.watch(localSyncFactsProvider).settings;
        return '${f.items} settings • ${formatBytes(f.bytes)}';
      case SyncDataType.readingPosition:
        return ref.watch(localSyncFactsProvider).positionLabel ??
            'Nothing read yet';
      case SyncDataType.memoryVerses:
        final count = ref.watch(memoryVersesProvider).length;
        return '$count ${count == 1 ? 'passage' : 'passages'}';
      case SyncDataType.hymnFavorites:
      case SyncDataType.hymnBooks:
      case SyncDataType.importedHymnBooks:
        return null;
    }
  }

  String _cloudText() {
    final usage = cloud;
    if (usage == null) return cloudLoading ? '…' : 'Nothing stored';
    if (usage.files == 0) return 'Nothing stored';
    final noun = type == SyncDataType.notes ? 'note' : null;
    final count = noun == null
        ? ''
        : '${usage.liveFiles} ${usage.liveFiles == 1 ? noun : '${noun}s'}'
              '${usage.deletedFiles > 0 ? ' + ${usage.deletedFiles} deletion markers' : ''}'
              ' • ';
    return '$count${formatBytes(usage.bytes)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final local = _local(ref);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_icon, color: theme.colorScheme.readablePrimary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    syncDataTypeTitle(t, type),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Text(
                  syncing ? 'Syncing' : 'Off on this device',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: syncing
                        ? theme.colorScheme.readablePrimary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (local != null) _Line('On this device', local),
            if (signedIn) _Line('In Google Drive', _cloudText()),
            if (type == SyncDataType.readingPosition)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Another device only offers to continue where you stopped; '
                  'it never jumps by itself.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (type == SyncDataType.prayerList) const _PrayerBackupRow(),
            if (type == SyncDataType.notes) const _NotesTools(),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 130,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}

/// Export and import of the prayer list (same actions as its own screen).
class _PrayerBackupRow extends ConsumerWidget {
  const _PrayerBackupRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(t.prayerBackupHint, style: Theme.of(context).textTheme.bodySmall),
        Wrap(
          spacing: 8,
          children: [
            if (!isWebRuntime)
              TextButton.icon(
                onPressed: () => PrayerBackupActions.export(context, ref),
                icon: const Icon(Icons.upload_file_outlined),
                label: Text(t.prayerBackupExport),
              ),
            TextButton.icon(
              onPressed: () => PrayerBackupActions.import(context, ref),
              icon: const Icon(Icons.download_outlined),
              label: Text(t.prayerBackupImport),
            ),
          ],
        ),
      ],
    );
  }
}

/// Export, import, clean up and reset: folded away so the page stays short.
class _NotesTools extends StatelessWidget {
  const _NotesTools();

  @override
  Widget build(BuildContext context) => Theme(
    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
    child: const ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: EdgeInsets.zero,
      leading: Icon(Icons.build_outlined),
      title: Text('Notes backup & tools'),
      subtitle: Text('Export, import, clean up or reset notes on this device'),
      children: [NotesBackupTiles(showStorage: false)],
    ),
  );
}
