import BackgroundTasks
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

    let backgroundAnalysisChannel = FlutterMethodChannel(
      name: "chessdotstock/background_analysis",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    backgroundAnalysisChannel.setMethodCallHandler { [backgroundAnalysis] call, result in
      backgroundAnalysis.handle(call, result: result)
    }
  }

  private let backgroundAnalysis = BackgroundAnalysis()
}

/// Keeps the analysis of a game running after the app leaves the foreground.
///
/// iOS stops an app some seconds after it leaves the foreground, and Stockfish with it. Two things
/// give the analysis more time: a background task, which is good for about half a minute on every
/// version of iOS, and from iOS 26 a continued processing task, which lasts until the work is done
/// and shows its progress on the Lock Screen, where the user can stop it.
///
/// All of it runs on the main thread.
final class BackgroundAnalysis {
  /// `BGTaskSchedulerPermittedIdentifiers` of `Info.plist` has this prefix, with a wildcard.
  private let identifierPrefix = (Bundle.main.bundleIdentifier ?? "") + ".analysis."

  /// The unit of the progress of the continued processing task.
  private let progressUnits: Int64 = 1000

  private var backgroundTask: UIBackgroundTaskIdentifier = .invalid

  /// The `BGContinuedProcessingTask` that is running, which only exists from iOS 26.
  private var continuedTask: AnyObject?

  /// The identifier of the continued processing task that was asked for and has not started yet.
  private var pendingIdentifier: String?

  private var title = ""
  private var subtitle = ""
  private var fraction = 0.0

  func handle(_ call: FlutterMethodCall, result: FlutterResult) {
    let arguments = call.arguments as? [String: Any] ?? [:]
    switch call.method {
    case "start", "update":
      title = arguments["title"] as? String ?? title
      subtitle = arguments["subtitle"] as? String ?? subtitle
      fraction = min(max(arguments["fraction"] as? Double ?? fraction, 0), 1)
      if call.method == "start" {
        begin()
      }
      report()
      result(nil)
    case "stop":
      end(success: arguments["success"] as? Bool ?? true)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Asks for the time in the background. It does nothing for what is already there, so that it
  /// can be called again when the app comes back to the foreground.
  private func begin() {
    if backgroundTask == .invalid {
      backgroundTask = UIApplication.shared.beginBackgroundTask(withName: "Game analysis") {
        [weak self] in
        self?.endBackgroundTask()
      }
    }
    if #available(iOS 26.0, *) {
      submitContinuedTask()
    }
  }

  private func end(success: Bool) {
    pendingIdentifier = nil
    if #available(iOS 26.0, *), let task = continuedTask as? BGContinuedProcessingTask {
      if success {
        task.progress.completedUnitCount = progressUnits
      }
      task.setTaskCompleted(success: success)
    }
    continuedTask = nil
    endBackgroundTask()
  }

  private func endBackgroundTask() {
    guard backgroundTask != .invalid else { return }
    UIApplication.shared.endBackgroundTask(backgroundTask)
    backgroundTask = .invalid
  }

  /// Shows the progress of the analysis: the system stops the tasks that look stuck.
  private func report() {
    guard #available(iOS 26.0, *), let task = continuedTask as? BGContinuedProcessingTask else {
      return
    }
    task.progress.completedUnitCount = Int64(fraction * Double(progressUnits))
    task.updateTitle(title, subtitle: subtitle)
  }

  @available(iOS 26.0, *)
  private func submitContinuedTask() {
    guard continuedTask == nil, pendingIdentifier == nil else { return }
    // An identifier can be registered only once: each analysis has its own.
    let identifier = identifierPrefix + UUID().uuidString
    let isRegistered = BGTaskScheduler.shared.register(
      forTaskWithIdentifier: identifier,
      using: .main
    ) { [weak self] task in
      guard let self, let task = task as? BGContinuedProcessingTask,
        self.pendingIdentifier == identifier
      else {
        // The analysis ended before the task started.
        task.setTaskCompleted(success: true)
        return
      }
      self.pendingIdentifier = nil
      self.continuedTask = task
      task.progress.totalUnitCount = self.progressUnits
      // The user stopped the task, or the system needs what it uses. The analysis goes on for as
      // long as the app runs, and after that when the app comes back to the foreground.
      task.expirationHandler = { [weak self] in
        DispatchQueue.main.async {
          task.setTaskCompleted(success: false)
          if self?.continuedTask === task {
            self?.continuedTask = nil
          }
        }
      }
      self.report()
    }
    guard isRegistered else {
      NSLog("BackgroundAnalysis: the task \(identifier) is not permitted")
      return
    }

    let request = BGContinuedProcessingTaskRequest(
      identifier: identifier,
      title: title,
      subtitle: subtitle
    )
    // A task that the system cannot start now is of no use: the background task is what remains.
    request.strategy = .fail
    pendingIdentifier = identifier
    do {
      try BGTaskScheduler.shared.submit(request)
    } catch {
      pendingIdentifier = nil
      NSLog("BackgroundAnalysis: could not start the continued processing task: \(error)")
    }
  }
}
