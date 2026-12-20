import FBSDKLoginKit
import Flutter
import Foundation
import UIKit

final class TestAppDelegate: NSObject, UIApplicationDelegate {
  var window: UIWindow?

  override init() {
    let window = UIWindow()
    window.rootViewController = UIViewController()
    self.window = window
    super.init()
  }
}

func fail(_ message: String) -> Never {
  fputs("FAIL: \(message)\n", stderr)
  exit(1)
}

func errorCode(_ value: Any?) -> String? {
  (value as? FlutterError)?.code
}

@main
enum FacebookAuthOverlapTest {
  static func main() {
    let appDelegate = TestAppDelegate()
    UIApplication.shared.delegate = appDelegate

    LoginManager.logInCallCount = 0
    LoginManager.heldCompletion = nil

    let auth = FacebookAuth()
    var firstReplies: [Any?] = []
    var secondReplies: [Any?] = []

    let loginCall = FlutterMethodCall(
      methodName: "login",
      arguments: [
        "permissions": ["email", "public_profile"],
        "tracking": "enabled",
      ]
    )

    auth.handle(loginCall) { firstReplies.append($0) }

    if LoginManager.logInCallCount != 1 {
      fail("first login should start the Facebook SDK once")
    }
    if LoginManager.heldCompletion == nil {
      fail("first login SDK completion should still be pending")
    }
    if !firstReplies.isEmpty {
      fail("first login must stay pending until the SDK reports an outcome")
    }

    auth.handle(loginCall) { secondReplies.append($0) }

    if secondReplies.count != 1 {
      fail("second login should receive exactly one reply, got \(secondReplies.count)")
    }
    if errorCode(secondReplies[0]) != "OPERATION_IN_PROGRESS" {
      fail("second login should receive OPERATION_IN_PROGRESS, got \(String(describing: secondReplies[0]))")
    }
    if !firstReplies.isEmpty {
      fail("first login must not receive OPERATION_IN_PROGRESS")
    }
    if LoginManager.logInCallCount != 1 {
      fail("second login must not start another Facebook SDK login")
    }

    LoginManager.heldCompletion?(.cancelled)

    if firstReplies.count != 1 {
      fail("first login should receive exactly one SDK outcome, got \(firstReplies.count)")
    }
    if errorCode(firstReplies[0]) != "CANCELLED" {
      fail("first login should receive the SDK outcome, got \(String(describing: firstReplies[0]))")
    }
    if secondReplies.count != 1 {
      fail("second login must not receive a second reply")
    }

    LoginManager.heldCompletion = nil
    var thirdReplies: [Any?] = []
    auth.handle(loginCall) { thirdReplies.append($0) }

    if LoginManager.logInCallCount != 2 {
      fail("a later login should start after the first reply")
    }
    if !thirdReplies.isEmpty {
      fail("later login should stay pending until the SDK reports an outcome")
    }

    LoginManager.heldCompletion?(.cancelled)

    if thirdReplies.count != 1 || errorCode(thirdReplies[0]) != "CANCELLED" {
      fail("later login should receive exactly one SDK outcome")
    }

    print("PASS")
  }
}
