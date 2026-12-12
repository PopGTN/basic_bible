import 'package:basic_bible/src/features/hymns/application/view_models/hymnal_library_view_models.dart'
    show hymnBooksFromOtherDevicesProvider;
import 'package:basic_bible/src/features/hymns/application/view_models/hymnal_view_models.dart'
    show
        currentHymnalProvider,
        hymnFavoritesProvider,
        hymnFavoritesStoreProvider,
        hymnalListProvider,
        hymnalRepositoryProvider,
        hymnalStoreProvider;
import 'package:basic_bible/src/features/hymns/models/hymn_favorite.dart';
import 'package:basic_bible/src/features/memory/application/view_models/memory_view_models.dart';
import 'package:basic_bible/src/features/memory/data/memory_sync.dart';
import 'package:basic_bible/src/features/prayer/application/prayer_providers.dart';
import 'package:basic_bible/src/features/sync/application/auto_sync_scheduler.dart';
import 'package:basic_bible/src/features/sync/application/view_models/app_data_sync_view_models.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_choices_view_models.dart';
import 'package:basic_bible/src/features/sync/data/app_data_sync.dart';
import 'package:basic_bible/src/features/sync/data/drive_app_data_file_api.dart';
import 'package:basic_bible/src/features/sync/data/hymn_library_sync_repository.dart';
import 'package:basic_bible/src/features/sync/data/hymn_library_sync_store.dart';
import 'package:basic_bible/src/features/sync/data/lww_document_sync.dart';
import 'package:basic_bible/src/features/prayer/models/prayer_item.dart';
import 'package:basic_bible/src/features/sync/data/google_auth_service.dart';
import 'package:basic_bible/src/features/sync/data/google_drive_notes_api.dart';
import 'package:basic_bible/src/features/sync/data/notes_sync_repository.dart';
import 'package:basic_bible/src/features/sync/models/sync_choices.dart';
import 'package:basic_bible/src/services/app_database.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:basic_bible/src/services/trusted_clock.dart';

final googleAuthServiceProvider = Provider<GoogleAuthService>((ref) {
  return createGoogleAuthService();
});

/// One HTTP client for every Drive call, so a sync pass reuses a single
/// kept-alive connection (one TLS handshake) instead of opening one per
/// feature.
final driveHttpClientProvider = Provider<http.Client>((ref) {
  // Every Drive response also corrects the clock that stamps changes.
  final client = ClockObservingClient(http.Client());
  ref.onDispose(client.close);
  return client;
});

final driveNotesApiProvider = Provider<DriveNotesApi>((ref) {
  return GoogleDriveNotesApi(ref.watch(driveHttpClientProvider));
});

final notesSyncRepositoryProvider = Provider<NotesSyncRepository>((ref) {
  return NotesSyncRepository(
    db: ref.watch(appDatabaseProvider),
    auth: ref.watch(googleAuthServiceProvider),
    api: ref.watch(driveNotesApiProvider),
  );
});

final driveAppDataFileApiProvider = Provider<DriveAppDataFileApi>((ref) {
  return GoogleDriveAppDataFileApi(ref.watch(driveHttpClientProvider));
});

final hymnLibrarySyncStoreProvider = Provider<HymnLibrarySyncStore>(
  (ref) => HymnLibrarySyncStore(ref.read(sharedPreferencesProvider)),
);

final Provider<HymnLibrarySyncRepository> hymnLibrarySyncRepositoryProvider =
    Provider<HymnLibrarySyncRepository>(
      (ref) => HymnLibrarySyncRepository(
        hymnals: ref.watch(hymnalStoreProvider),
        repository: ref.watch(hymnalRepositoryProvider),
        state: ref.watch(hymnLibrarySyncStoreProvider),
        api: ref.watch(driveAppDataFileApiProvider),
        uploadImportedFiles: () =>
            ref.read(syncChoicesProvider).isOn(SyncDataType.importedHymnBooks),
        onChangedLocally: ({required booksRenamed}) {
          ref
            ..invalidate(hymnBooksFromOtherDevicesProvider)
            ..invalidate(hymnalListProvider);
          if (booksRenamed) ref.invalidate(currentHymnalProvider);
        },
      ),
    );

/// Documents synced as single files beside the notes (prayer list, memory
/// game, settings, reading position, hymns), in one lookup per pass.
final appDataSyncRunnerProvider = Provider<AppDataSyncRunner>((ref) {
  final api = ref.watch(driveAppDataFileApiProvider);
  return AppDataSyncRunner(
    accessToken: ref.watch(googleAuthServiceProvider).getAccessToken,
    api: api,
    documents: [
      LwwDocumentSync<PrayerItem>(
        fileName: AppDataFiles.prayerList,
        dataType: SyncDataType.prayerList,
        schema: prayerSyncSchema,
        fromJson: PrayerItem.tryFromJson,
        store: ref.watch(prayerListRepositoryProvider),
        api: api,
        onChangedLocally: () => ref.read(prayerListProvider.notifier).reload(),
      ),
      ...memoryDocumentSyncs(
        api: api,
        verses: ref.watch(memoryVerseStoreProvider),
        progress: ref.watch(memoryProgressStoreProvider),
        activity: ref.watch(memoryActivityStoreProvider),
        onVersesChanged: () => ref.read(memoryVersesProvider.notifier).reload(),
        onProgressChanged: () =>
            ref.read(memoryProgressProvider.notifier).reload(),
        onActivityChanged: () =>
            ref.read(memoryActivityProvider.notifier).reload(),
      ),
      ref.watch(settingsSyncRepositoryProvider),
      ref.watch(readingPositionSyncRepositoryProvider),
      LwwDocumentSync<HymnFavorite>(
        fileName: AppDataFiles.hymnFavorites,
        dataType: SyncDataType.hymnFavorites,
        schema: 1,
        fromJson: HymnFavorite.tryFromJson,
        store: ref.watch(hymnFavoritesStoreProvider),
        api: api,
        onChangedLocally: () => ref.invalidate(hymnFavoritesProvider),
      ),
      ref.watch(hymnLibrarySyncRepositoryProvider),
    ],
  );
});

enum SyncPhase { idle, syncing, error }

enum SyncMode { automatic, manual }

class SyncModeController extends StateNotifier<SyncMode> {
  SyncModeController(this._prefs) : super(_readFromPrefs(_prefs));

  static const _syncModeKey = 'sync_mode';

  final SharedPreferences _prefs;

  static SyncMode _readFromPrefs(SharedPreferences prefs) {
    switch (prefs.getString(_syncModeKey)) {
      case 'manual':
        return SyncMode.manual;
      case 'automatic':
      default:
        return SyncMode.automatic;
    }
  }

  Future<void> setMode(SyncMode mode) async {
    state = mode;
    await _prefs.setString(_syncModeKey, mode.name);
  }
}

class SyncState {
  const SyncState({
    this.account,
    this.phase = SyncPhase.idle,
    this.errorMessage,
    this.lastSyncedAt,
    this.needsReconnect = false,
  });

  final GoogleAccount? account;
  final SyncPhase phase;
  final String? errorMessage;
  final DateTime? lastSyncedAt;

  /// Still signed in, but Drive access lapsed and needs a tap on "Sync now"
  /// (web). Automatic syncs are paused until then.
  final bool needsReconnect;

  bool get isSignedIn => account != null;
  bool get isSyncing => phase == SyncPhase.syncing;

  SyncState copyWith({
    GoogleAccount? account,
    bool clearAccount = false,
    SyncPhase? phase,
    String? errorMessage,
    bool clearError = false,
    DateTime? lastSyncedAt,
    bool? needsReconnect,
  }) {
    return SyncState(
      account: clearAccount ? null : (account ?? this.account),
      phase: phase ?? this.phase,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      needsReconnect: needsReconnect ?? this.needsReconnect,
    );
  }
}

class SyncController extends StateNotifier<SyncState> {
  SyncController(
    this._auth,
    this._repository,
    this._prefs, {
    DateTime Function()? clock,
    AppDataSyncRunner? appData,
    Set<SyncDataType> Function()? enabledTypes,
  }) : _now = clock ?? DateTime.now,
       _appData = appData,
       _enabledTypes = enabledTypes ?? SyncDataType.values.toSet,
       super(const SyncState()) {
    _restore();
  }

  static const _lastSyncKey = 'notesLastSyncedAt';
  static const _signedInKey = 'googleSyncSignedIn';
  static const _dirtyKey = 'notesSyncDirty';

  /// Auto syncs (resume / network restored) are skipped when the last
  /// successful sync is this recent and nothing changed locally since.
  static const autoSyncMinInterval = Duration(minutes: 5);
  static const _initialBackoff = Duration(minutes: 1);
  static const _maxBackoff = Duration(minutes: 30);

  final GoogleAuthService _auth;
  final NotesSyncRepository _repository;
  final SharedPreferences _prefs;
  final DateTime Function() _now;

  /// Single-file documents (prayer list, settings, reading position) synced
  /// after notes.
  final AppDataSyncRunner? _appData;

  /// What the user chose to sync on this device, read at the start of each
  /// pass so a change applies to the next pass without rebuilding anything.
  final Set<SyncDataType> Function() _enabledTypes;

  bool _pendingResync = false;
  Duration? _backoff;
  DateTime? _nextAutoAttemptAt;

  bool get _hasLocalChanges => _prefs.getBool(_dirtyKey) ?? true;

  /// Whether this install has signed in to sync, even if access has lapsed
  /// since. Read from storage, so it is right before [_restore] finishes.
  bool get hasSignedIn =>
      _prefs.getBool(_signedInKey) ?? _prefs.containsKey(_lastSyncKey);

  Future<void> _restore() async {
    final lastRaw = _prefs.getString(_lastSyncKey);
    final last = lastRaw == null ? null : DateTime.tryParse(lastRaw);
    if (last != null && mounted) {
      state = state.copyWith(lastSyncedAt: last);
    }
    // Never touch the auth stack for users who haven't opted into sync:
    // on Android a lightweight-auth attempt can surface a credential sheet
    // and wakes Play Services on every cold start.
    // Installs that signed in before this flag existed have a last-sync
    // timestamp instead.
    if (!hasSignedIn) return;
    if (!_auth.isSupported || !_auth.isConfigured) return;
    try {
      final account = await _auth.restoreExistingSignIn();
      if (!mounted) return;
      if (account == null) {
        await _prefs.setBool(_signedInKey, false);
        return;
      }
      state = state.copyWith(account: account);
      await requestAutoSync();
    } catch (_) {
      // Silent restore is best-effort; the user can sign in manually.
    }
  }

  /// Records that notes changed locally so the next auto sync isn't
  /// throttled away.
  void markLocalChange() {
    if (_prefs.getBool(_dirtyKey) == true) return;
    _prefs.setBool(_dirtyKey, true);
  }

  Future<void> signIn() async {
    if (state.isSyncing) return;
    try {
      final account = await _auth.signIn();
      await _prefs.setBool(_signedInKey, true);
      if (!mounted) return;
      state = state.copyWith(
        account: account,
        clearError: true,
        needsReconnect: false,
      );
      await triggerSync();
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        phase: SyncPhase.error,
        errorMessage: 'Sign-in failed: $e',
      );
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    await _prefs.setBool(_signedInKey, false);
    _resetBackoff();
    if (!mounted) return;
    state = state.copyWith(
      clearAccount: true,
      clearError: true,
      phase: SyncPhase.idle,
      needsReconnect: false,
    );
  }

  /// Entry point for automatic triggers (note edits, resume, network
  /// restored). Applies the min-interval throttle and failure backoff so
  /// frequent app switching or flaky networks don't keep the radio awake.
  Future<void> requestAutoSync() async {
    // Reconnecting needs a tap, so automatic triggers wait for one.
    if (!state.isSignedIn || state.needsReconnect) return;
    final now = _now();
    final nextAttempt = _nextAutoAttemptAt;
    if (nextAttempt != null && now.isBefore(nextAttempt)) return;
    final last = state.lastSyncedAt;
    if (!_hasLocalChanges &&
        last != null &&
        now.difference(last) < autoSyncMinInterval) {
      return;
    }
    await triggerSync();
  }

  /// Syncs only if something changed on this device since the last sync
  /// (still honouring failure backoff). Used when the app goes to the
  /// background: sending a pending change then is worth waking the radio,
  /// a routine check is not.
  Future<void> syncPendingChanges() async {
    if (!state.isSignedIn || !_hasLocalChanges) return;
    final nextAttempt = _nextAutoAttemptAt;
    if (nextAttempt != null && _now().isBefore(nextAttempt)) return;
    await triggerSync();
  }

  /// Runs a sync now (also used by "Sync now"; bypasses throttling). If a
  /// sync is already running, one more pass runs right after it so changes
  /// made mid-sync aren't left behind.
  ///
  /// [interactive] is for a user's tap: it may reconnect Google Drive with a
  /// consent popup (web).
  Future<void> triggerSync({bool interactive = false}) async {
    if (!state.isSignedIn) return;
    if (state.isSyncing) {
      _pendingResync = true;
      return;
    }
    state = state.copyWith(phase: SyncPhase.syncing, clearError: true);
    do {
      _pendingResync = false;
      final ok = await _runOnePass(interactive: interactive);
      interactive = false; // reconnected (or not) on the first pass
      if (!ok || !mounted) return;
    } while (_pendingResync);
    state = state.copyWith(phase: SyncPhase.idle);
  }

  /// Returns false when the pass failed (state already set to error).
  Future<bool> _runOnePass({required bool interactive}) async {
    // Clear before reading local notes: edits made during the pass set it
    // again and are picked up by the next sync.
    await _prefs.setBool(_dirtyKey, false);
    try {
      // Renew access first (the auth service caches it for the pass).
      if (interactive) await _auth.getAccessToken(interactive: true);
      final enabled = _enabledTypes();
      if (enabled.contains(SyncDataType.notes)) await _repository.syncOnce();
      await _appData?.syncAll(only: enabled);
      final now = _now();
      await _prefs.setString(_lastSyncKey, now.toIso8601String());
      _resetBackoff();
      if (mounted) {
        state = state.copyWith(lastSyncedAt: now, needsReconnect: false);
      }
      return true;
    } on GoogleReconnectRequiredException {
      // Not a failure: no backoff, no error. Wait for "Sync now".
      await _prefs.setBool(_dirtyKey, true);
      if (mounted) {
        state = state.copyWith(phase: SyncPhase.idle, needsReconnect: true);
      }
      return false;
    } on GoogleSignInRequiredException catch (e) {
      await _prefs.setBool(_dirtyKey, true);
      await _prefs.setBool(_signedInKey, false);
      if (mounted) {
        state = state.copyWith(
          clearAccount: true,
          phase: SyncPhase.error,
          errorMessage: e.message,
        );
      }
      return false;
    } catch (e) {
      await _prefs.setBool(_dirtyKey, true);
      _registerFailure();
      if (mounted) {
        state = state.copyWith(
          phase: SyncPhase.error,
          errorMessage: 'Sync failed: $e',
        );
      }
      return false;
    }
  }

  void _registerFailure() {
    final previous = _backoff;
    final next = previous == null ? _initialBackoff : previous * 2;
    _backoff = next > _maxBackoff ? _maxBackoff : next;
    _nextAutoAttemptAt = _now().add(_backoff!);
  }

  void _resetBackoff() {
    _backoff = null;
    _nextAutoAttemptAt = null;
  }
}

final syncModeProvider = StateNotifierProvider<SyncModeController, SyncMode>(
  (ref) => SyncModeController(ref.read(sharedPreferencesProvider)),
);

final syncControllerProvider = StateNotifierProvider<SyncController, SyncState>(
  (ref) {
    return SyncController(
      ref.watch(googleAuthServiceProvider),
      ref.watch(notesSyncRepositoryProvider),
      ref.read(sharedPreferencesProvider),
      appData: ref.watch(appDataSyncRunnerProvider),
      enabledTypes: () => ref.read(syncChoicesProvider).enabled,
    );
  },
);

/// Single, app-wide debounced auto-sync trigger. Mode and throttling are
/// checked when it fires, so switching modes never rebuilds dependents.
final autoSyncSchedulerProvider = Provider<AutoSyncScheduler>((ref) {
  final scheduler = AutoSyncScheduler(
    trigger: () async {
      if (ref.read(syncModeProvider) == SyncMode.manual) return;
      await ref.read(syncControllerProvider.notifier).requestAutoSync();
    },
  );
  ref.onDispose(scheduler.dispose);
  return scheduler;
});

/// Handed to whatever stores one kind of synced data (notes, prayer list,
/// settings): every local write marks the sync state dirty and schedules a
/// debounced auto sync, unless the user turned syncing that kind off. Then
/// the edit wakes nothing; it still goes out with the first sync after the
/// type is turned back on, because each sync compares full content.
final localChangeSyncTriggerProvider =
    Provider.family<NoteSyncTrigger, SyncDataType>(
      (ref, type) => _LocalChangeSyncTrigger(ref, type),
    );

class _LocalChangeSyncTrigger implements NoteSyncTrigger {
  _LocalChangeSyncTrigger(this._ref, this._type);

  final Ref _ref;
  final SyncDataType _type;

  @override
  void schedule() {
    if (!_ref.read(syncChoicesProvider).isOn(_type)) return;
    _ref.read(syncControllerProvider.notifier).markLocalChange();
    _ref.read(autoSyncSchedulerProvider).schedule();
  }
}
