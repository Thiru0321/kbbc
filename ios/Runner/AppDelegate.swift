// import UIKit
// import Flutter
// import CoreLocation

// @main
// @objc class AppDelegate: FlutterAppDelegate, CLLocationManagerDelegate {
//   override func application(
//     _ application: UIApplication,
//     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
//   ) -> Bool {
//     GeneratedPluginRegistrant.register(with: self)
//     return super.application(application, didFinishLaunchingWithOptions: launchOptions)
//   }
  
//   override func application(
//     _ app: UIApplication,
//     open url: URL,
//     options: [UIApplication.OpenURLOptionsKey : Any] = [:]
//   ) -> Bool {
//     // Forward URL to Flutter via method channel
//     if let controller = window?.rootViewController as? FlutterViewController {
//       let channel = FlutterMethodChannel(
//         name: "enhanced_deeplink_manual",
//         binaryMessenger: controller.binaryMessenger
//       )
      
//       channel.invokeMethod("incomingURL", arguments: url.absoluteString)
      
//       print("[AppDelegate] URL received: \(url.absoluteString)")
//     }
    
//     return super.application(app, open: url, options: options)
//   }
  
//   // Handle Universal Links (iOS 9+)
//   override func application(
//     _ application: UIApplication,
//     continue userActivity: NSUserActivity,
//     restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
//   ) -> Bool {
    
//     if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
//        let url = userActivity.webpageURL {
      
//       // Forward Universal Link to Flutter
//       if let controller = window?.rootViewController as? FlutterViewController {
//         let channel = FlutterMethodChannel(
//           name: "enhanced_deeplink_manual",
//           binaryMessenger: controller.binaryMessenger
//         )
        
//         channel.invokeMethod("incomingURL", arguments: url.absoluteString)
        
//         print("[AppDelegate] Universal Link received: \(url.absoluteString)")
//       }
      
//       return true
//     }
    
//     return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
//   }
// }
import UIKit
import Flutter

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var deeplinkChannel: FlutterMethodChannel?
  private var initialLinkURL: String?
  private var lastDeliveredLink: String?
  private var lastDeliveredTime: Date?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    if let registrar = self.registrar(forPlugin: "Runner") {
      let factory = SecureQRViewFactory(messenger: registrar.messenger())
      registrar.register(factory, withId: "secure-qr-view")
    }

    DispatchQueue.main.async { [weak self] in
      guard let self = self,
            let controller = self.window?.rootViewController as? FlutterViewController else { return }

      self.deeplinkChannel = FlutterMethodChannel(
        name: "enhanced_deeplink_manual",
        binaryMessenger: controller.binaryMessenger
      )

      if let url = self.initialLinkURL,
         url != self.lastDeliveredLink {
        self.deeplinkChannel?.invokeMethod("incomingURL", arguments: url)
        self.lastDeliveredLink = url
        self.lastDeliveredTime = Date()
        self.initialLinkURL = nil
      }
    }

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  // Disable state restoration (Flutter stability)
  override func application(_ application: UIApplication, shouldSaveSecureApplicationState coder: NSCoder) -> Bool {
    return false
  }

  override func application(_ application: UIApplication, shouldRestoreSecureApplicationState coder: NSCoder) -> Bool {
    return false
  }

  // Universal Link handler
  override func application(
    _ application: UIApplication,
    continue userActivity: NSUserActivity,
    restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void
  ) -> Bool {

    if userActivity.activityType == NSUserActivityTypeBrowsingWeb,
       let url = userActivity.webpageURL {

      let link = url.absoluteString

      let isDuplicate: Bool = {
        guard link == lastDeliveredLink,
              let prev = lastDeliveredTime else { return false }
        return Date().timeIntervalSince(prev) < 2.0
      }()

      if !isDuplicate {
        if let channel = deeplinkChannel {
          channel.invokeMethod("incomingURL", arguments: link)
          lastDeliveredLink = link
          lastDeliveredTime = Date()
        } else {
          // Flutter not ready yet
          initialLinkURL = link
        }
      }

      print("[AppDelegate] Universal Link received: \(link)")
      return true
    }

    return super.application(application, continue: userActivity, restorationHandler: restorationHandler)
  }
}

