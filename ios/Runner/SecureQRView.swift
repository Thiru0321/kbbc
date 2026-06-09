import UIKit

/// Hosts the profile QR as a native `UIImageView` (used from Flutter via
/// `UiKitView` / `secure-qr-view`).
final class SecureQRView: UIView {
  private let imageView = UIImageView()

  override init(frame: CGRect) {
    super.init(frame: frame)
    backgroundColor = .white
    imageView.contentMode = .scaleAspectFit
    imageView.translatesAutoresizingMaskIntoConstraints = false
    addSubview(imageView)
    NSLayoutConstraint.activate([
      imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
      imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
      imageView.topAnchor.constraint(equalTo: topAnchor),
      imageView.bottomAnchor.constraint(equalTo: bottomAnchor),
    ])
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  func updateFromPngData(_ data: Data?) {
    if let data = data, let image = UIImage(data: data) {
      imageView.image = image
    } else {
      imageView.image = nil
    }
  }
}
