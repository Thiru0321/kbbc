import Flutter
import UIKit

final class SecureQRPlatformView: NSObject, FlutterPlatformView {
  private let qrView: SecureQRView

  init(
    frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?,
    binaryMessenger messenger: FlutterBinaryMessenger?
  ) {
    qrView = SecureQRView(frame: frame)
    super.init()
    qrView.updateFromPngData(Self.pngData(from: args))
  }

  func view() -> UIView {
    qrView
  }

  func dispose() {
    qrView.updateFromPngData(nil)
  }

  private static func pngData(from args: Any?) -> Data? {
    guard let dict = args as? [String: Any] else {
      return nil
    }
    if let typed = dict["qrPngBytes"] as? FlutterStandardTypedData {
      return typed.data
    }
    if let data = dict["qrPngBytes"] as? Data {
      return data
    }
    return nil
  }
}
