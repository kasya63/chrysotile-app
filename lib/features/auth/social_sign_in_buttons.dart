import 'package:chrysotile_app/core/api/api_error.dart';
import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:chrysotile_app/features/auth/social_sign_in.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// «Войти через Apple» (iOS) and «Войти через Google», then a divider
/// «или по почте» before the email form. On success closes the sign-in
/// screens and returns to where the user came from.
class SocialSignInButtons extends ConsumerStatefulWidget {
  const SocialSignInButtons({super.key});

  @override
  ConsumerState<SocialSignInButtons> createState() =>
      _SocialSignInButtonsState();
}

class _SocialSignInButtonsState extends ConsumerState<SocialSignInButtons> {
  bool _busy = false;

  Future<void> _run(Future<bool> Function() signIn) async {
    if (_busy) {
      return;
    }
    setState(() => _busy = true);
    try {
      final done = await signIn();
      if (done && mounted) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    } catch (error) {
      if (!mounted) {
        return;
      }
      // Server answers (bad token, staff account) carry their own text;
      // SDK failures get a general one.
      final message = error is DioException
          ? describeApiError(error)
          : context.l10n.socialLoginFailed;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.read(authControllerProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final soft = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (SocialSignIn.appleAvailable) ...[
          SizedBox(
            height: 50,
            child: SignInWithAppleButton(
              text: l.signInWithApple,
              style: isDark
                  ? SignInWithAppleButtonStyle.white
                  : SignInWithAppleButtonStyle.black,
              borderRadius: const BorderRadius.all(Radius.circular(12)),
              onPressed: _busy ? () {} : () => _run(auth.loginWithApple),
            ),
          ),
          const SizedBox(height: 10),
        ],
        SizedBox(
          height: 50,
          child: OutlinedButton(
            onPressed: _busy ? null : () => _run(auth.loginWithGoogle),
            style: OutlinedButton.styleFrom(
              backgroundColor: isDark ? const Color(0xFF131314) : Colors.white,
              foregroundColor:
                  isDark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F),
              side: BorderSide(
                color: isDark ? const Color(0xFF8E918F) : const Color(0xFF747775),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset('assets/icons/google_g.svg', width: 20),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    l.signInWithGoogle,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (_busy)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Center(child: CircularProgressIndicator()),
          ),
        const SizedBox(height: 18),
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(l.orWithEmail, style: TextStyle(color: soft)),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: 6),
      ],
    );
  }
}
