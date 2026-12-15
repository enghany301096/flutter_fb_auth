import FBSDKLoginKit
import Flutter
import XCTest
@testable import flutter_fb_auth

final class FacebookAuthTests: XCTestCase {
    func testOverlappingLoginRepliesToEachCallerOnce() throws {
        var sdkCompletions: [LoginResultBlock] = []
        let auth = FacebookAuth { _, completion in
            sdkCompletions.append(completion)
        }
        var firstReplies: [String?] = []
        var secondReplies: [String?] = []

        let login = FlutterMethodCall(methodName: "login", arguments: [
            "permissions": ["public_profile"],
            "tracking": "limited"
        ])
        auth.handle(login) { result in
            firstReplies.append((result as? FlutterError)?.code)
        }
        XCTAssertEqual(sdkCompletions.count, 1)
        auth.handle(login) { result in
            secondReplies.append((result as? FlutterError)?.code)
        }

        XCTAssertEqual(sdkCompletions.count, 1)
        XCTAssertTrue(firstReplies.isEmpty)
        XCTAssertEqual(secondReplies, ["OPERATION_IN_PROGRESS"])

        let completeLogin = try XCTUnwrap(sdkCompletions.first)
        completeLogin(.cancelled)

        XCTAssertEqual(firstReplies, ["CANCELLED"])
        XCTAssertEqual(secondReplies, ["OPERATION_IN_PROGRESS"])
    }
}
