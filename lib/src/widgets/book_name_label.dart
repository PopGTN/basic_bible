import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A book's short name ([shortBookName]) for the reference screen, with the
/// app-language name in brackets underneath when the current translation is
/// in another language than the app (#99).
class BookNameLabel extends ConsumerWidget {
  const BookNameLabel({super.key, required this.book, this.style});

  final BibleBook book;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = shortBookName(book);
    final secondary = secondaryBookName(
      book,
      translationLanguage: ref.watch(
        currentTranslationInfoProvider.select((t) => t?.language),
      ),
    );
    if (secondary == null) return Text(name, style: style);

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: style),
        Text(
          '($secondary)',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
