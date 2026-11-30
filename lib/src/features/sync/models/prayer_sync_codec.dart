import 'dart:convert';

import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';

/// Wire format of the prayer list file in Drive. Bump
/// [prayerSyncSchemaVersion] when the shape changes; readers must keep
/// accepting older versions.
const int prayerSyncSchemaVersion = 1;

String encodePrayerSyncDoc(List<PrayerItem> items) => jsonEncode({
  'schema': prayerSyncSchemaVersion,
  'items': [for (final item in items) item.toJson()],
});

/// Parses a prayer list file. Returns null when the document as a whole is
/// unusable (so a bad file is reported, never "merged" and then overwritten);
/// individual bad entries are skipped.
List<PrayerItem>? decodePrayerSyncDoc(String raw) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map || decoded['items'] is! List) return null;
    return [
      for (final entry in decoded['items'] as List)
        if (PrayerItem.tryFromJson(entry) case final item?) item,
    ];
  } catch (_) {
    return null;
  }
}
