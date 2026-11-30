import 'dart:convert';

import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';

/// Wire format of the prayer list file in Drive. Bump
/// [prayerSyncSchemaVersion] only for changes older app versions cannot
/// read; they then leave the file alone instead of overwriting it.
const int prayerSyncSchemaVersion = 1;

String encodePrayerSyncDoc(List<PrayerItem> items) => jsonEncode({
  'schema': prayerSyncSchemaVersion,
  'items': [for (final item in items) item.toJson()],
});

/// The outcome of reading a prayer list file.
sealed class PrayerSyncDoc {
  const PrayerSyncDoc();
}

/// A readable file. Individual bad entries have been skipped.
class PrayerSyncDocItems extends PrayerSyncDoc {
  const PrayerSyncDocItems(this.items);
  final List<PrayerItem> items;
}

/// Written by a newer app version in a format this one cannot read.
class PrayerSyncDocTooNew extends PrayerSyncDoc {
  const PrayerSyncDocTooNew();
}

/// Not a prayer list at all (damaged or truncated).
class PrayerSyncDocCorrupt extends PrayerSyncDoc {
  const PrayerSyncDocCorrupt();
}

PrayerSyncDoc decodePrayerSyncDoc(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const PrayerSyncDocCorrupt();
    final schema = decoded['schema'];
    if (schema is int && schema > prayerSyncSchemaVersion) {
      return const PrayerSyncDocTooNew();
    }
    final items = decoded['items'];
    if (items is! List) return const PrayerSyncDocCorrupt();
    return PrayerSyncDocItems([
      for (final entry in items)
        if (PrayerItem.tryFromJson(entry) case final item?) item,
    ]);
  } on FormatException {
    return const PrayerSyncDocCorrupt();
  }
}
