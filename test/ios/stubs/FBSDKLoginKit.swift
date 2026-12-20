import Foundation
import UIKit

public struct Permission: Hashable {
  public let name: String
  public init(_ name: String) {
    self.name = name
  }
}

public class AccessToken {
  public static var current: AccessToken?
  public var isExpired = false
  public var tokenString = "token"
  public var userID = "user"
  public var expirationDate = Date()
  public var appID = "app"
  public var permissions: Set<Permission> = []
  public var declinedPermissions: Set<Permission> = []
  public init() {}
}

public class AuthenticationToken {
  public static var current: AuthenticationToken?
  public var tokenString = "auth"
  public var nonce = "nonce"
  public init() {}
}

public class Profile {
  public static var current: Profile?
  public var userID = "user"
  public var email: String?
  public var name: String?
  public init() {}
}

public enum LoginTracking {
  case enabled
  case limited
}

public struct LoginConfiguration {
  public var permissions: [String]
  public var tracking: LoginTracking
  public var nonce: String

  public init?(permissions: [String], tracking: LoginTracking, nonce: String) {
    self.permissions = permissions
    self.tracking = tracking
    self.nonce = nonce
  }
}

public enum LoginManagerLoginResult {
  case success(granted: Set<Permission>, declined: Set<Permission>, token: AccessToken?)
  case cancelled
  case failed(Error)
}

public class LoginManager {
  public static var logInCallCount = 0
  public static var heldCompletion: ((LoginManagerLoginResult) -> Void)?

  public init() {}

  public func logIn(
    viewController: UIViewController,
    configuration: LoginConfiguration,
    completion: @escaping (LoginManagerLoginResult) -> Void
  ) {
    LoginManager.logInCallCount += 1
    LoginManager.heldCompletion = completion
  }

  public func logOut() {}
}

public class GraphRequest {
  public init(graphPath: String, parameters: [String: Any]) {}

  public func start(completion: @escaping (Any?, Any?, Error?) -> Void) {
    completion(nil, nil, nil)
  }
}

public class Settings {
  public static let shared = Settings()
  public var isAdvertiserTrackingEnabled = true
  public var isAutoLogAppEventsEnabled = false
  private init() {}
}

public class _DomainHandler {
  public static func sharedInstance() -> _DomainHandler {
    _DomainHandler()
  }

  public func isDomainHandlingEnabled() -> Bool {
    false
  }
}
