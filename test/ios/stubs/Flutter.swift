@_exported import UIKit
import Foundation

public typealias FlutterResult = (Any?) -> Void

public let FlutterMethodNotImplemented = NSObject()

public class FlutterError: NSObject {
  public let code: String
  public let message: String?
  public let details: Any?

  public init(code: String, message: String?, details: Any?) {
    self.code = code
    self.message = message
    self.details = details
  }
}

public class FlutterMethodCall: NSObject {
  public let method: String
  public let arguments: Any?

  public init(methodName: String, arguments: Any?) {
    self.method = methodName
    self.arguments = arguments
  }
}
