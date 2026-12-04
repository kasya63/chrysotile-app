import 'package:chrysotile_app/core/l10n/l10n.dart';
import 'dart:async';
import 'dart:io';

import 'package:chrysotile_app/features/auth/auth_providers.dart';
import 'package:chrysotile_app/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:chrysotile_app/core/api/chrysotile_api.dart';

enum PushRegistrationResult {
  registered,
  denied,
  noApnsToken,
  unavailable,
  failed,
}

const _topicsPrefsKey = 'push_topics';
const _defaultTopics = ['cat_glavnye'];

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

class PushService {
  PushService(this._api);

  final ChrysotileApi _api;
  final _local = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  String? _token;
  StreamSubscription<String>? _tokenRefreshSub;

  final StreamController<int> _openPostController =
      StreamController<int>.broadcast();

  Stream<int> get openPostRequests => _openPostController.stream;
  bool get isReady => _ready;
  String? get token => _token;

  Future<bool> initialize() async {
    if (!DefaultFirebaseOptions.isConfigured) {
      return false;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
    } catch (error, stack) {
      debugPrint('Firebase init failed: $error\n$stack');
      return false;
    }

    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
      onDidReceiveNotificationResponse: (response) {
        final id = int.tryParse(response.payload ?? '');
        if (id != null) {
          _openPostController.add(id);
        }
      },
    );

    final androidPlugin = _local.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(
      AndroidNotificationChannel(
        'chrysotile_news',
        L10n.current.pushChannelName,
        description: L10n.current.pushChannelDescription,
        importance: Importance.high,
      ),
    );

    final messaging = FirebaseMessaging.instance;
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showForeground);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpen);

    _ready = true;

    // With the UIScene lifecycle (SceneDelegate) getInitialMessage() can
    // never complete on iOS. Awaiting it here used to leave push stuck in
    // "initializing" forever, so registration never ran. Fetch it in the
    // background with a timeout; the short delay lets main.dart subscribe
    // to [openPostRequests] first.
    unawaited(
      Future<void>.delayed(const Duration(milliseconds: 500), () async {
        try {
          final initial = await messaging
              .getInitialMessage()
              .timeout(const Duration(seconds: 5));
          if (initial != null) {
            _handleMessageOpen(initial);
          }
        } catch (_) {
          // Timed out or unavailable: the app simply opens normally.
        }
      }),
    );

    return true;
  }

  /// Asks for permission (if needed) and registers this device for push.
  Future<PushRegistrationResult> requestPermissionAndRegister() async {
    if (!_ready) {
      return PushRegistrationResult.unavailable;
    }

    final settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (!_isAuthorized(settings.authorizationStatus)) {
      return PushRegistrationResult.denied;
    }
    return _register();
  }

  /// Called on app start: re-registers silently when permission was already
  /// granted earlier, so topics and the backend stay in sync after reinstall
  /// or token rotation. Never shows the permission prompt.
  Future<void> registerIfAlreadyAllowed() async {
    if (!_ready) {
      return;
    }
    if (await isOptedOut()) {
      return;
    }
    try {
      final settings =
          await FirebaseMessaging.instance.getNotificationSettings();
      if (_isAuthorized(settings.authorizationStatus)) {
        await _register();
      }
    } catch (error, stack) {
      debugPrint('Silent push registration failed: $error\n$stack');
    }
  }

  bool _isAuthorized(AuthorizationStatus status) =>
      status == AuthorizationStatus.authorized ||
      status == AuthorizationStatus.provisional;

  Future<PushRegistrationResult> _register() async {
    try {
      final messaging = FirebaseMessaging.instance;

      // On iOS the FCM token exists only after APNs hands out its own token;
      // calling getToken() earlier throws "apns-token-not-set".
      if (!kIsWeb && Platform.isIOS) {
        String? apns;
        for (var i = 0; i < 20 && apns == null; i++) {
          apns = await messaging.getAPNSToken();
          if (apns == null) {
            await Future<void>.delayed(const Duration(milliseconds: 500));
          }
        }
        if (apns == null) {
          return PushRegistrationResult.noApnsToken;
        }
      }

      final token = await messaging.getToken();
      if (token == null || token.isEmpty) {
        return PushRegistrationResult.failed;
      }

      _token = token;
      final topics = await loadTopics();
      await _syncTopics(topics);
      await _registerDevice(token, topics);

      _tokenRefreshSub ??= messaging.onTokenRefresh.listen((newToken) async {
        _token = newToken;
        try {
          await _registerDevice(newToken, await loadTopics());
        } catch (error, stack) {
          debugPrint('Token refresh registration failed: $error\n$stack');
        }
      });

      return PushRegistrationResult.registered;
    } catch (error, stack) {
      debugPrint('Push registration failed: $error\n$stack');
      return PushRegistrationResult.failed;
    }
  }

  Future<List<String>> loadTopics() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_topicsPrefsKey) ?? List.of(_defaultTopics);
  }

  Future<void> saveTopics(List<String> topics) async {
    final normalized = topics.isEmpty ? List.of(_defaultTopics) : topics;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_topicsPrefsKey, normalized);

    if (!_ready) {
      return;
    }
    if (_token == null) {
      // Not registered yet in this run: register now if the user already
      // allowed notifications; _register() syncs the saved topics.
      await registerIfAlreadyAllowed();
      return;
    }

    try {
      await _syncTopics(normalized);
      await _registerDevice(_token!, normalized);
    } catch (error, stack) {
      debugPrint('Topic sync failed: $error\n$stack');
    }
  }

  Future<void> _syncTopics(List<String> topics) async {
    final messaging = FirebaseMessaging.instance;
    final known = [
      'cat_glavnye',
      'cat_gosudarstvo',
      'cat_region',
      'cat_people',
      'cat_society',
      'cat_special_projects',
      'cat_video',
    ];

    for (final topic in known) {
      if (topics.contains(topic)) {
        await messaging.subscribeToTopic(topic);
      } else {
        await messaging.unsubscribeFromTopic(topic);
      }
    }
  }

  Future<void> _registerDevice(String token, List<String> topics) async {
    final info = await PackageInfo.fromPlatform();
    final platform = kIsWeb
        ? 'unknown'
        : Platform.isIOS
            ? 'ios'
            : Platform.isAndroid
                ? 'android'
                : 'unknown';

    await _api.registerDevice(
      fcmToken: token,
      platform: platform,
      topics: topics,
      appVersion: info.version,
    );
  }

  static const _optOutKey = 'chrysotile_push_opt_out_v1';

  /// The user switched push off inside the app (system permission may still
  /// be granted).
  Future<bool> isOptedOut() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_optOutKey) ?? false;
  }

  /// Push is on when the user did not switch it off in the app and the
  /// system allows notifications.
  Future<bool> isEnabled() async {
    if (!_ready || await isOptedOut()) {
      return false;
    }
    final settings = await FirebaseMessaging.instance.getNotificationSettings();
    return _isAuthorized(settings.authorizationStatus);
  }

  Future<PushRegistrationResult> enable() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_optOutKey, false);
    return requestPermissionAndRegister();
  }

  /// Stops all pushes to this device: removes it from our backend and
  /// deletes the FCM token, which also drops its topic subscriptions.
  Future<void> disable() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_optOutKey, true);
    await unregisterCurrentDevice();
    if (_ready) {
      try {
        await FirebaseMessaging.instance.deleteToken();
      } catch (error, stack) {
        debugPrint('Delete FCM token failed: $error\n$stack');
      }
    }
    _token = null;
  }

  Future<void> unregisterCurrentDevice() async {
    final token = _token;
    if (token == null || token.isEmpty) {
      return;
    }
    try {
      await _api.unregisterDevice(token);
    } catch (error, stack) {
      debugPrint('Unregister device failed: $error\n$stack');
    }
  }

  void _showForeground(RemoteMessage message) {
    final notification = message.notification;
    final postId = message.data['post_id'];
    final title = notification?.title ?? 'Chrysotile';
    final body = notification?.body ?? '';

    _local.show(
      message.hashCode,
      title,
      body,
      NotificationDetails(
        android: AndroidNotificationDetails(
          'chrysotile_news',
          L10n.current.pushChannelName,
          channelDescription: L10n.current.pushChannelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: postId,
    );
  }

  void _handleMessageOpen(RemoteMessage message) {
    final raw = message.data['post_id'];
    final id = int.tryParse(raw ?? '');
    if (id != null) {
      _openPostController.add(id);
    }
  }
}

final pushServiceProvider = Provider<PushService>((ref) {
  return PushService(ref.watch(apiProvider));
});

final pushReadyProvider = FutureProvider<bool>((ref) async {
  final service = ref.watch(pushServiceProvider);
  return service.initialize();
});

final pushTopicsProvider =
    StateNotifierProvider<PushTopicsNotifier, AsyncValue<List<String>>>((ref) {
  return PushTopicsNotifier(ref);
});

class PushTopicsNotifier extends StateNotifier<AsyncValue<List<String>>> {
  PushTopicsNotifier(this._ref) : super(const AsyncValue.loading()) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    final service = _ref.read(pushServiceProvider);
    state = AsyncValue.data(await service.loadTopics());
  }

  Future<void> toggle(String topic, bool enabled) async {
    final current = List<String>.of(state.value ?? _defaultTopics);
    if (enabled) {
      if (!current.contains(topic)) {
        current.add(topic);
      }
    } else {
      current.remove(topic);
    }
    if (current.isEmpty) {
      current.add('cat_glavnye');
    }
    state = AsyncValue.data(current);
    await _ref.read(pushServiceProvider).saveTopics(current);
  }
}

final pushEnabledProvider = FutureProvider<bool>((ref) async {
  final ready = await ref.watch(pushReadyProvider.future);
  if (!ready) {
    return false;
  }
  return ref.watch(pushServiceProvider).isEnabled();
});
