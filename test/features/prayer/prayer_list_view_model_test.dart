import 'package:basic_bible/src/features/prayer/application/prayer_list_view_model.dart';
import 'package:basic_bible/src/features/prayer/data/prayer_list_repository.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _CountingTrigger implements NoteSyncTrigger {
  int count = 0;
  @override
  void schedule() => count++;
}

void main() {
  var time = 1000;
  int clock() => time += 1;

  Future<SharedPreferences> freshPrefs([
    Map<String, Object> values = const {},
  ]) {
    SharedPreferences.setMockInitialValues(values);
    time = 1000;
    return SharedPreferences.getInstance();
  }

  PrayerListNotifier notifierFor(
    SharedPreferences prefs, {
    NoteSyncTrigger? trigger,
  }) => PrayerListNotifier(
    PrayerListRepository(prefs, clock: clock),
    syncTrigger: trigger,
    clock: clock,
  );

  test('adds names in order and ignores blank entries', () async {
    final notifier = notifierFor(await freshPrefs());

    expect(await notifier.add(title: '  Mary  '), isNotNull);
    expect(await notifier.add(title: 'Surgery on Friday'), isNotNull);
    expect(await notifier.add(title: '   '), isNull);

    expect(notifier.state.map((i) => i.title), ['Mary', 'Surgery on Friday']);
  });

  test('removes an entry and puts it back in its place for undo', () async {
    final notifier = notifierFor(await freshPrefs());
    await notifier.add(title: 'Mary');
    await notifier.add(title: 'John');
    await notifier.add(title: 'Sarah');

    final john = notifier.state[1];
    await notifier.remove(john.id);
    expect(notifier.state.map((i) => i.title), ['Mary', 'Sarah']);

    await notifier.restore(john);
    expect(notifier.state.map((i) => i.title), ['Mary', 'John', 'Sarah']);
  });

  test('the list survives restarting the app', () async {
    final prefs = await freshPrefs();
    final first = notifierFor(prefs);
    await first.add(title: 'Mary');
    await first.add(title: 'John');
    await first.remove(first.state.first.id);

    expect(notifierFor(prefs).state.map((i) => i.title), ['John']);
  });

  test('a removal is kept as a hidden marker so it can sync', () async {
    final prefs = await freshPrefs();
    final notifier = notifierFor(prefs);
    await notifier.add(title: 'Mary');
    await notifier.remove(notifier.state.single.id);

    expect(notifier.state, isEmpty);
    // A fresh instance reads what is on disk.
    final stored = PrayerListRepository(prefs).readAll().single;
    expect(stored.deleted, isTrue);
  });

  test('every change asks for a sync, a no-op does not', () async {
    final trigger = _CountingTrigger();
    final notifier = notifierFor(await freshPrefs(), trigger: trigger);
    await notifier.add(title: 'Mary');
    final id = notifier.state.single.id;
    await notifier.remove(id);
    await notifier.remove(id); // already removed
    expect(trigger.count, 2);
  });

  test(
    'the list updates in the same frame, before the write finishes',
    () async {
      final notifier = notifierFor(await freshPrefs());
      await notifier.add(title: 'Mary');
      // A swiped-away Dismissible must be out of the list immediately.
      final pending = notifier.remove(notifier.state.single.id);
      expect(notifier.state, isEmpty);
      await pending;
    },
  );

  test('very long entries are capped', () async {
    final notifier = notifierFor(await freshPrefs());
    await notifier.add(title: 'x' * 2000);
    expect(
      notifier.state.single.title.length,
      PrayerListRepository.maxTitleLength,
    );
  });

  test('reload picks up changes made by a sync', () async {
    // The sync writes through the same repository instance (a provider).
    final repository = PrayerListRepository(await freshPrefs(), clock: clock);
    final notifier = PrayerListNotifier(repository, clock: clock);
    await repository.mergeIn([
      const PrayerItem(
        id: 'remote-1',
        title: 'From another device',
        createdAt: 5,
        updatedAt: 5,
      ),
    ]);
    notifier.reload();
    expect(notifier.state.map((i) => i.title), ['From another device']);
  });

  test('a corrupted stored entry does not break the rest of the list', () async {
    final prefs = await freshPrefs({
      PrayerListRepository.prefsKey: [
        'not json at all',
        '{"id":"1","text":"Mary","createdAt":10,"updatedAt":10,"deleted":false}',
        '{"id":"2"}',
      ],
    });
    expect(notifierFor(prefs).state.map((i) => i.title), ['Mary']);
  });
}
