import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';

class ComingSoonScreen extends StatelessWidget {
  final String featureKey;

  const ComingSoonScreen({super.key, required this.featureKey});

  String _titleFor(AppLocalizations t) {
    return switch (featureKey.toLowerCase()) {
      'notes' => t.notesTitle,
      'prayer' => t.menuPrayerList,
      'verses' => t.menuVersesOfTheDay,
      'about' => t.about,
      'donate' => t.menuDonate,
      'help' => t.menuHelp,
      'language' => t.language,
      _ => _humanize(t),
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final title = _titleFor(t);

    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction_outlined, size: 56),
              const SizedBox(height: 16),
              Text(
                t.comingSoonTitle(title),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                t.comingSoonBody,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _humanize(AppLocalizations t) {
    final value = featureKey;
    if (value.isEmpty) return t.comingSoonFeatureFallback;
    final normalized = value.replaceAll('-', ' ').replaceAll('_', ' ');
    return normalized[0].toUpperCase() + normalized.substring(1);
  }
}
