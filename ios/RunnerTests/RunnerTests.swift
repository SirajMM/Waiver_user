import Flutter
import UIKit
import XCTest

@testable import Runner

/// Fake UIApplication icon API for DynamicIconHandler tests.
private final class FakeApp: AlternateIconApplication {
  var supportsAlternateIcons = true
  var alternateIconName: String?
  var isInForeground = true
  var nextError: Error?
  var setCalls: [String?] = []

  func setAlternateIconName(_ name: String?, completionHandler: ((Error?) -> Void)?) {
    setCalls.append(name)
    if nextError == nil { alternateIconName = name }
    completionHandler?(nextError)
  }
}

class RunnerTests: XCTestCase {
  private var app: FakeApp!
  private var handler: DynamicIconHandler!

  override func setUp() {
    super.setUp()
    app = FakeApp()
    handler = DynamicIconHandler(app: app)
  }

  /// Calls the handler and waits for its (possibly async) result.
  private func call(_ method: String, _ args: Any? = nil) -> Any? {
    let done = expectation(description: method)
    var value: Any?
    handler.handle(method: method, arguments: args) { result in
      value = result
      done.fulfill()
    }
    wait(for: [done], timeout: 2)
    return value
  }

  private func code(_ value: Any?) -> String? { (value as? FlutterError)?.code }

  func testAPPICON_I01_changeSetsAlternateIcon() {
    XCTAssertNil(call("changeAppIcon", ["iconId": "christmas"]))
    XCTAssertEqual(app.setCalls, ["AppIconChristmas"])
    XCTAssertEqual(call("getCurrentAppIcon") as? String, "christmas")
  }

  func testAPPICON_I02_restoreDefaultPassesNil() {
    app.alternateIconName = "AppIconNewYear"
    XCTAssertNil(call("restoreDefaultIcon"))
    XCTAssertEqual(app.setCalls, [nil])
    XCTAssertEqual(call("getCurrentAppIcon") as? String, "default")
  }

  func testAPPICON_I03_sameIconMakesNoCall() {
    app.alternateIconName = "AppIconChristmas"
    XCTAssertNil(call("changeAppIcon", ["iconId": "christmas"]))
    XCTAssertTrue(app.setCalls.isEmpty)
  }

  func testAPPICON_I04_errorCodes() {
    XCTAssertEqual(code(call("changeAppIcon", ["iconId": "easter"])), "UNSUPPORTED_ICON")
    XCTAssertEqual(code(call("changeAppIcon", ["x": 1])), "INVALID_ARGUMENT")
    XCTAssertEqual(code(call("changeAppIcon", ["iconId": String(repeating: "a", count: 65)])), "INVALID_ARGUMENT")

    app.isInForeground = false
    XCTAssertEqual(code(call("changeAppIcon", ["iconId": "christmas"])), "APP_NOT_ACTIVE")

    app.isInForeground = true
    app.nextError = NSError(domain: "test", code: 1)
    XCTAssertEqual(code(call("changeAppIcon", ["iconId": "christmas"])), "NATIVE_FAILURE")
    XCTAssertEqual(call("getCurrentAppIcon") as? String, "default")

    app.supportsAlternateIcons = false
    XCTAssertEqual(code(call("changeAppIcon", ["iconId": "christmas"])), "UNSUPPORTED_PLATFORM")
    XCTAssertEqual(call("getSupportedIcons") as? [String], ["default"])
  }

  func testAPPICON_I05_supportedIconsAndUnknownName() {
    XCTAssertEqual(call("getSupportedIcons") as? [String], ["christmas", "default", "new_year", "new_year_eve"])
    app.alternateIconName = "SomethingElse"
    XCTAssertEqual(call("getCurrentAppIcon") as? String, "mixed")
  }
}
