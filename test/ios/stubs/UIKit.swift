import Foundation

public protocol UIApplicationDelegate: AnyObject {
  var window: UIWindow? { get set }
}

public protocol UIWindowSceneDelegate: AnyObject {
  var window: UIWindow? { get set }
}

public enum UISceneSessionRole {
  case windowApplication
}

public class UISceneSession {
  public var role: UISceneSessionRole = .windowApplication
  public init() {}
}

public class UIScene {
  public var session = UISceneSession()
  public weak var delegate: AnyObject?
  public init() {}
}

public class UIViewController {
  public init() {}
}

public class UIWindow {
  public var rootViewController: UIViewController?
  public init() {}
}

public class UIApplication {
  public static let shared = UIApplication()
  public weak var delegate: UIApplicationDelegate?
  public var connectedScenes: Set<UIScene> = []
  private init() {}
}

extension UIScene: Hashable {
  public static func == (lhs: UIScene, rhs: UIScene) -> Bool {
    lhs === rhs
  }

  public func hash(into hasher: inout Hasher) {
    hasher.combine(ObjectIdentifier(self))
  }
}
