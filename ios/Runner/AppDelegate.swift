import Flutter
import UIKit
import GoogleMaps
@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GMSServices.provideAPIKey("AIzaSyCLEfEp-SLiapNoQ9waRFFDFun4g-HawU8")
    GeneratedPluginRegistrant.register(with: self)
    if let registrar = self.registrar(forPlugin: "DynamicIconHandler") {
      dynamicIconHandler = DynamicIconHandler(app: application)
      dynamicIconHandler?.register(messenger: registrar.messenger())
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  private var dynamicIconHandler: DynamicIconHandler?
}

// MARK: - Dynamic app icon
//
// Kept in this file (already in the Runner target) to avoid hand-editing the Xcode
// project. Uses only the public setAlternateIconName API; icons are compiled from
// Assets.xcassets via ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES.

/// The parts of UIApplication the icon handler needs, so tests can fake them.
protocol AlternateIconApplication: AnyObject {
  var supportsAlternateIcons: Bool { get }
  var alternateIconName: String? { get }
  var isInForeground: Bool { get }
  func setAlternateIconName(_ name: String?, completionHandler: ((Error?) -> Void)?)
}

extension UIApplication: AlternateIconApplication {
  var isInForeground: Bool { applicationState == .active }
}

/// MethodChannel `com.waiver.client/dynamic_icon` for iOS.
///
/// Error codes match the Dart side: INVALID_ARGUMENT, UNSUPPORTED_ICON,
/// UNSUPPORTED_PLATFORM, APP_NOT_ACTIVE (Dart retries on next resume), NATIVE_FAILURE.
final class DynamicIconHandler {
  static let channelName = "com.waiver.client/dynamic_icon"
  static let defaultId = "default"
  static let mixed = "mixed"

  /// Logical id -> alternate icon set name (nil = primary AppIcon). Keep in sync with
  /// the build setting above and lib/core/app_icon/app_icon_registry.dart.
  static let icons: [String: String?] = [
    defaultId: nil,
    "christmas": "AppIconChristmas",
    "new_year_eve": "AppIconNewYearEve",
    "new_year": "AppIconNewYear",
  ]

  private let app: AlternateIconApplication
  private var channel: FlutterMethodChannel?

  init(app: AlternateIconApplication) {
    self.app = app
  }

  func register(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      self?.handle(method: call.method, arguments: call.arguments, result: result)
    }
    self.channel = channel
  }

  /// Logical id of the icon shown now; `mixed` if the system reports a name we don't know.
  func currentIcon() -> String {
    guard let name = app.alternateIconName else { return Self.defaultId }
    return Self.icons.first(where: { $0.value == name })?.key ?? Self.mixed
  }

  func handle(method: String, arguments: Any?, result: @escaping FlutterResult) {
    switch method {
    case "getSupportedIcons":
      result(app.supportsAlternateIcons ? Array(Self.icons.keys).sorted() : [Self.defaultId])
    case "getCurrentAppIcon":
      result(currentIcon())
    case "restoreDefaultIcon":
      change(to: Self.defaultId, result: result)
    case "changeAppIcon":
      guard let args = arguments as? [String: Any], let id = args["iconId"] as? String,
            !id.isEmpty, id.count <= 64 else {
        result(FlutterError(code: "INVALID_ARGUMENT", message: "iconId missing or too long", details: nil))
        return
      }
      change(to: id, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func change(to id: String, result: @escaping FlutterResult) {
    guard let entry = Self.icons[id] else {
      result(FlutterError(code: "UNSUPPORTED_ICON", message: id, details: nil))
      return
    }
    guard app.supportsAlternateIcons else {
      result(FlutterError(code: "UNSUPPORTED_PLATFORM", message: "alternate icons not supported", details: nil))
      return
    }
    if currentIcon() == id {
      result(nil)
      return
    }
    // iOS refuses the change (and may show nothing) when the app isn't active.
    guard app.isInForeground else {
      result(FlutterError(code: "APP_NOT_ACTIVE", message: "app not active", details: nil))
      return
    }
    app.setAlternateIconName(entry) { error in
      DispatchQueue.main.async {
        if let error = error {
          NSLog("[AppIcon] setAlternateIconName failed: %@", error.localizedDescription)
          result(FlutterError(code: "NATIVE_FAILURE", message: "setAlternateIconName failed", details: nil))
        } else {
          result(nil)
        }
      }
    }
  }
}
