import 'dart:math';

import 'package:basic_bible/src/features/annotations/application/view_models/annotation_data_view_models.dart';
import 'package:basic_bible/src/features/annotations/models/user_annotations.dart';
import 'package:basic_bible/src/features/memory/application/memory_session.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_preferences_view_models.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_session_view_model.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/models/memory_exercises.dart';
import 'package:basic_bible/src/features/memory/models/memory_scheduler.dart';
import 'package:basic_bible/src/features/memory/models/memory_verse.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/features/sync/application/app_data_eraser.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CountingTrigger implements NoteSyncTrigger {
  int count = 0;
  @override
  void schedule() => count++;
}

const lines = [MemoryVerseLine(chapter: 11, verse: 35, text: 'Jesus wept.')];

Future<(ProviderContainer, _CountingTrigger)> container([
  Map<String, Object> values = const {},
]) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final trigger = _CountingTrigger();
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      localChangeSyncTriggerProvider.overrideWith((ref, type) => trigger),
      memoryRandomProvider.overrideWithValue(Random(7)),
      userAnnotationsProvider.overrideWith(
        (ref) => Stream.value(const <UserAnnotation>[]),
      ),
    ],
  );
  addTearDown(container.dispose);
  return (container, trigger);
}

void main() {
  // Today's date follows the app's lifecycle (WidgetsBinding).
  TestWidgetsFlutterBinding.ensureInitialized();

  group('memory verses', () {
    test('add saves, asks for a sync, and survives a restart', () async {
      final (c, trigger) = await container();
      final (result, verse) = await c
          .read(memoryVersesProvider.notifier)
          .add(
            bookId: 'JHN',
            lines: lines,
            translationId: 'kjv',
            tags: [' Comfort ', 'comfort', 'Gospels'],
          );
      expect(result, MemoryAddResult.added);
      expect(verse!.tags, ['Comfort', 'Gospels']);
      expect(trigger.count, 1);

      final prefs = c.read(sharedPreferencesProvider);
      final (again, _) = await container({
        'memory_verses': prefs.getStringList('memory_verses')!,
      });
      expect(again.read(memoryVersesProvider).single.text, 'Jesus wept.');
    });

    test('the same passage twice merges its tags instead', () async {
      final (c, _) = await container();
      final notifier = c.read(memoryVersesProvider.notifier);
      await notifier.add(
        bookId: 'JHN',
        lines: lines,
        translationId: 'kjv',
        tags: ['Comfort'],
      );
      final (result, verse) = await notifier.add(
        bookId: 'JHN',
        lines: lines,
        translationId: 'kjv',
        tags: ['Grief'],
      );
      expect(result, MemoryAddResult.alreadySaved);
      expect(verse!.tags, ['Comfort', 'Grief']);
      expect(c.read(memoryVersesProvider), hasLength(1));
    });

    test('too many verses are refused', () async {
      final (c, _) = await container();
      final (result, _) = await c
          .read(memoryVersesProvider.notifier)
          .add(
            bookId: 'PSA',
            lines: [
              for (var v = 1; v <= maxMemoryVerseLines + 1; v++)
                MemoryVerseLine(chapter: 119, verse: v, text: 'x'),
            ],
            translationId: 'kjv',
          );
      expect(result, MemoryAddResult.invalid);
    });

    test('remove takes its progress along; undo brings both back', () async {
      final (c, _) = await container();
      final notifier = c.read(memoryVersesProvider.notifier);
      final (_, verse) = await notifier.add(
        bookId: 'JHN',
        lines: lines,
        translationId: 'kjv',
      );
      await c
          .read(memoryProgressProvider.notifier)
          .recordReview(
            verse!.id,
            MemoryOutcome.perfect,
            today: (year: 2026, month: 12, day: 10),
          );
      expect(c.read(memoryProgressProvider)[verse.id]!.level, 1);

      final removal = await notifier.remove(verse.id);
      expect(c.read(memoryVersesProvider), isEmpty);
      expect(c.read(memoryProgressProvider), isEmpty);

      await notifier.restore(removal!);
      expect(c.read(memoryVersesProvider).single.id, verse.id);
      expect(c.read(memoryProgressProvider)[verse.id]!.level, 1);
    });

    test('tags for the filter and for suggestions', () async {
      final (c, _) = await container();
      final notifier = c.read(memoryVersesProvider.notifier);
      await notifier.add(
        bookId: 'JHN',
        lines: lines,
        translationId: 'kjv',
        tags: ['psalms', 'Comfort'],
      );
      expect(c.read(memoryTagsProvider), ['Comfort', 'psalms']);
      expect(c.read(memoryTagCatalogProvider).canonicalize('PSALMS'), 'psalms');
    });
  });

  group('game', () {
    Future<ProviderContainer> withVerse() async {
      final (c, _) = await container();
      await c
          .read(memoryVersesProvider.notifier)
          .add(bookId: 'JHN', lines: lines, translationId: 'kjv');
      return c;
    }

    test('a played game saves XP and progress', () async {
      final c = await withVerse();
      await c.read(memoryGameModeProvider.notifier).set(MemoryGameMode.typeIt);
      final config = MemorySessionConfig();
      final sub = c.listen(memorySessionProvider(config), (_, _) {});
      addTearDown(sub.close);
      final game = c.read(memorySessionProvider(config).notifier);

      // A new verse: read it first, then type "J", "w".
      expect(sub.read().current!.kind, MemoryExerciseKind.learn);
      game.finishLearning();
      expect(sub.read().current!.kind, MemoryExerciseKind.typeIt);
      game
        ..typeLetter('j')
        ..typeLetter('W');
      expect(sub.read().status, MemorySessionStatus.exerciseDone);
      game.continueToNext();
      expect(sub.read().status, MemorySessionStatus.finished);
      await pumpEventQueue();

      final stats = c.read(memoryStatsProvider);
      expect(stats.todayXp, 8 + memoryPerfectBonusXp + memorySessionBonusXp);
      expect(stats.streak.current, 1);
      final verseId = c.read(memoryVersesProvider).single.id;
      expect(c.read(memoryProgressProvider)[verseId]!.level, 1);
    });

    test('the URL carries the game settings', () {
      final config = MemorySessionConfig(
        tags: ['Psalms', 'Comfort'],
        mode: MemoryGameMode.wordOrder,
      );
      final location = config.toLocation();
      expect(location, startsWith('/home/memory/play?'));
      expect(MemorySessionConfig.fromUri(Uri.parse(location)), config);
      expect(
        MemorySessionConfig.fromUri(Uri.parse('/home/memory/play?mode=nope')),
        MemorySessionConfig(),
      );
    });

    test('the tag filter is remembered on the device', () async {
      final (c, _) = await container();
      final filter = c.read(memoryTagFilterProvider.notifier);
      await filter.toggle('Psalms');
      await filter.toggle('Comfort');
      await filter.toggle('psalms');
      expect(c.read(memoryTagFilterProvider), {'Comfort'});
      final prefs = c.read(sharedPreferencesProvider);
      expect(prefs.getStringList(MemoryPrefsKeys.tagFilter), ['Comfort']);
    });
  });

  test('Delete your data on this device clears every memory file', () async {
    final (c, _) = await container();
    final (_, verse) = await c
        .read(memoryVersesProvider.notifier)
        .add(bookId: 'JHN', lines: lines, translationId: 'kjv');
    final today = c.read(memoryTodayProvider);
    await c
        .read(memoryProgressProvider.notifier)
        .recordReview(verse!.id, MemoryOutcome.perfect, today: today);
    await c.read(memoryActivityProvider.notifier).record(today, xp: 12);

    await c.read(appDataEraserProvider).erase({
      SyncDataType.memoryVerses,
    }, DeleteWhere.device);

    expect(c.read(memoryVersesProvider), isEmpty);
    expect(c.read(memoryProgressProvider), isEmpty);
    expect(c.read(memoryStatsProvider).todayXp, 0);
    final prefs = c.read(sharedPreferencesProvider);
    for (final key in ['memory_verses', 'memory_progress', 'memory_activity']) {
      expect(prefs.getStringList(key) ?? const [], isEmpty, reason: key);
    }
    // Deleting on one side only stops syncing that kind here.
    expect(
      c.read(syncChoicesProvider).enabled.contains(SyncDataType.memoryVerses),
      isFalse,
    );
  });
}
