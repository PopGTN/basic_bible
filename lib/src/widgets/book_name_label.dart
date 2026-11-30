import 'package:basic_bible/src/models/bible_models.dart';
import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';

/// A book's name following the "Book names" setting. When the setting shows
/// both, the app-language name appears in brackets underneath (#99).
class BookNameLabel extends StatelessWidget {
  const BookNameLabel({super.key, required this.book, this.style});

  final BibleBook book;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final name = preferredBookName(book);
    final secondary = secondaryBookName(book);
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
