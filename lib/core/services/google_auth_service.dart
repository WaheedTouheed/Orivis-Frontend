import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// The user closed the Google account picker. Not an error: stay on the page.
class GoogleSignInCancelled implements Exception {
  const GoogleSignInCancelled();
}

/// Google sign-in could not finish. [message] is safe to show to the user.
class GoogleSignInFailure implements Exception {
  final String message;
  const GoogleSignInFailure(this.message);

  @override
  String toString() => message;
}

/// Native Google sign-in (Android account picker, no browser redirect).
///
/// Only produces a Google **ID token**. The token is sent to the ORIVIS
/// backend, which verifies it with Supabase and checks the account's role.
/// The app never decides who the user is or what role they have.
///
/// Uses the *Web* OAuth client ID from Google Cloud (the same one configured
/// in Supabase). It is a public identifier, not a secret. No client secret is ever stored in the app.
class GoogleAuthService {
  static final GoogleAuthService _instance = GoogleAuthService._internal();
  factory GoogleAuthService() => _instance;
  GoogleAuthService._internal();

  Future<void>? _initialization;

  /// ORIVIS "Web application" OAuth client ID (Google Cloud project ORIVIS).
  /// Public identifier, safe to ship in the app. GOOGLE_WEB_CLIENT_ID in
  /// assets/.env overrides it if set.
  static const String _defaultWebClientId =
      '279052277422-15g6ido52jscfea3a6n6utd82t5h1p33.apps.googleusercontent.com';

  String? get _webClientId {
    final value = dotenv.env['GOOGLE_WEB_CLIENT_ID']?.trim();
    return (value == null || value.isEmpty) ? _defaultWebClientId : value;
  }

  Future<void> _ensureInitialized() async {
    final clientId = _webClientId;
    if (clientId == null) {
      throw const GoogleSignInFailure(
        'Google sign-in is not set up yet. Please try again later or sign in with email.',
      );
    }
    final pending = _initialization ??=
        GoogleSignIn.instance.initialize(serverClientId: clientId);
    try {
      await pending;
    } catch (_) {
      _initialization = null; // allow a retry
      rethrow;
    }
  }

  /// Shows the Google account picker and returns the chosen account's ID token.
  ///
  /// Throws [GoogleSignInCancelled] if the user backs out and
  /// [GoogleSignInFailure] for anything else.
  Future<String> getIdToken() async {
    try {
      await _ensureInitialized();
    } on GoogleSignInFailure {
      rethrow;
    } catch (e) {
      debugPrint('Google sign-in init failed: ${e.runtimeType}');
      throw const GoogleSignInFailure(
        'Google sign-in is not available on this device right now.',
      );
    }

    if (!GoogleSignIn.instance.supportsAuthenticate()) {
      throw const GoogleSignInFailure(
        'Google sign-in is not supported on this device.',
      );
    }

    // Forget the previously chosen account so the picker always appears and
    // the user can choose which Google account to use.
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    try {
      final account = await GoogleSignIn.instance.authenticate(
        scopeHint: const ['email', 'profile'],
      );
      final idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const GoogleSignInFailure(
          'Google did not return a valid sign-in. Please try again.',
        );
      }
      return idToken;
    } on GoogleSignInException catch (e) {
      // Log the code only: never print tokens.
      debugPrint('Google sign-in error: ${e.code}');
      switch (e.code) {
        case GoogleSignInExceptionCode.canceled:
          throw const GoogleSignInCancelled();
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          throw const GoogleSignInFailure(
            'Google sign-in is not configured correctly for this app build.',
          );
        case GoogleSignInExceptionCode.interrupted:
        case GoogleSignInExceptionCode.uiUnavailable:
          throw const GoogleSignInFailure(
            'Google sign-in was interrupted. Please try again.',
          );
        default:
          throw const GoogleSignInFailure(
            'Google sign-in failed. Please check your connection and try again.',
          );
      }
    }
  }

  /// Clears the Google account choice (used on logout). Never throws.
  Future<void> signOut() async {
    if (_initialization == null) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
