import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/platform/runtime_support.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:basic_bible/src/widgets/legal_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// First visit to the web app: offers Google Drive sync once, explaining why.
///
/// Web only for now: notes there live in the browser and are lost when its
/// data is cleared, so sync matters most. To be replaced by an intro screen
/// for every platform.
const webSyncIntroSeenKey = 'webSyncIntroSeen';

/// Whether to offer sync: on the web, sync available, never signed in, and
/// not offered before.
bool shouldOfferWebSync(WidgetRef ref, {bool? isWeb}) {
  if (!(isWeb ?? isWebRuntime)) return false;
  final prefs = ref.read(sharedPreferencesProvider);
  if (prefs.getBool(webSyncIntroSeenKey) ?? false) return false;
  final auth = ref.read(googleAuthServiceProvider);
  if (!auth.isSupported || !auth.isConfigured) return false;
  return !ref.read(syncControllerProvider.notifier).hasSignedIn;
}

/// Shows the offer when [shouldOfferWebSync] allows. Call after the home
/// screen's first frame. However it is closed, it is not shown again.
Future<void> maybeOfferWebSync(
  BuildContext context,
  WidgetRef ref, {
  bool? isWeb,
}) async {
  if (!shouldOfferWebSync(ref, isWeb: isWeb)) return;
  final signIn = await showDialog<bool>(
    context: context,
    builder: (_) => const WebSyncIntroDialog(),
  );
  await ref.read(sharedPreferencesProvider).setBool(webSyncIntroSeenKey, true);
  if (signIn != true || !context.mounted) return;

  await ref.read(syncControllerProvider.notifier).signIn();
  if (!context.mounted) return;
  final state = ref.read(syncControllerProvider);
  final message = state.account != null
      ? AppLocalizations.of(context)!.syncSignedInAs(state.account!.email)
      : state.errorMessage;
  if (message != null) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class WebSyncIntroDialog extends StatelessWidget {
  const WebSyncIntroDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return AlertDialog(
      icon: const Icon(Icons.cloud_sync_outlined),
      title: Text(t.webSyncIntroTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.webSyncIntroWhy),
            const SizedBox(height: 12),
            Text(t.webSyncIntroPrivacy),
            const SizedBox(height: 12),
            Text(
              t.webSyncIntroLater,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: () => openPrivacyPolicy(context),
                child: Text(t.privacyPolicyTitle),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(t.notNowAction),
        ),
        FilledButton(
          // Sign-in starts from this tap (browsers only allow Google's popup
          // straight after a click), so it runs as soon as the dialog closes.
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(t.syncSignInTitle),
        ),
      ],
    );
  }
}
