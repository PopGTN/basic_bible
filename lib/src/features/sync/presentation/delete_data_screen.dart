import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/sync/application/app_data_eraser.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/features/sync/presentation/sync_choices_screen.dart';
import 'package:basic_bible/src/utils/readable_colors.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// "Delete your data": pick the kinds of data and where to delete them —
/// this device, Google Drive, or both. Works signed out too (this device
/// only).
class DeleteDataScreen extends ConsumerStatefulWidget {
  const DeleteDataScreen({super.key});

  static const routePath = '/home/settings/delete-data';

  @override
  ConsumerState<DeleteDataScreen> createState() => _DeleteDataScreenState();
}

class _DeleteDataScreenState extends ConsumerState<DeleteDataScreen> {
  final Set<SyncDataType> _selected = {};
  DeleteWhere? _where;
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final sync = ref.watch(syncControllerProvider);
    final canUseDrive = sync.isSignedIn;
    final where = canUseDrive
        ? (_where ?? DeleteWhere.both)
        : DeleteWhere.device;
    final canDelete = _selected.isNotEmpty && !_busy && !sync.isSyncing;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(fallbackRoute: '/home/settings'),
        title: Text(t.deleteDataTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          _SectionLabel(t.deleteDataWhat),
          for (final type in deletableDataTypes)
            CheckboxListTile(
              title: Text(syncDataTypeTitle(t, type)),
              subtitle: switch (type) {
                SyncDataType.hymnBooks => Text(t.deleteDataHymnBooksHint),
                SyncDataType.settings => Text(t.deleteDataSettingsHint),
                SyncDataType.memoryVerses => Text(
                  t.deleteDataMemoryVersesHint,
                ),
                _ => null,
              },
              value: _selected.contains(type),
              onChanged: _busy
                  ? null
                  : (on) => setState(
                      () => on == true
                          ? _selected.add(type)
                          : _selected.remove(type),
                    ),
            ),
          const SizedBox(height: 8),
          _SectionLabel(t.deleteDataWhere),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<DeleteWhere>(
              segments: [
                ButtonSegment(
                  value: DeleteWhere.device,
                  icon: const Icon(Icons.phone_android),
                  label: Text(t.deleteDataOnDevice),
                ),
                ButtonSegment(
                  value: DeleteWhere.drive,
                  icon: const Icon(Icons.cloud_outlined),
                  label: Text(t.deleteDataOnDrive),
                  enabled: canUseDrive,
                ),
                ButtonSegment(
                  value: DeleteWhere.both,
                  label: Text(t.deleteDataBoth),
                  enabled: canUseDrive,
                ),
              ],
              selected: {where},
              onSelectionChanged: _busy
                  ? null
                  : (selection) => setState(() => _where = selection.first),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(
              canUseDrive ? _explain(t, where) : t.deleteDataSignedOutHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
              ),
              icon: _busy
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_forever_outlined),
              label: Text(t.deleteDataAction),
              onPressed: canDelete ? () => _confirmAndDelete(where) : null,
            ),
          ),
        ],
      ),
    );
  }

  String _explain(AppLocalizations t, DeleteWhere where) => switch (where) {
    DeleteWhere.device => t.deleteDataOnDeviceHint,
    DeleteWhere.drive => t.deleteDataOnDriveHint,
    DeleteWhere.both => t.deleteDataBothHint,
  };

  Future<void> _confirmAndDelete(DeleteWhere where) async {
    final t = AppLocalizations.of(context)!;
    final place = switch (where) {
      DeleteWhere.device => t.deleteDataOnDevice,
      DeleteWhere.drive => t.deleteDataOnDrive,
      DeleteWhere.both => t.deleteDataBoth,
    };
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.deleteDataConfirmTitle),
        content: Text(
          t.deleteDataConfirmBody(
            [
              for (final type in deletableDataTypes)
                if (_selected.contains(type)) syncDataTypeTitle(t, type),
            ].join(', '),
            place,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          FilledButton.tonal(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(t.deleteDataAction),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(appDataEraserProvider).erase({..._selected}, where);
      if (!mounted) return;
      setState(_selected.clear);
      messenger.showSnackBar(SnackBar(content: Text(t.deleteDataDone)));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(t.deleteDataFailed('$e'))));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: Theme.of(context).colorScheme.readablePrimary,
      ),
    ),
  );
}
