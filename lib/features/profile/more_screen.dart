import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:chrysotile_app/core/storage/offline_store.dart';
import 'package:chrysotile_app/core/api/exchange_rates.dart';
import 'package:chrysotile_app/core/config/app_config.dart';
import 'package:chrysotile_app/core/notifications/push_service.dart';
import 'package:chrysotile_app/core/theme/app_theme.dart';
import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:chrysotile_app/features/auth/login_screen.dart';
import 'package:chrysotile_app/features/legal/legal_document_screen.dart';
import 'package:chrysotile_app/features/profile/blocked_users_screen.dart';
import 'package:chrysotile_app/features/profile/edit_profile_screen.dart';
import 'package:chrysotile_app/features/profile/feedback_screen.dart';
import 'package:chrysotile_app/features/profile/settings_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:chrysotile_app/shared/widgets/readable_width.dart';

const _socialBase =
    'https://chrysotile.kz/wp-content/themes/chrysotile-theme/assets/social';

const _socialLinks = [
  (
    asset: 'assets/social/telegram.svg',
    network: '$_socialBase/telegram.svg',
    url: 'https://t.me/gazetakm',
    label: 'Telegram',
  ),
  (
    asset: 'assets/social/instagram.svg',
    network: '$_socialBase/instagram.svg',
    url: 'https://www.instagram.com/gazetakm/',
    label: 'Instagram',
  ),
  (
    asset: 'assets/social/youtube.svg',
    network: '$_socialBase/youtube.svg',
    url: 'https://www.youtube.com/channel/UCAkrsp_48W7tEdthJgzu9aA',
    label: 'YouTube',
  ),
  (
    asset: 'assets/social/ok.svg',
    network: '$_socialBase/ok.svg',
    url: 'https://ok.ru/profile/572667802596',
    label: 'OK',
  ),
];

final _appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

/// Colours of the «Ещё» / «Настройки» screens, matching the approved mockup.
class MorePalette {
  const MorePalette._({
    required this.surface,
    required this.text,
    required this.soft,
    required this.border,
    required this.accent,
    required this.onAccent,
    required this.chip,
    required this.chipText,
  });

  factory MorePalette.of(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return dark
        ? const MorePalette._(
            surface: AppColors.darkSurface,
            text: AppColors.darkText,
            soft: AppColors.darkTextSoft,
            border: AppColors.darkBorder,
            accent: AppColors.blueSoft,
            onAccent: AppColors.darkPageBackground,
            chip: Color(0xFF1E2D4A),
            chipText: Color(0xFFB9D6EA),
          )
        : const MorePalette._(
            surface: Colors.white,
            text: Color(0xFF0E1420),
            soft: Color(0xFF5B6478),
            border: Color(0xFFE3E8F2),
            accent: AppColors.blue,
            onAccent: Colors.white,
            chip: Color(0xFFE6EDF8),
            chipText: AppColors.blue,
          );
  }

  final Color surface;
  final Color text;
  final Color soft;
  final Color border;
  final Color accent;
  final Color onAccent;
  final Color chip;
  final Color chipText;
}

void _push(BuildContext context, Widget screen) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => screen));
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = MorePalette.of(context);
    final user = ref.watch(authControllerProvider).valueOrNull;
    final version = ref.watch(_appVersionProvider).valueOrNull;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final l = context.l10n;
    final rows = <_Row>[
      _Row(l.appSettings, () => _push(context, const SettingsScreen())),
      if (user != null) ...[
        _Row(l.editProfile,
            () => _push(context, const EditProfileScreen())),
        _Row(l.blockedUsers,
            () => _push(context, const BlockedUsersScreen())),
        _Row(l.deleteAccount, () => _confirmAndDeleteAccount(context, ref),
            danger: true),
        _Row(l.logout, () async {
          await ref.read(pushServiceProvider).unregisterCurrentDevice();
          await ref.read(authControllerProvider.notifier).logout();
        }),
      ],
      _Row(l.feedback, () => _push(context, const FeedbackScreen())),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkPageBackground : const Color(0xFFF5F7FB),
      body: ReadableWidth(child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Text(
              l.moreTitle,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
            const SizedBox(height: 12),
            _UserCard(palette: p),
            const SizedBox(height: 12),
            _Card(
              palette: p,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: p.border),
                    ListTile(
                      minTileHeight: 48,
                      title: Text(
                        rows[i].label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: rows[i].danger
                              ? Theme.of(context).colorScheme.error
                              : p.text,
                        ),
                      ),
                      trailing: Icon(Icons.chevron_right, color: p.soft),
                      onTap: rows[i].onTap,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            _ContactCard(palette: p),
            const SizedBox(height: 12),
            _RatesCard(palette: p),
            const SizedBox(height: 16),
            const _SocialRow(links: _socialLinks),
            const SizedBox(height: 20),
            _Footer(palette: p, version: version),
          ],
        ),
      )),
    );
  }
}

class _Row {
  const _Row(this.label, this.onTap, {this.danger = false});

  final String label;
  final VoidCallback onTap;
  final bool danger;
}

class _Card extends StatelessWidget {
  const _Card({
    required this.palette,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });

  final MorePalette palette;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: palette.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

class _UserCard extends ConsumerWidget {
  const _UserCard({required this.palette});

  final MorePalette palette;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final user = ref.watch(authControllerProvider).valueOrNull;
    final hasAvatar = user?.avatarUrl.isNotEmpty == true;

    return _Card(
      palette: p,
      padding: const EdgeInsets.all(12),
      child: InkWell(
        onTap: user == null
            ? null
            : () => _push(context, const EditProfileScreen()),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: p.chip,
              backgroundImage:
                  hasAvatar ? CachedNetworkImageProvider(user!.avatarUrl, cacheManager: AppImageCache.instance) : null,
              child: hasAvatar
                  ? null
                  : Icon(Icons.person_outline, color: p.chipText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user == null
                        ? context.l10n.guest
                        : (user.displayName.isNotEmpty
                            ? user.displayName
                            : user.email),
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                  Text(
                    user == null
                        ? context.l10n.loginToComment
                        : context.l10n.editProfile,
                    style: TextStyle(fontSize: 13, color: p.soft),
                  ),
                ],
              ),
            ),
            if (user == null)
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: p.accent,
                  foregroundColor: p.onAccent,
                  minimumSize: const Size(44, 44),
                ),
                onPressed: () => _push(context, const LoginScreen()),
                child: Text(
                  context.l10n.login,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.palette});

  final MorePalette palette;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    return _Card(
      palette: p,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.editorialAndAds,
                  style: TextStyle(fontSize: 12, color: p.soft),
                ),
                const SizedBox(height: 2),
                Text(
                  AppConfig.editorialPhoneDisplay,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.tonalIcon(
            style: FilledButton.styleFrom(
              backgroundColor: p.chip,
              foregroundColor: p.chipText,
              minimumSize: const Size(44, 44),
            ),
            onPressed: () => launchUrl(
              Uri.parse('tel:${AppConfig.editorialPhone}'),
            ),
            icon: const Icon(Icons.call_outlined, size: 18),
            label: Text(
              context.l10n.call,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _RatesCard extends ConsumerWidget {
  const _RatesCard({required this.palette});

  final MorePalette palette;

  static const _symbols = {'USD': r'$', 'EUR': '€', 'RUB': '₽'};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = palette;
    final rates = ref.watch(exchangeRatesProvider).valueOrNull;
    if (rates == null || rates.rates.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Card(
          palette: p,
          child: Row(
            children: [
              for (final r in rates.rates)
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        '${_symbols[r.code] ?? r.code} ',
                        style: TextStyle(fontSize: 16, color: p.soft),
                      ),
                      Text(
                        r.value
                            .toStringAsFixed(2)
                            .replaceAll('.', ','),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                      if (r.trend != 0)
                        Icon(
                          r.trend > 0
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                          color: p.soft,
                          semanticLabel: r.trend > 0
                              ? context.l10n.rateUp
                              : context.l10n.rateDown,
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
          child: Text(
            context.l10n.ratesTitle(rates.date),
            style: TextStyle(fontSize: 11, color: p.soft),
          ),
        ),
      ],
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.palette, required this.version});

  final MorePalette palette;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final p = palette;
    final linkStyle = TextStyle(
      fontSize: 13,
      color: p.soft,
      decoration: TextDecoration.underline,
      decorationColor: p.soft,
    );
    Widget link(String label, VoidCallback onTap) => TextButton(
          onPressed: onTap,
          style: TextButton.styleFrom(
            minimumSize: const Size(44, 36),
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          child: Text(label, style: linkStyle, textAlign: TextAlign.center),
        );

    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          children: [
            link(
              context.l10n.privacyPolicy,
              () => _push(
                context,
                LegalDocumentScreen(
                  title: context.l10n.privacyPolicy,
                  assetPath: AppConfig.privacyPolicyAsset,
                ),
              ),
            ),
            link(
              context.l10n.termsOfUse,
              () => _push(
                context,
                LegalDocumentScreen(
                  title: context.l10n.termsOfUse,
                  assetPath: AppConfig.termsAsset,
                ),
              ),
            ),
            link(
              context.l10n.materialsRules,
              () => launchUrl(
                Uri.parse(AppConfig.materialsRulesUrl),
                mode: LaunchMode.externalApplication,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          version == null
              ? AppConfig.siteName
              : context.l10n.versionLine(AppConfig.siteName, version!),
          style: TextStyle(fontSize: 12, color: p.soft),
        ),
      ],
    );
  }
}

Future<void> _confirmAndDeleteAccount(
  BuildContext context,
  WidgetRef ref,
) async {
  final passwordController = TextEditingController();
  // Apple/Google accounts have no password: the dialog only asks to confirm.
  final hasPassword =
      ref.read(authControllerProvider).valueOrNull?.hasPassword ?? true;
  var obscure = true;
  var submitting = false;

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            title: Text(context.l10n.deleteAccountQuestion),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasPassword
                      ? context.l10n.deleteAccountWarning
                      : context.l10n.deleteAccountWarningSocial,
                ),
                if (hasPassword) const SizedBox(height: 16),
                if (hasPassword) TextField(
                  controller: passwordController,
                  obscureText: obscure,
                  enabled: !submitting,
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: context.l10n.passwordLabel,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(
                        obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: submitting
                    ? null
                    : () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.cancel),
              ),
              FilledButton(
                onPressed: submitting
                    ? null
                    : () async {
                        final password = passwordController.text;
                        if (hasPassword && password.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                context.l10n.enterPasswordToConfirm,
                              ),
                            ),
                          );
                          return;
                        }
                        setState(() => submitting = true);
                        try {
                          await ref
                              .read(pushServiceProvider)
                              .unregisterCurrentDevice();
                          await ref
                              .read(authControllerProvider.notifier)
                              .deleteAccount(password: password);
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop(true);
                          }
                        } catch (error) {
                          setState(() => submitting = false);
                          if (!context.mounted) {
                            return;
                          }
                          final message = error is DioException
                              ? (error.response?.data is Map
                                  ? (error.response!.data['message']
                                          as String? ??
                                      error.message)
                                  : error.message)
                              : error.toString();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                message ?? context.l10n.deleteAccountFailed,
                              ),
                            ),
                          );
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                child: submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(context.l10n.delete),
              ),
            ],
          );
        },
      );
    },
  );

  passwordController.dispose();

  if (confirmed == true && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.accountDeleted)),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({required this.links});

  final List<({String asset, String network, String url, String label})> links;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: links.map((link) {
        return Tooltip(
          message: link.label,
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => launchUrl(
              Uri.parse(link.url),
              mode: LaunchMode.externalApplication,
            ),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: SvgPicture.network(
                link.network,
                width: 32,
                height: 32,
                placeholderBuilder: (_) => SvgPicture.asset(
                  link.asset,
                  width: 32,
                  height: 32,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

