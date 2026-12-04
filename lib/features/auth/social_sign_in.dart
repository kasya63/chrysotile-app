import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// OAuth clients of the Firebase project `chrysotile-app`. The web client is
/// the audience of Google ID tokens the server checks.
const _googleIosClientId =
    '763809316429-0mf428578b1bkt3hd84qp5si2o36drss.apps.googleusercontent.com';
const _googleServerClientId =
    '763809316429-t9h6oooh0m0drn9doqb6pij8hu0vep7p.apps.googleusercontent.com';

/// What Apple returns after the system sheet. Name comes only the first time.
class AppleSignInResult {
  const AppleSignInResult({
    required this.identityToken,
    required this.authorizationCode,
    this.firstName = '',
    this.lastName = '',
  });

  final String identityToken;
  final String authorizationCode;
  final String firstName;
  final String lastName;
}

/// Thin wrapper over the Apple and Google SDKs. Each method returns null when
/// the user closes the sheet, so the UI can stay silent.
class SocialSignIn {
  /// Sign in with Apple is offered on iPhone/iPad only (on Android it would
  /// need a web flow).
  static bool get appleAvailable => Platform.isIOS;

  static Future<AppleSignInResult?> apple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final token = credential.identityToken;
      if (token == null || token.isEmpty) {
        throw StateError('Apple returned no identity token');
      }
      return AppleSignInResult(
        identityToken: token,
        authorizationCode: credential.authorizationCode,
        firstName: credential.givenName ?? '',
        lastName: credential.familyName ?? '',
      );
    } on SignInWithAppleAuthorizationException catch (e) {
      if (e.code == AuthorizationErrorCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  static bool _googleReady = false;

  static Future<void> _initGoogle() async {
    if (_googleReady) {
      return;
    }
    await GoogleSignIn.instance.initialize(
      clientId: Platform.isIOS ? _googleIosClientId : null,
      serverClientId: _googleServerClientId,
    );
    _googleReady = true;
  }

  /// Google ID token, or null if the user cancelled.
  static Future<String?> google() async {
    await _initGoogle();
    try {
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw StateError('Google returned no ID token');
      }
      return token;
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  /// Next time Google asks which account to use instead of reusing this one.
  static Future<void> signOutGoogle() async {
    if (!_googleReady) {
      return;
    }
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
  }
}
