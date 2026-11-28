import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  /// Launch options kept to re-deliver the launch event (see below).
  private var savedLaunchOptions: [UIApplication.LaunchOptionsKey: Any]?
  /// Set once UIKit has posted didFinishLaunchingNotification.
  private var didPostLaunchNotification = false
  private var launchObserver: NSObjectProtocol?

  override func application(
    _ application: UIApplication,
    willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    launchObserver = NotificationCenter.default.addObserver(
      forName: UIApplication.didFinishLaunchingNotification,
      object: nil,
      queue: nil
    ) { [weak self] _ in
      self?.didPostLaunchNotification = true
    }
    return super.application(application, willFinishLaunchingWithOptions: launchOptions)
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    savedLaunchOptions = launchOptions
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // With the UIScene lifecycle the implicit engine (and so every plugin) is
    // created after UIKit has already posted didFinishLaunchingNotification.
    // firebase_messaging does all of its iOS setup in that notification:
    // registerForRemoteNotifications, receiving the APNs token and resolving
    // getInitialMessage(). Missing it means no APNs token and no push at all.
    // Re-deliver the event once, and only if the plugins actually missed it.
    if didPostLaunchNotification {
      if let observer = launchObserver {
        NotificationCenter.default.removeObserver(observer)
        launchObserver = nil
      }
      let userInfo = savedLaunchOptions?.reduce(into: [AnyHashable: Any]()) {
        $0[$1.key] = $1.value
      }
      NotificationCenter.default.post(
        name: UIApplication.didFinishLaunchingNotification,
        object: UIApplication.shared,
        userInfo: userInfo
      )
    }
  }
}
