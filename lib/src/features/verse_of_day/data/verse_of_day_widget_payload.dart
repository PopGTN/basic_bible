import 'dart:convert';

/// What the home-screen widget shows for one day.
///
/// The app writes several days at once (see [encodeWidgetPayload]) so the
/// native widget can roll over at midnight by itself, without the app
/// running, the same way YouVersion's widget does.
class WidgetVerse {
  const WidgetVerse({
    required this.year,
    required this.month,
    required this.day,
    required this.text,
    required this.reference,
    required this.translation,
  });

  final int year;
  final int month;
  final int day;
  final String text;

  /// Display reference, e.g. "John 3:16".
  final String reference;

  /// Display abbreviation, e.g. "KJV".
  final String translation;

  /// `yyyy-MM-dd`, the key the native widget looks today up by. Android
  /// formats its own date the same way (`VerseOfDayWidgetProvider.kt`).
  String get dateKey =>
      '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  Map<String, Object> toJson() => {
    'date': dateKey,
    'text': text,
    'reference': reference,
    'translation': translation,
  };
}

/// Bump only for a change old widgets cannot read; the native side ignores a
/// payload with a version it does not know.
const int kWidgetPayloadVersion = 1;

/// The JSON the native widget reads. Deterministic for the same input (no
/// timestamps), so the app can compare it with what it saved last time and
/// skip a needless widget refresh.
String encodeWidgetPayload(List<WidgetVerse> verses) => jsonEncode({
  'version': kWidgetPayloadVersion,
  'verses': [for (final verse in verses) verse.toJson()],
});

/// Path the widget opens: `basicbible://app/verse-of-the-day`.
///
/// Flutter drops the host of a custom-scheme link on Android, so the router
/// may see only `/verse-of-the-day`; this accepts both forms.
const String kVerseOfDayLinkPath = 'verse-of-the-day';

bool isVerseOfDayLink(Uri uri) {
  final segments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
  return segments.length == 1 && segments.single == kVerseOfDayLinkPath;
}
