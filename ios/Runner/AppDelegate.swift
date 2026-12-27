import Flutter
import UIKit
#if canImport(DeclaredAgeRange)
import DeclaredAgeRange
#endif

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
    registerAgeSignalChannel(engineBridge)
  }

  private func registerAgeSignalChannel(_ engineBridge: FlutterImplicitEngineBridge) {
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "AgeSignalChannel") else {
      return
    }
    let channel = FlutterMethodChannel(
      name: "com.turanterzi.coloringworld/age_signal",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "requestAgeSignal" {
        self?.requestAgeSignalIfRequired()
        result(nil)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  // Requests the declared age range only when the system says age features
  // are required for this person (laws that require apps to request it).
  // Elsewhere nothing is requested, so no sheet is ever shown to a child.
  // The result is discarded: it is not stored, logged or shared. Every failure
  // is ignored.
  private func requestAgeSignalIfRequired() {
    #if canImport(DeclaredAgeRange)
    if #available(iOS 26.2, *) {
      Task { @MainActor in
        do {
          guard try await AgeRangeService.shared.isEligibleForAgeFeatures else { return }
          guard let presenter = AppDelegate.topViewController() else { return }
          _ = try await AgeRangeService.shared.requestAgeRange(ageGates: 13, in: presenter)
        } catch {
        }
      }
    }
    #endif
  }

  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let scene = scenes.first(where: { $0.activationState == .foregroundActive }) ?? scenes.first
    var top = scene?.windows.first(where: { $0.isKeyWindow })?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
