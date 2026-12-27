import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    // The engine hash size is derived from the memory of the device (see `preloaded_data.dart`).
    let systemChannel = FlutterMethodChannel(
      name: "mobile.lichess.org/system",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    systemChannel.setMethodCallHandler { call, result in
      guard call.method == "getTotalRam" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(Int(ProcessInfo.processInfo.physicalMemory / 1_048_576))
    }
  }
}
