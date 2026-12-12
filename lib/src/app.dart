import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:basic_bible/l10n/app_localizations.dart';

// Screens
import 'features/home/application/view_models/reader_link_opener.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/hymns/application/hymn_links.dart';
import 'features/hymns/presentation/hymnal_library_screen.dart';
import 'features/hymns/presentation/legal_takedown_screen.dart';
import 'features/hymns/presentation/manage_repos_screen.dart';
import 'features/reader/models/reader_deep_link.dart';
import 'features/library/presentation/versions_screen.dart';
import 'features/annotations/presentation/notes_screen.dart';
import 'features/memory/application/view_models/memory_session_view_model.dart';
import 'features/memory/presentation/memory_home_screen.dart';
import 'features/memory/presentation/memory_session_screen.dart';
import 'features/memory/presentation/memory_verse_detail_screen.dart';
import 'features/prayer/application/prayer_reminder.dart';
import 'features/prayer/models/prayer_item.dart';
import 'features/prayer/presentation/pray_mode_screen.dart';
import 'features/prayer/presentation/prayer_editor_screen.dart';
import 'features/prayer/presentation/prayer_list_screen.dart';
import 'features/settings/presentation/credits_screen.dart';
import 'features/prayer/presentation/prayer_reminder_sheet.dart';
import 'services/local_notifications.dart';
import 'features/sync/presentation/delete_data_screen.dart';
import 'features/sync/presentation/sync_backup_screen.dart';
import 'features/sync/presentation/sync_choices_screen.dart';
import 'features/verse_of_day/presentation/verse_of_day_screen.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/settings/presentation/advanced_settings_screen.dart';
import 'features/settings/presentation/reader_font_screen.dart';
import 'views/placeholder/coming_soon_screen.dart';

// Providers
import 'features/settings/application/view_models/theme_view_model.dart'
    hide themeDataMap;
import 'features/settings/application/view_models/language_view_model.dart';
import 'features/settings/application/view_models/book_name_view_models.dart';
import 'utils/app_strings.dart';
import 'utils/reference_utils.dart';
import 'features/sync/application/view_models/sync_view_models.dart';
import 'features/sync/application/view_models/app_data_sync_view_models.dart';
import 'services/app_database.dart';
import 'services/shared_preferences_provider.dart';
import 'features/verse_of_day/application/verse_of_day_widget_sync.dart';
import 'features/verse_of_day/data/verse_of_day_widget_payload.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key});

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  late final GoRouter _router;
  late final AppLifecycleListener _appLifecycleListener;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool? _hadNetwork;

  static const _retentionLastRunKey = 'notesRetentionLastRunAt';
  static const _retentionInterval = Duration(hours: 24);

  /// Purges old tombstones at most once a day. Runs on startup/resume only —
  /// a timer would be pointless (suspended apps don't tick) and wasteful.
  Future<void> _runRetentionCleanupIfDue() async {
    try {
      final prefs = ref.read(sharedPreferencesProvider);
      final lastRaw = prefs.getString(_retentionLastRunKey);
      final last = lastRaw == null ? null : DateTime.tryParse(lastRaw);
      final now = DateTime.now();
      if (last != null && now.difference(last) < _retentionInterval) return;
      await prefs.setString(_retentionLastRunKey, now.toIso8601String());
      await ref.read(appDatabaseProvider).runLocalRetentionCleanup();
    } catch (_) {
      // Local cleanup is best-effort; it should never block the app.
    }
  }

  void _scheduleAutoSync() {
    if (ref.read(syncModeProvider) == SyncMode.manual) return;
    if (!ref.read(syncControllerProvider).isSignedIn) return;
    // Throttling/backoff is applied by SyncController.requestAutoSync.
    ref.read(autoSyncSchedulerProvider).schedule();
  }

  /// Leaving the app is when a reader is most likely to pick up another
  /// device, so send pending changes (notably the reading position, which
  /// does not trigger a sync on its own) right away instead of after the
  /// debounce, which would not fire while suspended. Nothing pending means
  /// no network at all. Best-effort: mobile platforms give a backgrounded
  /// app a few seconds.
  void _syncBeforeLeaving() {
    if (ref.read(syncModeProvider) == SyncMode.manual) return;
    ref.read(syncControllerProvider.notifier).syncPendingChanges();
  }

  /// Only listens while the app is in the foreground, and only reacts to an
  /// offline → online transition (not Wi-Fi ↔ cellular handoffs, and not the
  /// initial status some platforms emit on subscribe).
  void _startConnectivityListener() {
    if (_connectivitySubscription != null) return;
    _hadNetwork = null;
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      final hasNetwork = results.any((r) => r != ConnectivityResult.none);
      final restored = _hadNetwork == false && hasNetwork;
      _hadNetwork = hasNetwork;
      if (restored) _scheduleAutoSync();
    });
  }

  void _stopConnectivityListener() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
  }

  @override
  void initState() {
    super.initState();
    // Starts recording settings edits and reader moves for sync.
    ref.read(syncChangeTrackerProvider);
    _startConnectivityListener();
    _appLifecycleListener = AppLifecycleListener(
      onResume: () {
        _startConnectivityListener();
        _runRetentionCleanupIfDue();
        _scheduleAutoSync();
      },
      onHide: () {
        _stopConnectivityListener();
        _syncBeforeLeaving();
      },
    );
    // Keeps the Verse of the Day home-screen widget current for as long as
    // the app runs (a no-op where there is no widget).
    ref.listenManual(verseOfDayWidgetUpdaterProvider, (_, _) {});
    _router = GoRouter(
      initialLocation: '/home',
      routes: [
        GoRoute(path: '/', redirect: (_, _) => '/home'),
        // The sample login screen is gone; keep old links working.
        GoRoute(path: '/login', redirect: (_, _) => '/home'),
        GoRoute(
          path: '/coming-soon/:feature',
          builder: (context, state) => ComingSoonScreen(
            featureKey: state.pathParameters['feature'] ?? 'feature',
          ),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
          routes: [
            GoRoute(
              path: 'prayer-list',
              builder: (context, state) => const PrayerListScreen(),
              routes: [
                // Before ':id', which would otherwise match them.
                GoRoute(
                  path: 'new',
                  builder: (context, state) => PrayerEditorScreen(
                    initialVerse: switch (state.extra) {
                      final PrayerVerse verse => verse,
                      _ => null,
                    },
                  ),
                ),
                GoRoute(
                  path: 'pray',
                  builder: (context, state) => const PrayModeScreen(),
                ),
                GoRoute(
                  path: ':id',
                  builder: (context, state) =>
                      PrayerEditorScreen(prayerId: state.pathParameters['id']),
                ),
              ],
            ),
            GoRoute(
              path: 'memory',
              builder: (context, state) => const MemoryHomeScreen(),
              routes: [
                // Tags, a single passage and the mode ride in the query
                // (`play?tag=Psalms&mode=typeIt`), so a game can be linked.
                GoRoute(
                  path: 'play',
                  builder: (context, state) => MemorySessionScreen(
                    config: MemorySessionConfig.fromUri(state.uri),
                  ),
                ),
                GoRoute(
                  path: 'verse/:id',
                  builder: (context, state) => MemoryVerseDetailScreen(
                    verseId: state.pathParameters['id']!,
                  ),
                ),
              ],
            ),
            GoRoute(
              path: 'translations',
              builder: (context, state) => const VersionsScreen(),
            ),
            GoRoute(
              path: 'sync',
              builder: (context, state) => const SyncBackupScreen(),
            ),
            GoRoute(
              path: 'credits',
              builder: (context, state) => const CreditsScreen(),
            ),
            GoRoute(
              path: 'verse-of-the-day',
              builder: (context, state) => const VerseOfDayScreen(),
            ),
            // Settings itself is a tab of HomeScreen (bottom navigation);
            // only its Advanced sub-page is a separate route.
            GoRoute(
              path: 'advanced-settings',
              builder: (context, state) => const AdvancedSettingsScreen(),
            ),
            // Settings is a bottom tab here; only the hymn-copyright report
            // page lives under the old path.
            GoRoute(
              path: 'settings',
              redirect: (context, state) =>
                  state.uri.path == '/home/settings' ? '/home' : null,
              routes: [
                GoRoute(
                  path: 'reading',
                  builder: (context, state) => const ReadingSettingsScreen(),
                ),
                GoRoute(
                  path: 'notes',
                  builder: (context, state) => const NotesSettingsScreen(),
                ),
                GoRoute(
                  path: 'hymns',
                  builder: (context, state) => const HymnSettingsScreen(),
                ),
                GoRoute(
                  path: 'about',
                  builder: (context, state) => const AboutHelpScreen(),
                ),
                GoRoute(
                  path: 'legal-privacy',
                  builder: (context, state) => const LegalPrivacyScreen(),
                ),
                GoRoute(
                  path: 'legal',
                  builder: (context, state) => const LegalTakedownScreen(),
                ),
                GoRoute(
                  path: 'sync',
                  builder: (context, state) => const SyncChoicesScreen(),
                ),
                GoRoute(
                  path: 'delete-data',
                  builder: (context, state) => const DeleteDataScreen(),
                ),
              ],
            ),
            GoRoute(
              path: 'hymns',
              redirect: (context, state) =>
                  state.uri.path == '/home/hymns' ? '/home' : null,
              routes: [
                GoRoute(
                  path: 'library',
                  builder: (context, state) => const HymnalLibraryScreen(),
                ),
                GoRoute(
                  path: 'repos',
                  builder: (context, state) => const ManageReposScreen(),
                ),
                // Deep link to one hymn: /home/hymns/<bookId>/<number>.
                // Bundled ids only (repository ids contain a slash).
                GoRoute(
                  path: ':bookId/:number',
                  redirect: (context, state) {
                    final number = int.tryParse(
                      state.pathParameters['number'] ?? '',
                    );
                    final bookId = state.pathParameters['bookId'];
                    if (number != null && bookId != null) {
                      openHymnFromLink(
                        ProviderScope.containerOf(context, listen: false),
                        bookId,
                        number,
                      );
                    }
                    return '/home';
                  },
                ),
              ],
            ),
            GoRoute(
              path: 'notes',
              builder: (context, state) => const NotesScreen(),
            ),
            GoRoute(
              path: 'verse-of-the-day',
              builder: (context, state) => const VerseOfDayScreen(),
            ),
            GoRoute(
              path: 'font',
              builder: (context, state) => const ReaderFontScreen(),
            ),
          ],
        ),
      ],
      redirect: (context, state) {
        // The Verse of the Day home-screen widget opens
        // basicbible://app/verse-of-the-day.
        if (isVerseOfDayLink(state.uri)) return '/home/verse-of-the-day';

        // Reader deep links (#40): basicbible://bible/JHN/3/16?translation=kjv
        // or /bible/John/3 on web. Apply the link, then land on /home.
        final readerLink = ReaderDeepLink.tryParse(state.uri);
        if (readerLink != null) {
          // Not while the router is mid-redirect: providers change next tick.
          Future.microtask(
            () => ref.read(readerLinkOpenerProvider).open(readerLink),
          );
          return '/home';
        }
        return null;
      },
    );
    Future.microtask(_runRetentionCleanupIfDue);
    _setUpPrayerReminder();
    // Restore the Google sign-in on launch. The controller does that when
    // it is created, and nothing else creates it at startup (otherwise it
    // waited until Settings opened). After the first frame, so it never
    // delays the first screen; users who never signed in skip the auth
    // stack entirely (see SyncController._restore).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(syncControllerProvider);
    });
  }

  StreamSubscription<String>? _notificationTaps;

  /// Tapping the prayer reminder opens the prayer list. The reminder is
  /// scheduled again at start and when the language changes (the time zone
  /// or its text may have changed). Users without a reminder pay nothing:
  /// the notification plugin is not even initialised for them here.
  void _setUpPrayerReminder() {
    final reminder = ref.read(prayerReminderProvider.notifier);
    if (!reminder.isSupported) return;
    _notificationTaps = LocalNotifications.instance.taps.listen(
      _openFromNotification,
    );
    Future<void> refresh() =>
        reminder.refresh(prayerReminderTextFor(ref.read(languageProvider)));
    ref.listenManual(languageProvider, (_, _) => refresh());
    Future.microtask(() async {
      if (!ref.read(prayerReminderProvider).enabled) return;
      final text = prayerReminderTextFor(ref.read(languageProvider));
      if (!await LocalNotifications.instance.ensureReady(
        openActionName: text.openAction,
      )) {
        return;
      }
      final payload = await LocalNotifications.instance.launchPayload();
      if (payload != null) _openFromNotification(payload);
      await refresh();
    });
  }

  void _openFromNotification(String payload) {
    if (payload == prayerReminderPayload) {
      _router.go(PrayerListScreen.routePath);
    }
  }

  @override
  void dispose() {
    _notificationTaps?.cancel();
    _stopConnectivityListener();
    _appLifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = ref.watch(themeProvider);
    final localelang = ref.watch(languageProvider);
    // Settings read by code with no BuildContext: reference formatting and
    // download/import errors. This root builds before any screen that
    // watches the same providers, so they always see the new values.
    BookNameStyle.current = ref.watch(bookNameStyleProvider);
    AppStrings.languageCode = localelang;

    return MaterialApp.router(
      title: 'From Gravel Hill Bible',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      //Languages
      locale: Locale(localelang),

      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,

      theme: getThemeData(appTheme),
      darkTheme: getDarkThemeData(appTheme),
      themeMode: mapThemeMode(appTheme),
    );
  }
}
