import Flutter
import XCTest
@testable import flutter_fb_auth

final class FacebookAuthTests: XCTestCase {
    func testOverlappingLoginRepliesToEachCallerOnce() {
        let auth = FacebookAuth()
        var firstReplies: [String?] = []
        var secondReplies: [String?] = []

        // Register the first login without completing it.
        XCTAssertTrue(auth.setPendingResult(methodName: "login") { result in
            firstReplies.append((result as? FlutterError)?.code)
        })

        let secondLogin = FlutterMethodCall(methodName: "login", arguments: [
            "permissions": ["public_profile"],
            "tracking": "limited"
        ])
        auth.handle(secondLogin) { result in
            secondReplies.append((result as? FlutterError)?.code)
        }

        XCTAssertTrue(firstReplies.isEmpty)
        XCTAssertEqual(secondReplies, ["OPERATION_IN_PROGRESS"])

        auth.finishWithError(errorCode: "CANCELLED", message: "User has cancelled login with facebook")

        XCTAssertEqual(firstReplies, ["CANCELLED"])
        XCTAssertEqual(secondReplies, ["OPERATION_IN_PROGRESS"])
        XCTAssertNil(auth.pendingResult)
    }
}
