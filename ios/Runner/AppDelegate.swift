import Flutter
import UIKit
import OneSignalFramework

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {

    OneSignal.initialize("38d6c9bc-7998-414c-8b62-ea1b57a3c190")

    // ✅ Corrected Syntax: Closing brace added
    OneSignal.Notifications.requestPermission { granted in
        print("🔔 Notification permission granted: \(granted)")
    }

    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
