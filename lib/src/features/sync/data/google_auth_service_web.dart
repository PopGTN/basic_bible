import 'dart:async';
import 'dart:convert';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'google_auth_service.dart' as api;
import 'google_oauth_config.dart';

/// Web auth through Google Identity Services' token flow.
///
/// Browsers get no refresh token. Drive access lasts about an hour, the
/// plugin keeps it in memory only (so it is gone after a page reload), and
/// renewing it opens Google's popup, which browsers allow only from a click.
/// So:
/// - [signIn] and a "Sync now" tap ([getAccessToken] with `interactive`) may
///   show the popup; automatic syncs never do.
/// - When access has lapsed, [getAccessToken] throws
///   [api.GoogleReconnectRequiredException] and the account stays signed in.
///
/// No identity button is needed: granting the Drive scope signs the user in,
/// and the account email comes from Drive's `about` endpoint, which the same
/// scope can read.
class WebGoogleAuthService implements api.GoogleAuthService {
  WebGoogleAuthService({http.Client? client})
    : _client = client ?? http.Client() {
    // Load Google's script now, so a sign-in tap opens the popup at once:
    // browsers drop the click's permission to open popups after a few seconds.
    if (isSupported && isConfigured) unawaited(_ensureInitialized());
  }

  static const _scopes = [driveAppDataScope];

  /// The signed-in account's email, so a page reload still shows it.
  static const _emailKey = 'googleSyncWebEmail';

  final http.Client _client;
  Future<void>? _initialization;

  Future<void> _ensureInitialized() => _initialization ??= GoogleSignIn.instance
      .initialize(clientId: googleWebClientId);

  GoogleSignInAuthorizationClient get _authorization =>
      GoogleSignIn.instance.authorizationClient;

  /// See [googleWebSyncEnabled] for why the browser's token flow is off.
  @override
  bool get isSupported => googleWebSyncEnabled;

  @override
  bool get isConfigured => googleWebClientId.isNotEmpty;

  @override
  Future<api.GoogleAccount?> restoreExistingSignIn() async {
    final email = (await SharedPreferences.getInstance()).getString(_emailKey);
    return email == null ? null : api.GoogleAccount(email: email);
  }

  @override
  Future<api.GoogleAccount> signIn() async {
    await _ensureInitialized();
    final authorization = await _authorization.authorizeScopes(_scopes);
    final email = await _fetchEmail(authorization.accessToken);
    await (await SharedPreferences.getInstance()).setString(_emailKey, email);
    return api.GoogleAccount(email: email);
  }

  @override
  Future<String> getAccessToken({bool interactive = false}) async {
    await _ensureInitialized();
    try {
      final authorization =
          await _authorization.authorizationForScopes(_scopes) ??
          (interactive ? await _authorization.authorizeScopes(_scopes) : null);
      if (authorization == null) {
        throw const api.GoogleReconnectRequiredException();
      }
      return authorization.accessToken;
    } on GoogleSignInException {
      // Popup closed or blocked: still signed in, just not reconnected.
      throw const api.GoogleReconnectRequiredException();
    }
  }

  @override
  Future<void> signOut() async {
    await (await SharedPreferences.getInstance()).remove(_emailKey);
    await _ensureInitialized();
    await GoogleSignIn.instance.signOut();
  }

  Future<String> _fetchEmail(String accessToken) async {
    final response = await _client.get(
      Uri.https('www.googleapis.com', '/drive/v3/about', {
        'fields': 'user(emailAddress)',
      }),
      headers: {'Authorization': 'Bearer $accessToken'},
    );
    if (response.statusCode != 200) {
      throw Exception(
        'Could not read the Google account (HTTP ${response.statusCode}).',
      );
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final email = (json['user'] as Map<String, dynamic>?)?['emailAddress'];
    if (email is! String || email.isEmpty) {
      throw Exception('Could not read the Google account.');
    }
    return email;
  }
}

api.GoogleAuthService createGoogleAuthService() => WebGoogleAuthService();
