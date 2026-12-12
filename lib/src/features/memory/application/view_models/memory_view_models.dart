import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/tag_catalog.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_preferences_view_models.dart';
import 'package:basic_bible/src/features/memory/data/memory_passage_loader.dart';
import 'package:basic_bible/src/features/memory/data/memory_stores.dart';
import 'package:basic_bible/src/features/memory/models/memory_activity.dart';
import 'package:basic_bible/src/features/memory/models/memory_days.dart';
import 'package:basic_bible/src/features/memory/models/memory_progress.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/reader/application/view_models/bible_library_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/features/verse_of_day/application/local_date_view_model.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

final memoryVerseStoreProvider = Provider<MemoryVerseStore>(
  (ref) => MemoryVerseStore(ref.read(sharedPreferencesProvider)),
);

final memoryProgressStoreProvider = Provider<MemoryProgressStore>(
  (ref) => MemoryProgressStore(ref.read(sharedPreferencesProvider)),
);

final memoryActivityStoreProvider = Provider<MemoryActivityStore>(
  (ref) => MemoryActivityStore(ref.read(sharedPreferencesProvider)),
);

final memoryPassageLoaderProvider = Provider<MemoryPassageLoader>(
  (ref) => MemoryPassageLoader(ref.watch(bibleRepositoryProvider)),
);

void _scheduleSync(Ref ref) => ref
    .read(localChangeSyncTriggerProvider(SyncDataType.memoryVerses))
    .schedule();

/// The user's memory passages, newest first.
final memoryVersesProvider =
    NotifierProvider<MemoryVersesNotifier, List<MemoryVerse>>(
      MemoryVersesNotifier.new,
    );

/// What [MemoryVersesNotifier.add] did.
enum MemoryAddResult { added, alreadySaved, invalid }

class MemoryVersesNotifier extends Notifier<List<MemoryVerse>> {
  MemoryVerseStore get _store => ref.read(memoryVerseStoreProvider);

  @override
  List<MemoryVerse> build() => _store.live();

  /// After a sync wrote passages from another device.
  void reload() {
    state = _store.live();
    // Progress of a passage removed on another device goes with it.
    final removed = {
      for (final verse in _store.readAll())
        if (verse.deleted) verse.id,
    };
    ref.read(memoryProgressProvider.notifier).forgetAll(removed);
  }

  MemoryVerse? byId(String id) {
    for (final verse in state) {
      if (verse.id == id) return verse;
    }
    return null;
  }

  /// Saves a new passage. One already saved with the same verses and
  /// translation is not added twice; its tags gain the new ones instead.
  Future<(MemoryAddResult, MemoryVerse?)> add({
    required String bookId,
    required List<MemoryVerseLine> lines,
    required String translationId,
    String translationName = '',
    List<String> tags = const [],
  }) async {
    if (lines.isEmpty || lines.length > maxMemoryVerseLines) {
      return (MemoryAddResult.invalid, null);
    }
    final now = _store.now();
    final candidate = MemoryVerse(
      id: const Uuid().v4(),
      bookId: bookId,
      lines: List.unmodifiable(lines),
      translationId: translationId,
      translationName: translationName,
      tags: _tidyTags(tags),
      createdAt: now,
      updatedAt: now,
    );
    for (final existing in state) {
      if (!existing.samePassageAs(candidate)) continue;
      final merged = _tidyTags([...existing.tags, ...candidate.tags]);
      if (merged.length != existing.tags.length) {
        await _save(existing.copyWith(tags: merged, updatedAt: now));
      }
      return (MemoryAddResult.alreadySaved, byId(existing.id));
    }
    await _save(candidate);
    return (MemoryAddResult.added, candidate);
  }

  Future<void> setTags(String id, List<String> tags) async {
    final verse = byId(id);
    if (verse == null) return;
    final tidy = _tidyTags(tags);
    if (tidy.join('\n') == verse.tags.join('\n')) return;
    await _save(verse.copyWith(tags: tidy, updatedAt: _store.now()));
  }

  /// Removes a passage and its progress; returns what [restore] needs to
  /// undo it.
  Future<MemoryRemoval?> remove(String id) async {
    final verse = byId(id);
    if (verse == null) return null;
    final progress = ref.read(memoryProgressProvider)[id];
    await _save(verse.tombstone(_store.now()));
    await ref.read(memoryProgressProvider.notifier).forgetAll({id});
    return MemoryRemoval(verse, progress);
  }

  /// Undoes [remove], with fresh stamps so the undo also wins on other
  /// devices that already saw the removal.
  Future<void> restore(MemoryRemoval removal) async {
    await _save(removal.verse.copyWith(updatedAt: _store.now()));
    if (removal.progress case final progress?) {
      await ref.read(memoryProgressProvider.notifier).restore(progress);
    }
  }

  Future<void> _save(MemoryVerse verse) async {
    final saving = _store.put(verse);
    state = _store.live(); // same frame, for Dismissible
    await saving;
    _scheduleSync(ref);
  }

  /// Trimmed, without blanks or case-insensitive duplicates (first spelling
  /// kept).
  static List<String> _tidyTags(Iterable<String> tags) {
    final seen = <String>{};
    return List.unmodifiable([
      for (final tag in tags.map(normalizeTag))
        if (tag.isNotEmpty && seen.add(tag.toLowerCase())) tag,
    ]);
  }
}

/// A removed passage, kept in memory so the removal can be undone.
class MemoryRemoval {
  const MemoryRemoval(this.verse, this.progress);
  final MemoryVerse verse;
  final MemoryProgress? progress;
}

/// How well each passage is known, by passage id.
final memoryProgressProvider =
    NotifierProvider<MemoryProgressNotifier, Map<String, MemoryProgress>>(
      MemoryProgressNotifier.new,
    );

class MemoryProgressNotifier extends Notifier<Map<String, MemoryProgress>> {
  MemoryProgressStore get _store => ref.read(memoryProgressStoreProvider);

  @override
  Map<String, MemoryProgress> build() => _store.byVerse();

  void reload() => state = _store.byVerse();

  /// Records a playthrough of [verseId] (see [applyMemoryReview]).
  Future<MemoryProgress> recordReview(
    String verseId,
    MemoryOutcome outcome, {
    required MemoryDay today,
  }) async {
    final updated = applyMemoryReview(
      state[verseId],
      verseId: verseId,
      outcome: outcome,
      today: today,
      now: _store.now(),
    );
    await _write([updated]);
    return updated;
  }

  /// Tombstones the progress of [verseIds] (passages that were removed).
  Future<void> forgetAll(Set<String> verseIds) async {
    final now = _store.now();
    final gone = [
      for (final id in verseIds)
        if (state[id] case final progress?)
          progress.copyWith(deleted: true, updatedAt: now),
    ];
    if (gone.isEmpty) return;
    await _write(gone);
  }

  Future<void> restore(MemoryProgress progress) =>
      _write([progress.copyWith(deleted: false, updatedAt: _store.now())]);

  Future<void> _write(List<MemoryProgress> records) async {
    final saving = _store.putAll(records);
    state = _store.byVerse();
    await saving;
    _scheduleSync(ref);
  }
}

/// Practice per day and device (all devices), for the goal and streak.
final memoryActivityProvider =
    NotifierProvider<MemoryActivityNotifier, List<MemoryActivityDay>>(
      MemoryActivityNotifier.new,
    );

class MemoryActivityNotifier extends Notifier<List<MemoryActivityDay>> {
  MemoryActivityStore get _store => ref.read(memoryActivityStoreProvider);

  @override
  List<MemoryActivityDay> build() => _store.readAll();

  void reload() => state = _store.readAll();

  Future<void> record(
    MemoryDay day, {
    required int xp,
    int exercises = 0,
  }) async {
    if (xp <= 0 && exercises <= 0) return;
    final saving = _store.record(day, xp: xp, exercises: exercises);
    state = _store.readAll();
    await saving;
    _scheduleSync(ref);
  }
}

/// Today's local date as a [MemoryDay]; changes at midnight.
final memoryTodayProvider = Provider.autoDispose<MemoryDay>(
  (ref) => ref.watch(localDateProvider),
);

/// The numbers on the game's home screen.
class MemoryStats {
  const MemoryStats({
    required this.total,
    required this.due,
    required this.fresh,
    required this.mastered,
    required this.todayXp,
    required this.dailyGoal,
    required this.streak,
  });

  final int total;

  /// Reviews due now, not counting new passages.
  final int due;
  final int fresh;
  final int mastered;
  final int todayXp;
  final int dailyGoal;
  final MemoryStreak streak;

  bool get goalReached => todayXp >= dailyGoal;
}

final memoryStatsProvider = Provider.autoDispose<MemoryStats>((ref) {
  final today = ref.watch(memoryTodayProvider);
  final verses = ref.watch(memoryVersesProvider);
  final progress = ref.watch(memoryProgressProvider);
  final activity = ref.watch(memoryActivityProvider);
  var due = 0, fresh = 0, mastered = 0;
  for (final verse in verses) {
    final p = progress[verse.id];
    if (p == null || p.level == 0) {
      fresh++;
    } else if (isMemoryDue(p, today)) {
      due++;
    }
    if (p?.isMastered ?? false) mastered++;
  }
  return MemoryStats(
    total: verses.length,
    due: due,
    fresh: fresh,
    mastered: mastered,
    todayXp: memoryXpOn(activity, today),
    dailyGoal: ref.watch(memoryDailyGoalProvider),
    streak: computeMemoryStreak(activity, today),
  );
});

/// Tags on the user's memory passages, alphabetical: the filter chips.
final memoryTagsProvider = Provider<List<String>>(
  (ref) => TagCatalog.fromTagLists(
    ref.watch(memoryVersesProvider).map((verse) => verse.tags),
  ).tags,
);

/// Tag suggestions when tagging a passage: its own tags first (their
/// spelling wins), then the tags on the user's notes.
final memoryTagCatalogProvider = Provider<TagCatalog>((ref) {
  final notes = ref.watch(userAnnotationsProvider).value ?? const [];
  return TagCatalog.fromTagLists([
    ...ref.watch(memoryVersesProvider).map((verse) => verse.tags),
    ...notes.map((note) => note.labels),
  ]);
});
