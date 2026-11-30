import 'package:basic_bible/src/features/auth/application/view_models/auth_view_model.dart';
import 'package:basic_bible/src/features/settings/application/view_models/app_launch_preferences_view_models.dart';
import 'package:basic_bible/src/widgets/app_about.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class MenuTab extends ConsumerWidget {
  const MenuTab({super.key});

  Future<void> _openLink(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;

    if (kIsWeb) {
      // On web, open in a new browser tab/window
      try {
        await launchUrlString(url, webOnlyWindowName: '_blank');
      } catch (_) {
        // ignore or log
      }
      return;
    }

    // On mobile/desktop, ask the OS to open the link in the external browser/app
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!ok) {
        // fallback to platform default behavior if external application failed
        await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
    } catch (_) {
      // ignore or log; you could show a snackbar if you pass BuildContext
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final requireDummyLogin = ref.watch(requireDummyLoginProvider);

    return ListView(
      padding: const EdgeInsets.all(8.0),
      children: [
        // Notes
        ListTile(
          leading: const Icon(Icons.note),
          title: Text(t.notesTitle),
          onTap: () => context.go('/home/notes'),
        ),

        // Prayer List
        ListTile(
          leading: const Icon(Icons.list_alt),
          title: Text(t.menuPrayerList),
          onTap: () => context.go('/coming-soon/prayer'),
        ),

        // Verse of the Day
        ListTile(
          leading: const Icon(Icons.auto_stories),
          title: Text(t.menuVersesOfTheDay),
          onTap: () => context.push('/home/verse-of-the-day'),
        ),

        const Divider(),

        // About
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: Text(t.about),
          onTap: () => showAppAbout(context),
        ),

        // //Donate
        // ListTile(
        //   leading: const Icon(Icons.help_outline),
        //   title: Text("Donate"),
        //   onTap: () => context.go('/coming-soon/donate'),
        // ),
        // Help
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: Text(t.menuHelp),
          onTap: () => context.go('/coming-soon/help'),
        ),

        // GitHub Repo
        ListTile(
          leading: const Icon(Icons.code),
          title: Text(t.menuGitHubRepository),
          onTap: () => _openLink("https://github.com/PopGTN/basic_bible"),
        ),

        const Divider(),
        // Language
        ListTile(
          leading: const Icon(Icons.language),
          title: Text(t.language),
          onTap: () => context.go('/coming-soon/language'),
        ),
        // Settings
        ListTile(
          leading: const Icon(Icons.settings),
          title: Text(t.settings),
          onTap: () => context.go('/home/settings'),
        ),

        const Divider(),

        if (requireDummyLogin)
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.redAccent),
            title: Text(
              t.logout,
              style: const TextStyle(color: Colors.redAccent),
            ),
            onTap: () {
              ref.read(authProvider.notifier).logout();
              // context.go('/login');
            },
          ),
      ],
    );
  }
}
