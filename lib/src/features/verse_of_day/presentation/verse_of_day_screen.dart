import 'dart:async';

import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/reader/application/view_models/reader_session_view_models.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// One verse a day, chosen by the reader's local calendar date.
class VerseOfDayScreen extends ConsumerStatefulWidget {
  const VerseOfDayScreen({super.key});

  @override
  ConsumerState<VerseOfDayScreen> createState() => _VerseOfDayScreenState();
}

class _VerseOfDayScreenState extends ConsumerState<VerseOfDayScreen>
    with WidgetsBindingObserver {
  Timer? _midnightTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleMidnightRefresh();
  }

  /// If the screen stays open past midnight, switch to the new verse then.
  void _scheduleMidnightRefresh() {
    _midnightTimer?.cancel();
    final wait =
        timeUntilNextLocalDay(DateTime.now()) + const Duration(seconds: 1);
    _midnightTimer = Timer(wait, () {
      if (!mounted) return;
      setState(() {});
      _scheduleMidnightRefresh();
    });
  }

  /// Timers do not run while the app is suspended, so a screen left open
  /// overnight would still show yesterday's verse. Re-check on return.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) return;
    setState(() {});
    _scheduleMidnightRefresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _midnightTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy(VerseOfDay verse) async {
    final t = AppLocalizations.of(context)!;
    await Clipboard.setData(
      ClipboardData(
        text:
            '${verse.referenceLabel}\n${verse.text}\n'
            '(${verse.translationId.toUpperCase()})',
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(t.verseOfDayCopied)));
  }

  Future<void> _readInContext(VerseOfDay verse) async {
    await ref
        .read(readerLinkOpenerProvider)
        .open(
          ReaderDeepLink(
            reference: BibleReference(
              bookId: verse.entry.bookId,
              chapter: verse.entry.chapter,
              verse: verse.entry.firstVerse,
            ),
            translationId: verse.translationId,
          ),
        );
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final translationId = ref.watch(currentTranslationProvider);
    final verseAsync = ref.watch(
      verseOfDayProvider((
        translationId: translationId,
        year: now.year,
        month: now.month,
        day: now.day,
      )),
    );
    final dateLabel = DateFormat.MMMMEEEEd(
      Localizations.localeOf(context).toString(),
    ).format(now);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(t.verseOfDayTitle),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            dateLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          verseAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, stack) => _VerseMessage(t.verseOfDayLoadError),
            data: (verse) {
              if (verse == null) {
                return _VerseMessage(t.verseOfDayUnavailable);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.secondaryContainer,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            verse.text,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              height: 1.5,
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            '${verse.referenceLabel}  ·  '
                            '${verse.translationId.toUpperCase()}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colors.onSecondaryContainer,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: () => _readInContext(verse),
                    icon: const Icon(Icons.menu_book),
                    label: Text(t.verseOfDayReadInContext),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _copy(verse),
                    icon: const Icon(Icons.copy),
                    label: Text(t.verseOfDayCopy),
                  ),
                ],
              );
            },
          ),
        ],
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
