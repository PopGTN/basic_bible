import 'package:basic_bible/l10n/app_localizations.dart';
import 'package:basic_bible/src/features/sync/application/view_models/sync_view_models.dart';
import 'package:basic_bible/src/features/sync/data/google_auth_service.dart';
import 'package:basic_bible/src/features/sync/data/notes_sync_repository.dart';
import 'package:basic_bible/src/features/sync/presentation/web_sync_intro.dart';
import 'package:basic_bible/src/services/shared_preferences_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAuth implements GoogleAuthService {
  int signIns = 0;

  @override
  bool get isSupported => true;
  @override
  bool get isConfigured => true;
  @override
  Future<GoogleAccount?> restoreExistingSignIn() async =>
      const GoogleAccount(email: 'me@example.com');
  @override
  Future<GoogleAccount> signIn() async {
    signIns++;
    return const GoogleAccount(email: 'me@example.com');
  }

  @override
  Future<String> getAccessToken({bool interactive = false}) async => 'token';
  @override
  Future<void> signOut() async {}
}

class _FakeRepository implements NotesSyncRepository {
  @override
  Future<SyncSummary> syncOnce() async =>
      const SyncSummary(applied: 0, pushed: 0);
}

void main() {
  late _FakeAuth auth;
  late SharedPreferences prefs;

  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    bool isWeb = true,
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    prefs = await SharedPreferences.getInstance();
    auth = _FakeAuth();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          googleAuthServiceProvider.overrideWithValue(auth),
          syncControllerProvider.overrideWith(
            (ref) => SyncController(auth, _FakeRepository(), prefs),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) => TextButton(
                onPressed: () => maybeOfferWebSync(context, ref, isWeb: isWeb),
                child: const Text('start'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('start'));
    await tester.pumpAndSettle();
  }

  testWidgets('first web visit: offered once, explained, then not again', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Keep your notes safe?'), findsOneWidget);
    expect(find.textContaining('stored in this browser'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);

    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(prefs.getBool(webSyncIntroSeenKey), isTrue);
    expect(auth.signIns, 0);

    await tester.tap(find.text('start'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('signing in from it starts sync and confirms', (tester) async {
    await pump(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in with Google'));
    await tester.pumpAndSettle();
    expect(auth.signIns, 1);
    expect(find.textContaining('me@example.com'), findsOneWidget);
  });

  testWidgets('not offered outside the web app', (tester) async {
    await pump(tester, isWeb: false);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('not offered to someone who has signed in before', (
    tester,
  ) async {
    await pump(tester, saved: {'googleSyncSignedIn': true});
    expect(find.byType(AlertDialog), findsNothing);
  });
}
