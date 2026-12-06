import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/features/verse_of_day/presentation/verse_of_day_card.dart';
import 'package:basic_bible/src/widgets/app_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

/// How many past days the "Previous days" list shows.
const int kVerseOfDayHistoryDays = 30;

/// How far back the arrows and the date picker go. A year covers every
/// verse in the list once.
const int kVerseOfDayMaxDaysBack = 366;

/// The Verse of the Day on its own page, with earlier days' verses.
///
/// Shows today's verse by default; the arrows, the calendar button and the
/// "Previous days" list pick an earlier day. Until one is picked the page
/// follows [localDateProvider], so it rolls over at midnight by itself.
class VerseOfDayScreen extends ConsumerStatefulWidget {
  const VerseOfDayScreen({super.key});

  @override
  ConsumerState<VerseOfDayScreen> createState() => _VerseOfDayScreenState();
}

class _VerseOfDayScreenState extends ConsumerState<VerseOfDayScreen> {
  final _scrollController = ScrollController();

  /// The day picked by the reader, or null to follow today.
  LocalDate? _picked;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _show(LocalDate date, LocalDate today) {
    setState(() => _picked = date == today ? null : date);
    if (_scrollController.hasClients && _scrollController.offset > 0) {
      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _pickDate(LocalDate shown, LocalDate today) async {
    final oldest = addDays(today, -kVerseOfDayMaxDaysBack);
    final chosen = await showDatePicker(
      context: context,
      initialDate: DateTime(shown.year, shown.month, shown.day),
      firstDate: DateTime(oldest.year, oldest.month, oldest.day),
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (chosen == null || !mounted) return;
    _show((year: chosen.year, month: chosen.month, day: chosen.day), today);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final today = ref.watch(localDateProvider);
    // A picked day stays put; a stale pick from the future (after the clock
    // was moved back) falls back to today.
    final picked = _picked;
    final shown = picked != null && daysBetween(picked, today) > 0
        ? picked
        : today;
    final daysBack = daysBetween(shown, today);
    final verseAsync = ref.watch(verseOfDayOnProvider(shown));

    // Header rows, then one row per past day. Built lazily, so only the
    // days on screen read their chapter.
    const headerCount = 3;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(t.verseOfDayTitle),
        actions: [
          IconButton(
            tooltip: t.verseOfDayPickDate,
            icon: const Icon(Icons.calendar_month),
            onPressed: () => _pickDate(shown, today),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            itemCount: headerCount + kVerseOfDayHistoryDays,
            itemBuilder: (context, index) => switch (index) {
              0 => _DayStepper(
                label: _dayLabel(context, shown, daysBack),
                onPrevious: daysBack < kVerseOfDayMaxDaysBack
                    ? () => _show(addDays(shown, -1), today)
                    : null,
                onNext: daysBack > 0
                    ? () => _show(addDays(shown, 1), today)
                    : null,
              ),
              1 => verseAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 48),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (error, stack) => _VerseMessage(t.verseOfDayLoadError),
                data: (verse) => verse == null
                    ? _VerseMessage(
                        daysBack == 0
                            ? t.verseOfDayUnavailable
                            : t.verseOfDayDayUnavailable,
                      )
                    : VerseOfDayCard(verse: verse),
              ),
              2 => Padding(
                padding: const EdgeInsets.fromLTRB(4, 24, 4, 4),
                child: Text(
                  t.verseOfDayPreviousDays,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _ => () {
                final date = addDays(today, -(index - headerCount + 1));
                return _PastVerseTile(
                  date: date,
                  selected: date == shown,
                  onTap: () => _show(date, today),
                );
              }(),
            },
          ),
        ),
      ),
    );
  }
}

/// "Today", "Yesterday" or the full date, e.g. "Friday, December 4".
String _dayLabel(BuildContext context, LocalDate date, int daysBack) {
  final t = AppLocalizations.of(context)!;
  final full = DateFormat.MMMMEEEEd(
    Localizations.localeOf(context).toString(),
  ).format(DateTime(date.year, date.month, date.day));
  return switch (daysBack) {
    0 => '${t.verseOfDayToday} · $full',
    1 => '${t.verseOfDayYesterday} · $full',
    _ => full,
  };
}

class _DayStepper extends StatelessWidget {
  const _DayStepper({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          IconButton(
            tooltip: t.verseOfDayPreviousDay,
            onPressed: onPrevious,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          IconButton(
            tooltip: t.verseOfDayNextDay,
            onPressed: onNext,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

/// One earlier day: its date, reference and the start of the verse.
class _PastVerseTile extends ConsumerWidget {
  const _PastVerseTile({
    required this.date,
    required this.selected,
    required this.onTap,
  });

  final LocalDate date;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final day = DateTime(date.year, date.month, date.day);
    final verse = ref.watch(verseOfDayOnProvider(date));
    final loaded = verse.asData?.value;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      selected: selected,
      selectedTileColor: theme.colorScheme.secondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: SizedBox(
        width: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat.MMM(locale).format(day),
              maxLines: 1,
              style: theme.textTheme.labelSmall,
            ),
            Text(
              '${date.day}',
              maxLines: 1,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
      title: Text(
        loaded?.referenceLabel ?? DateFormat.EEEE(locale).format(day),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        switch (verse) {
          AsyncData(value: final v?) => v.text,
          AsyncLoading() => '…',
          _ => t.verseOfDayDayUnavailable,
        },
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: onTap,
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
