import 'package:basic_bible/src/utils/reference_utils.dart';
import 'package:flutter/material.dart';

/// "Genesis 3" on one line. If space runs out only the book name is cut
/// short ("Das erste Buch… 3"), so the chapter number always stays visible.
class ChapterReferenceText extends StatelessWidget {
  const ChapterReferenceText({
    super.key,
    required this.bookName,
    required this.chapterNumber,
    this.style,
  });

  final String bookName;
  final int chapterNumber;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final book = Text(
      bookName,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
    // Front-matter pages have no chapter number to show.
    if (isFrontMatterChapter(chapterNumber)) return book;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(child: book),
        Text(' $chapterNumber', maxLines: 1, style: style),
      ],
    );
  }
}
