import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/presentation/verse_of_day_card.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// Today's verse on its own page. The date and the verse follow
/// [localDateProvider], so they roll over at midnight by themselves.
class VerseOfDayScreen extends ConsumerWidget {
  const VerseOfDayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final date = ref.watch(localDateProvider);
    final verseAsync = ref.watch(todaysVerseProvider);
    final dateLabel = DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).toString(),
    ).format(DateTime(date.year, date.month, date.day));
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(t.verseOfDayTitle),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                dateLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              verseAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) => _VerseMessage(t.verseOfDayLoadError),
                data: (verse) => verse == null
                    ? _VerseMessage(t.verseOfDayUnavailable)
                    : VerseOfDayCard(verse: verse),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VerseMessage extends StatelessWidget {
  const _VerseMessage(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Text(message, textAlign: TextAlign.center),
    );
  }
}
