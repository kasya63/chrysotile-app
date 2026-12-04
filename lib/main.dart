import 'dart:async';

import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'package:chrysotile_app/core/notifications/push_service.dart';
import 'package:chrysotile_app/core/theme/app_theme.dart';
import 'package:chrysotile_app/core/theme/text_scale_provider.dart';
import 'package:chrysotile_app/core/theme/appearance_provider.dart';
import 'package:chrysotile_app/features/feed/article_screen.dart';
import 'package:chrysotile_app/features/feed/feed_providers.dart';
import 'package:chrysotile_app/features/shell/main_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final navigatorKey = GlobalKey<NavigatorState>();

/// Widest the app content gets on phones in landscape and similar (points).
const _maxContentWidth = 720.0;

/// Tablets (iPad, unfolded foldables) use more of the screen: news lists go
/// into two or three columns, articles and settings keep a readable column.

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: ChrysotileApp()));
}

class ChrysotileApp extends ConsumerStatefulWidget {
  const ChrysotileApp({super.key});

  @override
  ConsumerState<ChrysotileApp> createState() => _ChrysotileAppState();
}

class _ChrysotileAppState extends ConsumerState<ChrysotileApp> {
  @override
  void initState() {
    super.initState();
    Future<void>.microtask(() async {
      final ready = await ref.read(pushReadyProvider.future);
      if (!ready || !mounted) {
        return;
      }

      final push = ref.read(pushServiceProvider);
      unawaited(push.registerIfAlreadyAllowed());
      push.openPostRequests.listen((postId) {
        final nav = navigatorKey.currentState;
        if (nav == null) {
          return;
        }
        nav.push(
          MaterialPageRoute<void>(
            builder: (_) => ArticleScreen(postId: postId),
          ),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final appearance = ref.watch(appearanceProvider);
    // Starts keeping bookmarked articles available offline.
    ref.watch(offlineSyncProvider);
    final textScale = ref.watch(textScaleProvider);
    final locale = ref.watch(appLocaleProvider);

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Chrysotile News',
      debugShowCheckedModeBanner: false,
      themeMode: appearance.themeMode,
      theme: AppTheme.light(font: appearance.font),
      darkTheme: AppTheme.dark(font: appearance.font),
      locale: locale,
      supportedLocales: supportedAppLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      localeResolutionCallback: (device, _) => L10n.resolve(device),
      builder: (context, child) {
        // Texts outside widgets (API errors, push channel) follow the UI.
        L10n.update(Localizations.localeOf(context));
        final media = MediaQuery.of(context);
        // Respect iOS "Larger Text" together with the in-app A/A/A choice.
        final system = media.textScaler.scale(1.0);
        final tablet = media.size.shortestSide >= 600;
        // iPad is read from further away: base text one step larger.
        final combined = (system * textScale * (tablet ? 1.15 : 1.0))
            .clamp(1.0, tablet ? 2.2 : 1.9)
            .toDouble();
        // Foldables opened, landscape, iPhone Duo inner screen: keep a
        // readable column in the middle instead of stretched lines and cards.
        final width = media.size.width;
        // iPad: the whole screen is used, each screen lays itself out.
        final cap = tablet ? double.infinity : _maxContentWidth;
        final column = width > cap ? cap : width;
        final content = MediaQuery(
          data: media.copyWith(
            textScaler: TextScaler.linear(combined),
            size: Size(column, media.size.height),
          ),
          child: child ?? const SizedBox.shrink(),
        );
        if (width <= cap) {
          return content;
        }
        return ColoredBox(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppColors.darkPageBackground
              : const Color(0xFFEEF2F8),
          child: Center(
            child: SizedBox(width: column, child: content),
          ),
        );
      },
      // Deep links from the home-screen widget: chrysotile://open/post/<id>
      onGenerateRoute: (settings) => settings.name == '/'
          ? MaterialPageRoute<void>(
              settings: settings,
              builder: (_) => const MainShell(),
            )
          : _articleRoute(settings.name),
      // Cold start from the widget: home underneath, the article on top.
      onGenerateInitialRoutes: (initialRoute) => [
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/'),
          builder: (_) => const MainShell(),
        ),
        ?_articleRoute(initialRoute),
      ],
      // Any other link just opens the app as usual.
      onUnknownRoute: (settings) => MaterialPageRoute<void>(
        settings: settings,
        builder: (context) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final nav = Navigator.of(context);
            if (nav.canPop()) {
              nav.pop();
            }
          });
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

/// `/post/<id>` → the article screen; anything else → null.
Route<void>? _articleRoute(String? name) {
  // Android cold start passes the whole link (chrysotile://open/post/1),
  // otherwise only the path (/post/1) arrives.
  var path = name ?? '';
  if (path.contains('://')) {
    path = Uri.tryParse(path)?.path ?? '';
  }
  final match = RegExp(r'^/post/(\d+)$').firstMatch(path);
  if (match == null) {
    return null;
  }
  return MaterialPageRoute<void>(
    settings: RouteSettings(name: name),
    builder: (_) => ArticleScreen(postId: int.parse(match.group(1)!)),
  );
}
