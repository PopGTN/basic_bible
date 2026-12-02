import 'dart:convert';

/// One synced setting: the value as SharedPreferences stores it (`bool`,
/// `int`, `double`, `String` or `List<String>`) and when it last changed
/// (ms since epoch).
class SettingEntry {
  const SettingEntry(this.value, this.changedAt);

  final Object value;
  final int changedAt;

  @override
  bool operator ==(Object other) =>
      other is SettingEntry &&
      other.changedAt == changedAt &&
      settingValuesEqual(other.value, value);

  @override
  int get hashCode => Object.hash(_canonical(value), changedAt);

  @override
  String toString() => 'SettingEntry($value @ $changedAt)';
}

/// Equality that also compares string lists element by element and never
/// treats 1 and 1.0 as the same setting value.
bool settingValuesEqual(Object? a, Object? b) {
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
  return a.runtimeType == b.runtimeType && a == b;
}

Object _canonical(Object value) => value is List ? value.join('\u0000') : value;

/// Wire format version of the settings file. Bump only for changes older
/// app versions cannot read; they then leave the file alone.
const int settingsSyncSchemaVersion = 1;

/// Encodes [entries] with keys sorted, so equal maps always produce the same
/// text (the sync compares content by digest).
String encodeSettingsDoc(Map<String, SettingEntry> entries) {
  final keys = entries.keys.toList()..sort();
  return jsonEncode({
    'schema': settingsSyncSchemaVersion,
    'settings': {for (final key in keys) key: _encodeEntry(entries[key]!)},
  });
}

Map<String, Object> _encodeEntry(SettingEntry entry) {
  final value = entry.value;
  final type = switch (value) {
    bool _ => 'bool',
    int _ => 'int',
    double _ => 'double',
    String _ => 'string',
    List<String> _ => 'stringList',
    _ => throw ArgumentError('Unsupported setting type ${value.runtimeType}'),
  };
  return {'type': type, 'value': value, 'changedAt': entry.changedAt};
}

/// The outcome of reading a settings file.
sealed class SettingsSyncDoc {
  const SettingsSyncDoc();
}

/// A readable file. Bad entries have been skipped, and so have keys outside
/// `allowedKeys` when it was given.
class SettingsSyncDocEntries extends SettingsSyncDoc {
  const SettingsSyncDocEntries(this.entries);
  final Map<String, SettingEntry> entries;
}

/// Written by a newer app version in a format this one cannot read.
class SettingsSyncDocTooNew extends SettingsSyncDoc {
  const SettingsSyncDocTooNew();
}

/// Not a settings file at all (damaged or truncated).
class SettingsSyncDocCorrupt extends SettingsSyncDoc {
  const SettingsSyncDocCorrupt();
}

/// Pass [allowedKeys] to drop every other key; leave it null to keep them
/// all (the sync must, so it can carry settings from newer app versions).
SettingsSyncDoc decodeSettingsDoc(String raw, {Set<String>? allowedKeys}) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map) return const SettingsSyncDocCorrupt();
    final schema = decoded['schema'];
    if (schema is int && schema > settingsSyncSchemaVersion) {
      return const SettingsSyncDocTooNew();
    }
    final settings = decoded['settings'];
    if (settings is! Map) return const SettingsSyncDocCorrupt();
    final result = <String, SettingEntry>{};
    settings.forEach((key, entry) {
      if (key is! String ||
          entry is! Map ||
          (allowedKeys != null && !allowedKeys.contains(key))) {
        return;
      }
      final value = _decodeValue(entry['type'], entry['value']);
      final changedAt = entry['changedAt'];
      if (value != null && changedAt is int) {
        result[key] = SettingEntry(value, changedAt);
      }
    });
    return SettingsSyncDocEntries(result);
  } on FormatException {
    return const SettingsSyncDocCorrupt();
  }
}

Object? _decodeValue(Object? type, Object? value) => switch (type) {
  'bool' when value is bool => value,
  'int' when value is int => value,
  // JSON drops ".0", so a whole-number double arrives as an int.
  'double' when value is num => value.toDouble(),
  'string' when value is String => value,
  'stringList' when value is List && value.every((e) => e is String) =>
    List<String>.from(value),
  _ => null,
};
