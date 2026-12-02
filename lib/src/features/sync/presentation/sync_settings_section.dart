import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/presentation/sync_choices_screen.dart';
import 'package:basic_bible/src/widgets/legal_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// "Sync" area for the settings screen: sign in with Google, sync now,
/// last-synced time, sign out. Notes sync to the hidden app-data area of the
/// user's own Google Drive.
class SyncSettingsSection extends ConsumerWidget {
  const SyncSettingsSection({super.key});

  String _formatLastSynced(AppLocalizations l10n, DateTime time) {
    final delta = DateTime.now().difference(time);
    if (delta.inMinutes < 1) return l10n.syncJustNow;
    if (delta.inHours < 1) return l10n.syncMinutesAgo(delta.inMinutes);
    if (delta.inDays < 1) return l10n.syncHoursAgo(delta.inHours);
    return '${time.year}-${time.month.toString().padLeft(2, '0')}-'
        '${time.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final auth = ref.watch(googleAuthServiceProvider);
    final sync = ref.watch(syncControllerProvider);
    final syncMode = ref.watch(syncModeProvider);
    final controller = ref.read(syncControllerProvider.notifier);
    final syncModeController = ref.read(syncModeProvider.notifier);

    final children = <Widget>[
      Text(
        l10n.syncTitle,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),
    ];

    if (!auth.isSupported) {
      children.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(l10n.syncUnavailableOnWeb),
          subtitle: Text(l10n.syncUnavailableOnWebHint),
          enabled: false,
        ),
      );
    } else if (!auth.isConfigured) {
      children.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(l10n.syncNotConfigured),
          subtitle: Text(l10n.syncNotConfiguredHint),
          enabled: false,
        ),
      );
    } else if (!sync.isSignedIn) {
      children.add(
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.cloud_outlined),
          title: Text(l10n.syncSignInTitle),
          subtitle: Text(l10n.syncSignInSubtitle),
          onTap: sync.isSyncing ? null : controller.signIn,
        ),
      );
      children.add(
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => openPrivacyPolicy(context),
            child: Text(l10n.privacyPolicyTitle),
          ),
        ),
      );
    } else {
      children.addAll([
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.syncModeTitle),
          subtitle: Text(l10n.syncModeDescription),
        ),
        SegmentedButton<SyncMode>(
          segments: [
            ButtonSegment(
              value: SyncMode.automatic,
              icon: const Icon(Icons.auto_awesome_motion_outlined),
              label: Text(l10n.syncModeAutomatic),
            ),
            ButtonSegment(
              value: SyncMode.manual,
              icon: const Icon(Icons.touch_app_outlined),
              label: Text(l10n.syncModeManual),
            ),
          ],
          selected: {syncMode},
          onSelectionChanged: (selection) {
            if (selection.isEmpty) return;
            syncModeController.setMode(selection.first);
          },
        ),
        const SizedBox(height: 4),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.checklist),
          title: Text(l10n.syncChooseTitle),
          subtitle: Text(
            syncChoicesSummary(l10n, ref.watch(syncChoicesProvider)),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push(SyncChoicesScreen.routePath),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.cloud_done_outlined),
          title: Text(sync.account!.email),
          subtitle: Text(
            sync.isSyncing
                ? l10n.syncSyncing
                : sync.needsReconnect
                ? l10n.syncReconnectHint
                : sync.lastSyncedAt == null
                ? l10n.syncNotSyncedYet
                : l10n.syncLastSynced(
                    _formatLastSynced(l10n, sync.lastSyncedAt!),
                  ),
          ),
          trailing: sync.isSyncing
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
        ),
        Wrap(
          spacing: 10,
          children: [
            FilledButton.tonal(
              onPressed: sync.isSyncing
                  ? null
                  : () => controller.triggerSync(interactive: true),
              child: Text(l10n.syncNowAction),
            ),
            TextButton(
              onPressed: sync.isSyncing ? null : controller.signOut,
              child: Text(l10n.signOutAction),
            ),
          ],
        ),
      ]);
    }

    if (sync.phase == SyncPhase.error && sync.errorMessage != null) {
      children.add(
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            sync.errorMessage!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}
