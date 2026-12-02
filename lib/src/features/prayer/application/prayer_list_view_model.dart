import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';
import 'package:flutter/widgets.dart' show StringCharacters;
import 'package:flutter_riverpod/legacy.dart';
import 'package:uuid/uuid.dart';

/// The visible prayers (being prayed for and answered). Every change is
/// saved on the device first and then asks for a (debounced) Drive sync.
///
/// Removed prayers stay in storage as hidden tombstones so the removal
/// syncs; [state] only ever holds prayers that are not removed.
class PrayerListNotifier extends StateNotifier<List<PrayerItem>> {
  PrayerListNotifier(
    this._repository, {
    NoteSyncTrigger? syncTrigger,
    int Function()? clock,
    String Function()? newId,
  }) : _syncTrigger = syncTrigger ?? const NoOpNoteSyncTrigger(),
       _clock = clock ?? TrustedClock.instance.nowMillis,
       _newId = newId ?? const Uuid().v4,
       super(_visible(_repository.readAll()));

  final PrayerListRepository _repository;
  final NoteSyncTrigger _syncTrigger;
  final int Function() _clock;
  final String Function() _newId;

  static List<PrayerItem> _visible(List<PrayerItem> all) => [
    for (final item in all)
      if (!item.deleted) item,
  ];

  /// Re-reads the list after a sync changed it from another device.
  void reload() => state = _visible(_repository.readAll());

  PrayerItem? byId(String id) =>
      state.where((item) => item.id == id).firstOrNull;

  /// Adds a prayer at the end of the list. Returns null if [title] is
  /// blank.
  Future<PrayerItem?> add({
    required String title,
    String details = '',
    PrayerVerse? verse,
  }) async {
    final cleanTitle = _clip(title, PrayerListRepository.maxTitleLength);
    if (cleanTitle.isEmpty) return null;
    final now = _clock();
    final item = PrayerItem(
      id: _newId(),
      title: cleanTitle,
      details: _clip(details, PrayerListRepository.maxDetailsLength),
      verse: verse,
      createdAt: now,
      updatedAt: now,
    );
    await _commit([..._repository.readAll(), item]);
    return item;
  }

  /// Saves edits to a prayer. Returns false if [title] is blank or nothing
  /// changed.
  Future<bool> edit(
    String id, {
    required String title,
    required String details,
    required PrayerVerse? verse,
  }) async {
    final cleanTitle = _clip(title, PrayerListRepository.maxTitleLength);
    final cleanDetails = _clip(details, PrayerListRepository.maxDetailsLength);
    final current = byId(id);
    if (current == null || cleanTitle.isEmpty) return false;
    if (current.title == cleanTitle &&
        current.details == cleanDetails &&
        current.verse == verse) {
      return false;
    }
    await _update(
      id,
      (item, now) => item.copyWith(
        title: cleanTitle,
        details: cleanDetails,
        verse: verse,
        clearVerse: verse == null,
        updatedAt: now,
      ),
    );
    return true;
  }

  /// Moves a prayer to "Answered", with how it was answered. For an
  /// already answered prayer this only edits the note; the date stays.
  Future<void> markAnswered(String id, {String note = ''}) => _update(
    id,
    (item, now) => item.copyWith(
      answeredAt: item.answeredAt ?? now,
      answerNote: _clip(note, PrayerListRepository.maxDetailsLength),
      updatedAt: now,
    ),
  );

  /// Moves an answered prayer back to the ones being prayed for.
  Future<void> markUnanswered(String id) => _update(
    id,
    (item, now) => item.copyWith(clearAnswered: true, updatedAt: now),
  );

  Future<void> remove(String id) =>
      _update(id, (item, now) => item.copyWith(deleted: true, updatedAt: now));

  /// Puts a removed [item] back in its old place (used by "Undo").
  Future<void> restore(PrayerItem item) async {
    final now = _clock();
    final all = _repository.readAll();
    final exists = all.any((existing) => existing.id == item.id);
    await _commit([
      for (final existing in all)
        existing.id == item.id
            ? existing.copyWith(deleted: false, updatedAt: now)
            : existing,
      if (!exists) item.copyWith(deleted: false, updatedAt: now),
    ]);
  }

  Future<void> _update(
    String id,
    PrayerItem Function(PrayerItem item, int now) change,
  ) async {
    final all = _repository.readAll();
    if (!all.any((item) => item.id == id && !item.deleted)) return;
    final now = _clock();
    await _commit([
      for (final item in all) item.id == id ? change(item, now) : item,
    ]);
  }

  Future<void> _commit(List<PrayerItem> all) async {
    final saving = _repository.writeAll(all);
    // Update the screen in this same frame, before the disk write finishes:
    // a swiped-away Dismissible must be gone from the list by the next
    // build, or Flutter throws.
    state = _visible(_repository.readAll());
    await saving;
    _syncTrigger.schedule();
  }

  /// Counts user-perceived characters, as the text fields' length limit
  /// does: cutting UTF-16 units would drop text the field accepted, or split
  /// an emoji in half.
  static String _clip(String text, int max) {
    final chars = text.trim().characters;
    return chars.length <= max ? chars.string : chars.take(max).string.trim();
  }
}
