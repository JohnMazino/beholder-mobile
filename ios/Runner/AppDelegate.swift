import Flutter
import LocalAuthentication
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

    let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "BeholderSecurity")
    let channel = FlutterMethodChannel(
      name: "beholder/security",
      binaryMessenger: registrar.messenger()
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "canAuthenticate":
        result(Self.canAuthenticateWithBiometrics())
      case "authenticate":
        let arguments = call.arguments as? [String: Any]
        let reason = arguments?["reason"] as? String ?? "Разблокируйте Beholder"
        Self.authenticateWithBiometrics(reason: reason, result: result)
      case "setSecureScreen":
        result(true)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private static func canAuthenticateWithBiometrics() -> Bool {
    let context = LAContext()
    var error: NSError?
    return context.canEvaluatePolicy(
      .deviceOwnerAuthenticationWithBiometrics,
      error: &error
    )
  }

  private static func authenticateWithBiometrics(
    reason: String,
    result: @escaping FlutterResult
  ) {
    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(
      .deviceOwnerAuthenticationWithBiometrics,
      error: &error
    ) else {
      result(false)
      return
    }

    context.evaluatePolicy(
      .deviceOwnerAuthenticationWithBiometrics,
      localizedReason: reason
    ) { success, _ in
      _ = context
      DispatchQueue.main.async {
        result(success)
      }
    }
  }
}
