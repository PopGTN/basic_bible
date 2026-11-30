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

/// Wire format version of the settings file. Readers must keep accepting
/// older versions.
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

/// Parses a settings document. Returns null when the document as a whole is
/// unusable (so a bad file is reported, never merged and overwritten).
/// Entries for keys outside [allowedKeys], or with a bad shape, are skipped:
/// a newer app version may sync settings this one does not know.
Map<String, SettingEntry>? decodeSettingsDoc(
  String raw, {
  required Set<String> allowedKeys,
}) {
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map || decoded['settings'] is! Map) return null;
    final result = <String, SettingEntry>{};
    (decoded['settings'] as Map).forEach((key, entry) {
      if (key is! String || !allowedKeys.contains(key) || entry is! Map) {
        return;
      }
      final value = _decodeValue(entry['type'], entry['value']);
      final changedAt = entry['changedAt'];
      if (value != null && changedAt is int) {
        result[key] = SettingEntry(value, changedAt);
      }
    });
    return result;
  } catch (_) {
    return null;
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
