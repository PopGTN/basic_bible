import 'google_auth_service_stub.dart'
    if (dart.library.js_interop) 'google_auth_service_web.dart'
    if (dart.library.io) 'google_auth_service_native.dart'
    as impl;

/// The signed-in Google account, reduced to what the sync UI needs.
class GoogleAccount {
  const GoogleAccount({required this.email});

  final String email;
}

/// Thrown when a sync operation needs the user to sign in (again) —
/// e.g. tokens were revoked from another device.
class GoogleSignInRequiredException implements Exception {
  const GoogleSignInRequiredException([this.message = 'Please sign in again.']);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when the account is still signed in but Drive access has lapsed
/// and can only be renewed from a user's tap. Happens on the web, where
/// access lasts about an hour and is lost on page reload, and renewing it
/// opens a popup. Retry with `getAccessToken(interactive: true)`.
class GoogleReconnectRequiredException implements Exception {
  const GoogleReconnectRequiredException();

  @override
  String toString() => 'Google Drive needs to be reconnected.';
}

/// Platform-agnostic Google auth boundary for Drive notes sync.
///
/// Android/iOS use the google_sign_in plugin; Linux/Windows/macOS use a
/// hand-rolled OAuth loopback flow (google_sign_in has no Linux/Windows
/// support); web uses Google Identity Services' token popup.
abstract class GoogleAuthService {
  /// Whether Google sync can work on this platform at all.
  bool get isSupported;

  /// Whether the OAuth client ids this platform needs have been provided.
  bool get isConfigured;

  /// Restores a previous session without user interaction, or returns null.
  Future<GoogleAccount?> restoreExistingSignIn();

  /// Interactive sign-in + Drive scope consent.
  Future<GoogleAccount> signIn();

  /// A currently valid bearer token for the Drive appdata scope, refreshing
  /// behind the scenes when needed. Throws [GoogleSignInRequiredException]
  /// when the user must sign in again, or [GoogleReconnectRequiredException]
  /// when only a tap is needed.
  ///
  /// [interactive] may show Google's consent popup, so pass it only from a
  /// user's tap. Platforms that refresh silently ignore it.
  Future<String> getAccessToken({bool interactive = false});

  Future<void> signOut();
}

GoogleAuthService createGoogleAuthService() => impl.createGoogleAuthService();
