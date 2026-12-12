/// The kinds of data that can sync to Google Drive, each switchable on its
/// own ("Choose what to sync").
///
/// The names are stored in SharedPreferences; rename one only with a
/// migration.
enum SyncDataType {
  notes,
  prayerList,

  /// The memory game's passages, tags, progress and streak.
  memoryVerses,
  settings,
  readingPosition,
  hymnFavorites,

  /// Which hymn books are installed (repository books by reference only).
  hymnBooks,

  /// The files of imported hymn books themselves. Opt-in: see
  /// [SyncChoices.optInTypes].
  importedHymnBooks,
}

/// What this device syncs. Stays on the device (it is not synced itself), so
/// a shared tablet can sync less than the user's own phone.
///
/// Works like Chrome: with [syncEverything] on, every regular type syncs,
/// including any that a later app version adds. With it off, only
/// [selected] syncs.
class SyncChoices {
  const SyncChoices({this.syncEverything = true, Set<SyncDataType>? selected})
    : _selected = selected;

  /// Never turned on by "Sync everything"; each needs its own switch.
  /// Imported hymn book files can be large and are copies of files the user
  /// picked, so uploading them is an explicit choice.
  static const optInTypes = {SyncDataType.importedHymnBooks};

  /// Types that only make sense together with another one.
  static const requires = {
    SyncDataType.importedHymnBooks: SyncDataType.hymnBooks,
  };

  /// The regular types (everything "Sync everything" covers).
  static final regularTypes = {
    for (final type in SyncDataType.values)
      if (!optInTypes.contains(type)) type,
  };

  final bool syncEverything;
  final Set<SyncDataType>? _selected;

  /// The individually chosen types. Until the user picks any, that is every
  /// regular type, so turning "Sync everything" off changes nothing by
  /// itself.
  Set<SyncDataType> get selected => _selected ?? regularTypes;

  bool isOn(SyncDataType type) {
    final required = requires[type];
    if (required != null && !isOn(required)) return false;
    if (optInTypes.contains(type)) return selected.contains(type);
    return syncEverything || selected.contains(type);
  }

  /// Every type that syncs on this device.
  Set<SyncDataType> get enabled => {
    for (final type in SyncDataType.values)
      if (isOn(type)) type,
  };

  SyncChoices copyWith({bool? syncEverything, Set<SyncDataType>? selected}) =>
      SyncChoices(
        syncEverything: syncEverything ?? this.syncEverything,
        selected: selected ?? _selected,
      );
}
