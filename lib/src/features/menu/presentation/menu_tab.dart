import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// The "Extras" tab: Notes, Prayer List and other extras. About, Help and the
/// source link live in Settings.
class MenuTab extends ConsumerWidget {
  const MenuTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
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
          onTap: () => context.push('/home/prayer-list'),
        ),

        // Memory game
        ListTile(
          leading: const Icon(Icons.psychology_outlined),
          title: Text(t.menuMemoryGame),
          onTap: () => context.go('/home/memory'),
        ),

        // Verse of the Day
        ListTile(
          leading: const Icon(Icons.auto_stories),
          title: Text(t.menuVersesOfTheDay),
          onTap: () => context.push('/home/verse-of-the-day'),
        ),
      ],
    );
  }
}
