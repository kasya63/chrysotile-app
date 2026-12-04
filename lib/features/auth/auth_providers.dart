import 'package:chrysotile_app/core/api/chrysotile_api.dart';
import 'package:chrysotile_app/core/models/auth_models.dart';
import 'package:chrysotile_app/core/storage/token_storage.dart';
import 'package:chrysotile_app/features/auth/social_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tokenStorageProvider = Provider<TokenStorage>((ref) => TokenStorage());

final apiProvider = Provider<ChrysotileApi>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return ChrysotileApi(tokenReader: storage.readToken);
});

class AuthController extends AsyncNotifier<AuthUser?> {
  @override
  Future<AuthUser?> build() async {
    final storage = ref.read(tokenStorageProvider);
    final token = await storage.readToken();
    if (token == null || token.isEmpty) {
      return null;
    }

    try {
      return await ref.read(apiProvider).fetchMe();
    } catch (_) {
      await storage.clear();
      return null;
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    state = const AsyncLoading();
    try {
      final session = await ref.read(apiProvider).login(
            email: email,
            password: password,
          );
      await ref.read(tokenStorageProvider).writeToken(session.token);
      final me = await ref.read(apiProvider).fetchMe();
      state = AsyncData(me);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  /// Apple sheet → server. Returns false if the user closed the sheet.
  Future<bool> loginWithApple() async {
    final result = await SocialSignIn.apple();
    if (result == null) {
      return false;
    }
    await _finishSocial(
      () => ref.read(apiProvider).loginWithApple(
            identityToken: result.identityToken,
            authorizationCode: result.authorizationCode,
            firstName: result.firstName,
            lastName: result.lastName,
          ),
    );
    return true;
  }

  /// Google sheet → server. Returns false if the user closed the sheet.
  Future<bool> loginWithGoogle() async {
    final idToken = await SocialSignIn.google();
    if (idToken == null) {
      return false;
    }
    await _finishSocial(
      () => ref.read(apiProvider).loginWithGoogle(idToken: idToken),
    );
    return true;
  }

  Future<void> _finishSocial(Future<AuthSession> Function() request) async {
    state = const AsyncLoading();
    try {
      final session = await request();
      await ref.read(tokenStorageProvider).writeToken(session.token);
      state = AsyncData(await ref.read(apiProvider).fetchMe());
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  /// One-step sign-up: name, surname and an optional photo are saved
  /// right away, so «Редактировать профиль» is never empty afterwards.
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    String lastName = '',
    String? avatarPath,
  }) async {
    state = const AsyncLoading();
    try {
      final api = ref.read(apiProvider);
      final session = await api.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
      await ref.read(tokenStorageProvider).writeToken(session.token);
      // Also covers a server that still ignores first/last name on sign-up.
      try {
        await api.updateMe(
          firstName: firstName,
          lastName: lastName,
          avatarPath: avatarPath,
        );
      } catch (_) {
        // The account exists and the user is signed in; the name/photo can
        // still be fixed later in «Редактировать профиль».
      }
      final me = await api.fetchMe();
      state = AsyncData(me);
    } catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      rethrow;
    }
  }

  Future<void> logout() async {
    await ref.read(tokenStorageProvider).clear();
    await SocialSignIn.signOutGoogle();
    state = const AsyncData(null);
  }

  Future<void> deleteAccount({String password = ''}) async {
    await ref.read(apiProvider).deleteAccount(password: password);
    await ref.read(tokenStorageProvider).clear();
    await SocialSignIn.signOutGoogle();
    state = const AsyncData(null);
  }

  Future<void> updateProfile({
    required String firstName,
    required String lastName,
    String? avatarPath,
  }) async {
    final updated = await ref.read(apiProvider).updateMe(
          firstName: firstName,
          lastName: lastName,
          avatarPath: avatarPath,
        );
    state = AsyncData(updated);
  }
}

final authControllerProvider =
    AsyncNotifierProvider<AuthController, AuthUser?>(AuthController.new);

final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(authControllerProvider).valueOrNull != null;
});
