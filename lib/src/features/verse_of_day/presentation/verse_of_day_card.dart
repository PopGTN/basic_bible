import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/home/application/view_models/reader_link_opener.dart';
import 'package:basic_bible/src/features/reader/models/reader_deep_link.dart';
import 'package:basic_bible/src/features/verse_of_day/application/verse_of_day_view_model.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

/// The big Verse of the Day card, shared by the Home tab and the full screen.
///
/// Shows the verse and reference on a theme-coloured gradient, with Read,
/// Copy and Share. Give [onTap] to make the verse itself tappable (the Home
/// tab uses it to open the full screen).
class VerseOfDayCard extends ConsumerWidget {
  const VerseOfDayCard({super.key, required this.verse, this.onTap});

  final VerseOfDay verse;
  final VoidCallback? onTap;

  Future<void> _copy(BuildContext context) async {
    final message = AppLocalizations.of(context)!.verseOfDayCopied;
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: verse.shareText));
    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _share(BuildContext buttonContext) {
    final box = buttonContext.findRenderObject() as RenderBox?;
    return Share.share(
      verse.shareText,
      sharePositionOrigin: box == null
          ? null
          : box.localToGlobal(Offset.zero) & box.size,
    );
  }

  Future<void> _readInContext(BuildContext context, WidgetRef ref) async {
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
    if (context.mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final onCard = colors.onPrimaryContainer;

    // The visible text is read as it is; a separate label here would make a
    // screen reader say the whole verse twice.
    return Semantics(
      container: true,
      child: Material(
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                colors.primaryContainer,
                Color.lerp(
                  colors.primaryContainer,
                  colors.tertiaryContainer,
                  0.7,
                )!,
              ],
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.auto_stories, size: 18, color: onCard),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          t.verseOfDayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: onCard,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    verse.text,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      height: 1.45,
                      color: onCard,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '${verse.referenceLabel}  ·  '
                    '${verse.translationId.toUpperCase()}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: onCard,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Takes the room the two icons leave and shortens its
                      // label if needed, so a long translation or a large
                      // system text size cannot overflow the card.
                      Expanded(
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: onCard,
                            ),
                            onPressed: () => _readInContext(context, ref),
                            icon: const Icon(Icons.menu_book),
                            label: Text(
                              t.verseOfDayReadInContext,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        color: onCard,
                        tooltip: t.verseOfDayCopy,
                        onPressed: () => _copy(context),
                        icon: const Icon(Icons.copy),
                      ),
                      // Its own context, so the share sheet can anchor to
                      // this button: iPad requires an origin and throws
                      // without one.
                      Builder(
                        builder: (buttonContext) => IconButton(
                          color: onCard,
                          tooltip: t.verseOfDayShare,
                          onPressed: () => _share(buttonContext),
                          icon: const Icon(Icons.ios_share),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
