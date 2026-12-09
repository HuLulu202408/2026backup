import AVFoundation
import CoreImage
import Foundation
import ObjectiveC.runtime
import StoreKit
import UIKit

// MARK: - Foundation helpers

private let jrShanghai = TimeZone(identifier: "Asia/Shanghai") ?? .current

private func jrDateFormatter(_ format: String, timeZone: String) -> DateFormatter {
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(identifier: timeZone) ?? .current
    formatter.dateFormat = format
    return formatter
}

extension String {
    /// Converts the string to an integer. Invalid and empty values map to zero,
    /// matching the permissive conversion used by the original helper.
    public func wh_toInt() -> Int { Int(trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 }

    public func wh_double() -> Double { Double(trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0 }

    public func wh_toTimeStamp(_ dateFormat: String = "yyyy-MM-dd HH:mm:ss", timeZone: String = "Asia/Shanghai") -> Int {
        guard let date = jrDateFormatter(dateFormat, timeZone: timeZone).date(from: self) else { return 0 }
        return Int(date.timeIntervalSince1970)
    }

    public func wh_range(of string: String) -> NSRange {
        let range = (self as NSString).range(of: string)
        return range.location == NSNotFound ? NSRange(location: NSNotFound, length: 0) : range
    }

    public func wh_getDictionary() -> [String: Any] {
        guard let data = data(using: .utf8),
              let value = try? JSONSerialization.jsonObject(with: data),
              let dictionary = value as? [String: Any] else { return [:] }
        return dictionary
    }

    public func wh_getArray() -> [Any] {
        guard let data = data(using: .utf8),
              let value = try? JSONSerialization.jsonObject(with: data),
              let array = value as? [Any] else { return [] }
        return array
    }

    public func wh_validateIdentityCard() -> Bool {
        let value = uppercased()
        guard value.range(of: #"^\d{17}[0-9X]$"#, options: .regularExpression) != nil else { return false }
        let dates = String(value.prefix(6)) + String(value.dropFirst(8).prefix(8))
        guard dates.range(of: #"^\d{14}$"#, options: .regularExpression) != nil else { return false }
        let datePart = String(value.dropFirst(6).prefix(8))
        guard jrDateFormatter("yyyyMMdd", timeZone: "Asia/Shanghai").date(from: datePart) != nil else { return false }
        let weights = [7, 9, 10, 5, 8, 4, 2, 1, 6, 3, 7, 9, 10, 5, 8, 4, 2]
        let checks = Array("10X98765432")
        let sum = zip(value.prefix(17), weights).reduce(0) { $0 + (Int(String($1.0)) ?? 0) * $1.1 }
        return checks[sum % 11] == value.last!
    }

    public func wh_IDCardIsMale() -> Bool? {
        guard wh_validateIdentityCard(), count >= 17 else { return nil }
        return Int(String(Array(self)[16])) .map { $0 % 2 == 1 }
    }

    public func wh_IDCardBirthday(from dateFormat: String) -> Date? {
        guard wh_validateIdentityCard() else { return nil }
        let source = String(dropFirst(6).prefix(8))
        return jrDateFormatter("yyyyMMdd", timeZone: "Asia/Shanghai").date(from: source).flatMap {
            // The caller controls the output format through the same formatter API.
            let formatted = jrDateFormatter(dateFormat, timeZone: "Asia/Shanghai").string(from: $0)
            return jrDateFormatter(dateFormat, timeZone: "Asia/Shanghai").date(from: formatted)
        }
    }

    public static func wh_directoriy(of cachesName: String) -> String {
        let base = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first!
        let directory = base.appendingPathComponent(cachesName, isDirectory: true)
        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        return directory.path
    }

    public static func wh_getDirectoriyFiles(with cachesName: String) -> [String] {
        let path = wh_directoriy(of: cachesName)
        return (try? FileManager.default.contentsOfDirectory(atPath: path)) ?? []
    }

    public func containsChineseCharacters() -> Bool {
        range(of: #"[\u4e00-\u9fff]"#, options: .regularExpression) != nil
    }
}

extension Dictionary {
    public func wh_JsonString() -> String {
        guard JSONSerialization.isValidJSONObject(self),
              let data = try? JSONSerialization.data(withJSONObject: self, options: []) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }
}

extension Array {
    public func wh_JsonString() -> String {
        guard JSONSerialization.isValidJSONObject(self),
              let data = try? JSONSerialization.data(withJSONObject: self, options: []) else { return "" }
        return String(data: data, encoding: .utf8) ?? ""
    }
}

extension Int {
    public func wh_timeForDate(_ dateFormat: String = "yyyy-MM-dd", timeZone: String = "Asia/Shanghai") -> String {
        jrDateFormatter(dateFormat, timeZone: timeZone).string(from: Date(timeIntervalSince1970: TimeInterval(self)))
    }

    public func wh_weekDay(weekDays: [String] = ["周日", "周一", "周二", "周三", "周四", "周五", "周六"]) -> String {
        guard weekDays.count == 7 else { return "" }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = jrShanghai
        let index = calendar.component(.weekday, from: Date(timeIntervalSince1970: TimeInterval(self))) - 1
        return weekDays[index]
    }

    public func wh_timeToClock() -> String {
        let seconds = Swift.max(0, self)
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

extension Date {
    public var timeStamp: String { String(Int(timeIntervalSince1970)) }
    public var millisecond: String { String(Int(timeIntervalSince1970 * 1000)) }
}

extension UINavigationController {
    @MainActor public func wh_setBackground(color: UIColor, textColor: UIColor = .black, font: UIFont = .systemFont(ofSize: 16, weight: .medium)) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = color
        appearance.titleTextAttributes = [.foregroundColor: textColor, .font: font]
        appearance.largeTitleTextAttributes = [.foregroundColor: textColor, .font: font]
        navigationBar.standardAppearance = appearance
        navigationBar.scrollEdgeAppearance = appearance
        navigationBar.compactAppearance = appearance
        navigationBar.tintColor = textColor
    }
}

// MARK: - Image helpers

extension UIImage {
    public static func wh_pureImage(color: UIColor) -> UIImage? {
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1))
        return renderer.image { color.setFill(); $0.fill(CGRect(x: 0, y: 0, width: 1, height: 1)) }
    }

    public func wh_scale(_ size: CGSize) -> UIImage {
        guard size.width > 0, size.height > 0 else { return self }
        return UIGraphicsImageRenderer(size: size).image { _ in draw(in: CGRect(origin: .zero, size: size)) }
    }

    public static func wh_imageGetLocal(video path: String, seconds: Double = 1) -> UIImage? {
        let url: URL
        if path.hasPrefix("/") { url = URL(fileURLWithPath: path) }
        else if let resource = Bundle.main.url(forResource: path, withExtension: nil) { url = resource }
        else { return nil }
        let asset = AVAsset(url: url)
        let generator = AVAssetImageGenerator(asset: asset)
        generator.appliesPreferredTrackTransform = true
        return try? UIImage(cgImage: generator.copyCGImage(at: CMTime(seconds: max(0, seconds), preferredTimescale: 600), actualTime: nil))
    }

    public static func wh_image(imageName: String, with bundleName: String, in directory: String? = nil) -> UIImage? {
        let bundle = Bundle.main.path(forResource: bundleName, ofType: "bundle").flatMap(Bundle.init(path:)) ?? Bundle.main
        let path = directory.map { (bundle.resourcePath as NSString?)?.appendingPathComponent($0) }.flatMap { $0 }
        return path.flatMap { UIImage(named: imageName, in: bundle, compatibleWith: nil) ?? UIImage(contentsOfFile: ($0 as NSString).appendingPathComponent(imageName)) }
            ?? UIImage(named: imageName, in: bundle, compatibleWith: nil)
    }

    public static func wh_imageDraw(qrcode: String, size: CGFloat = 300) -> UIImage? {
        guard let data = qrcode.data(using: .utf8), let filter = CIFilter(name: "CIQRCodeGenerator") else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("M", forKey: "inputCorrectionLevel")
        guard let output = filter.outputImage else { return nil }
        let extent = output.extent.integral
        let scale = max(1, floor(size / max(extent.width, extent.height)))
        let transformed = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let context = CIContext(options: nil)
        guard let cgImage = context.createCGImage(transformed, from: transformed.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

// MARK: - UIKit associated storage

private final class JRBox<T>: NSObject { var value: T; init(_ value: T) { self.value = value } }
private var jrGradientColorsKey: UInt8 = 0
private var jrGradientLocationsKey: UInt8 = 0
private var jrGradientStyleKey: UInt8 = 0
private var jrCountdownKey: UInt8 = 0
private var jrCountdownEndKey: UInt8 = 0
private var jrCountdownActionKey: UInt8 = 0
private var jrCountdownTargetKey: UInt8 = 0
private var jrLoadingKey: UInt8 = 0

extension UIView {
    @MainActor public var cornerRadius: CGFloat { get { layer.cornerRadius } set { layer.cornerRadius = newValue } }
    @MainActor public var masksToBounds: Bool { get { layer.masksToBounds } set { layer.masksToBounds = newValue } }
    @MainActor public var borderWidth: CGFloat { get { layer.borderWidth } set { layer.borderWidth = newValue } }
    @MainActor public var borderColor: UIColor {
        get { UIColor(cgColor: layer.borderColor ?? UIColor.clear.cgColor) }
        set { layer.borderColor = newValue.cgColor }
    }

    @MainActor public func wh_setupBlurEffect() {
        guard !subviews.contains(where: { $0.tag == 0x4A52424C }) else { return }
        let effectView = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
        effectView.tag = 0x4A52424C
        effectView.frame = bounds
        effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        insertSubview(effectView, at: 0)
    }

    public enum JRShadowSideStyle { case top, bottom, left, right, noTop, all }

    @MainActor public func wh_setupShadow(_ color: UIColor = .hexColor("dfdfdf"), opacity: Float = 1, radius: CGFloat = 5, width: CGFloat = 1, style: JRShadowSideStyle = .noTop) {
        layer.shadowColor = color.cgColor
        layer.shadowOpacity = opacity
        layer.shadowRadius = radius
        let x: CGFloat = style == .left ? -width : style == .right ? width : 0
        let y: CGFloat = style == .top ? -width : style == .bottom || style == .noTop ? width : 0
        layer.shadowOffset = CGSize(width: x, height: y)
        layer.masksToBounds = false
    }

    @MainActor public func wh_clipToImage() -> UIImage? { convertToImage() }

    @MainActor public func wh_getCurrentViewController() -> UIViewController? {
        var responder: UIResponder? = self
        while let next = responder?.next { responder = next; if let controller = responder as? UIViewController { return controller } }
        return nil
    }

    public enum JRGradientStyle { case leftToRight, topToBottom, upperDiagonal, lowerDiagonal }

    @MainActor public var backgroundColors: [UIColor] {
        get { (objc_getAssociatedObject(self, &jrGradientColorsKey) as? JRBox<[UIColor]>)?.value ?? [] }
        set {
            objc_setAssociatedObject(self, &jrGradientColorsKey, JRBox(newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            applyJRGradient()
        }
    }

    @MainActor public var locations: [NSNumber] {
        get { (objc_getAssociatedObject(self, &jrGradientLocationsKey) as? JRBox<[NSNumber]>)?.value ?? [] }
        set {
            objc_setAssociatedObject(self, &jrGradientLocationsKey, JRBox(newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            applyJRGradient()
        }
    }

    @MainActor public var gradientStyle: JRGradientStyle {
        get { (objc_getAssociatedObject(self, &jrGradientStyleKey) as? JRBox<JRGradientStyle>)?.value ?? .leftToRight }
        set {
            objc_setAssociatedObject(self, &jrGradientStyleKey, JRBox(newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            applyJRGradient()
        }
    }

    @MainActor private func applyJRGradient() {
        guard !backgroundColors.isEmpty else { return }
        let gradient: CAGradientLayer
        if let existing = layer.sublayers?.compactMap({ $0 as? CAGradientLayer }).first { gradient = existing } else { gradient = CAGradientLayer(); layer.insertSublayer(gradient, at: 0) }
        gradient.frame = bounds
        gradient.colors = backgroundColors.map(\.cgColor)
        gradient.locations = locations.isEmpty ? nil : locations
        switch gradientStyle {
        case .leftToRight: gradient.startPoint = CGPoint(x: 0, y: 0.5); gradient.endPoint = CGPoint(x: 1, y: 0.5)
        case .topToBottom: gradient.startPoint = CGPoint(x: 0.5, y: 0); gradient.endPoint = CGPoint(x: 0.5, y: 1)
        case .upperDiagonal: gradient.startPoint = CGPoint(x: 0, y: 0); gradient.endPoint = CGPoint(x: 1, y: 1)
        case .lowerDiagonal: gradient.startPoint = CGPoint(x: 0, y: 1); gradient.endPoint = CGPoint(x: 1, y: 0)
        }
    }

    @MainActor public func shake() {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.values = [-8, 8, -6, 6, -3, 3, 0]
        animation.duration = 0.35
        layer.add(animation, forKey: "jr.shake")
    }

    @MainActor public func convertToImage() -> UIImage {
        let renderer = UIGraphicsImageRenderer(bounds: bounds)
        return renderer.image { layer.render(in: $0.cgContext) }
    }

    @MainActor public func getSafeAreaInsets() -> UIEdgeInsets {
        if #available(iOS 11.0, *) { return safeAreaInsets }
        return .zero
    }
}

extension UILabel { @MainActor override open class var layerClass: AnyClass { CAGradientLayer.self } }
extension UIButton { @MainActor override open class var layerClass: AnyClass { CAGradientLayer.self } }

extension UIColor {
    public static var randomColor: UIColor { UIColor(red: .random(in: 0...1), green: .random(in: 0...1), blue: .random(in: 0...1), alpha: 1) }

    public var hexString: String? {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        guard getRed(&red, green: &green, blue: &blue, alpha: &alpha) else { return nil }
        return String(format: "#%02X%02X%02X", Int(red * 255), Int(green * 255), Int(blue * 255))
    }

    public static func hexColor(_ hexStr: String, alpha: CGFloat = 1) -> UIColor {
        var value = hexStr.trimmingCharacters(in: .whitespacesAndNewlines).replacingOccurrences(of: "#", with: "")
        if value.count == 3 { value = value.map { "\($0)\($0)" }.joined() }
        if value.count == 8 { value = String(value.prefix(6)) }
        guard let number = UInt64(value, radix: 16) else { return .clear }
        return UIColor(red: CGFloat((number >> 16) & 0xFF) / 255, green: CGFloat((number >> 8) & 0xFF) / 255, blue: CGFloat(number & 0xFF) / 255, alpha: alpha)
    }

    public static func hexColor(_ hex: Int, alpha: CGFloat = 1) -> UIColor {
        return hexColor(String(format: "%06X", hex), alpha: alpha)
    }
}

// MARK: - Buttons and navigation bars

extension UIButton {
    public enum JRButtonImageStyle { case top, left, bottom, right }

    @MainActor public func wh_imageLayout(_ style: JRButtonImageStyle = .left, space: CGFloat = 5) {
        guard let imageSize = imageView?.intrinsicContentSize, let titleSize = titleLabel?.intrinsicContentSize else { return }
        let half = space / 2
        switch style {
        case .left:
            imageEdgeInsets = UIEdgeInsets(top: 0, left: -half, bottom: 0, right: half)
            titleEdgeInsets = UIEdgeInsets(top: 0, left: half, bottom: 0, right: -half)
        case .right:
            imageEdgeInsets = UIEdgeInsets(top: 0, left: titleSize.width + half, bottom: 0, right: -titleSize.width - half)
            titleEdgeInsets = UIEdgeInsets(top: 0, left: -imageSize.width - half, bottom: 0, right: imageSize.width + half)
        case .top:
            imageEdgeInsets = UIEdgeInsets(top: -titleSize.height - half, left: titleSize.width / 2, bottom: titleSize.height + half, right: -titleSize.width / 2)
            titleEdgeInsets = UIEdgeInsets(top: imageSize.height + half, left: -imageSize.width / 2, bottom: -imageSize.height - half, right: imageSize.width / 2)
        case .bottom:
            imageEdgeInsets = UIEdgeInsets(top: titleSize.height + half, left: titleSize.width / 2, bottom: -titleSize.height - half, right: -titleSize.width / 2)
            titleEdgeInsets = UIEdgeInsets(top: -imageSize.height - half, left: -imageSize.width / 2, bottom: imageSize.height + half, right: imageSize.width / 2)
        }
    }

    @MainActor public func wh_addCountdownTarget(timeInterval: Int, targetHandler: @escaping (@escaping (Bool) -> Void) -> Void, actionHandler: @escaping (UIButton, Int) -> Void, endHandler: @escaping (UIButton) -> Void) {
        objc_setAssociatedObject(self, &jrCountdownKey, timeInterval, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &jrCountdownActionKey, actionHandler, .OBJC_ASSOCIATION_COPY_NONATOMIC)
        objc_setAssociatedObject(self, &jrCountdownEndKey, endHandler, .OBJC_ASSOCIATION_COPY_NONATOMIC)
        objc_setAssociatedObject(self, &jrCountdownTargetKey, targetHandler, .OBJC_ASSOCIATION_COPY_NONATOMIC)
        targetHandler { [weak self] accepted in
            guard accepted else { return }
            self?.countDownAction()
        }
    }

    @objc @MainActor public dynamic func countDownAction() {
        var remaining = (objc_getAssociatedObject(self, &jrCountdownKey) as? Int) ?? 0
        guard remaining > 0 else { (objc_getAssociatedObject(self, &jrCountdownEndKey) as? (UIButton) -> Void)?(self); return }
        isEnabled = false
        (objc_getAssociatedObject(self, &jrCountdownActionKey) as? (UIButton, Int) -> Void)?(self, remaining)
        remaining -= 1
        objc_setAssociatedObject(self, &jrCountdownKey, remaining, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        if remaining > 0 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in self?.countDownAction() }
        } else {
            isEnabled = true
            (objc_getAssociatedObject(self, &jrCountdownEndKey) as? (UIButton) -> Void)?(self)
        }
    }

    @MainActor public func showLoading(_ title: String? = nil) {
        let indicator: UIActivityIndicatorView
        if let existing = objc_getAssociatedObject(self, &jrLoadingKey) as? UIActivityIndicatorView { indicator = existing }
        else {
            indicator = UIActivityIndicatorView(style: .medium)
            objc_setAssociatedObject(self, &jrLoadingKey, indicator, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
        if let title { setTitle(title, for: .normal) }
        indicator.center = CGPoint(x: bounds.midX, y: bounds.midY)
        indicator.startAnimating()
        addSubview(indicator)
        isEnabled = false
    }

    @MainActor public func hideLoading(withTitle title: String) {
        setTitle(title, for: .normal)
        (objc_getAssociatedObject(self, &jrLoadingKey) as? UIActivityIndicatorView)?.removeFromSuperview()
        isEnabled = true
    }
}

extension UINavigationBar {
    @MainActor public func wh_setbackgroundImage(image: UIImage?) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithTransparentBackground()
        appearance.backgroundImage = image
        standardAppearance = appearance
        scrollEdgeAppearance = appearance
    }
}

// MARK: - Player

public typealias JRStatus = AVPlayer.Status
public typealias JRItemStatus = AVPlayerItem.Status
public typealias JRTimeRange = CMTimeRange

public protocol JRPlayerDelegate: AnyObject {
    func playerVideo(_ player: JRPlayerView, statusPlayer: JRStatus, error: Error?)
    func playerVideo(_ player: JRPlayerView, statusItemPlayer: JRItemStatus, error: Error?)
    func playerVideo(_ player: JRPlayerView, loadedTimeRanges: [JRTimeRange])
    func playerVideo(_ player: JRPlayerView, duration: Double)
    func playerVideo(_ player: JRPlayerView, currentTime: Double)
    func playerVideo(_ player: JRPlayerView, rate: Float)
    func playerVideo(playerFinished player: JRPlayerView)
    func playerVideo(playerFinishAll player: JRPlayerView)
}

public extension JRPlayerDelegate {
    func playerVideo(_ player: JRPlayerView, statusPlayer: JRStatus, error: Error?) {}
    func playerVideo(_ player: JRPlayerView, statusItemPlayer: JRItemStatus, error: Error?) {}
    func playerVideo(_ player: JRPlayerView, loadedTimeRanges: [JRTimeRange]) {}
    func playerVideo(_ player: JRPlayerView, duration: Double) {}
    func playerVideo(_ player: JRPlayerView, currentTime: Double) {}
    func playerVideo(_ player: JRPlayerView, rate: Float) {}
    func playerVideo(playerFinished player: JRPlayerView) {}
    func playerVideo(playerFinishAll player: JRPlayerView) {}
}

public enum JRPlayerViewFillMode: Hashable {
    case resizeAspect, resizeAspectFill, resize
    fileprivate var videoGravity: AVLayerVideoGravity {
        switch self { case .resizeAspect: return .resizeAspect; case .resizeAspectFill: return .resizeAspectFill; case .resize: return .resize }
    }
}

@MainActor public class JRPlayerView: UIView {
    private var player: AVPlayer?
    private var observedItem: AVPlayerItem?
    private var timeObserver: Any?
    private var itemEndObserver: NSObjectProtocol?
    private var currentURL: URL?
    public weak var delegate: JRPlayerDelegate?
    public var looping = false
    public var trial = false
    public override class var layerClass: AnyClass { AVPlayerLayer.self }
    private var avLayer: AVPlayerLayer { layer as! AVPlayerLayer }

    public var fillModel: JRPlayerViewFillMode = .resizeAspect { didSet { avLayer.videoGravity = fillModel.videoGravity } }
    public var currentTime: Double {
        get { player?.currentTime().seconds ?? 0 }
        set { player?.seek(to: CMTime(seconds: max(0, newValue), preferredTimescale: 600)) }
    }
    public var currentUrl: URL? { currentURL }
    public var interval: CMTime = CMTime(seconds: 0.5, preferredTimescale: 600) { didSet { removeCurrentTimeObserver(); addCurrentTimeObserver() } }
    public var rate: Float { get { player?.rate ?? 0 } set { player?.rate = newValue; delegate?.playerVideo(self, rate: newValue) } }

    public init() { super.init(frame: .zero); configure() }
    public override init(frame: CGRect) { super.init(frame: frame); configure() }
    public required init?(coder: NSCoder) { super.init(coder: coder); configure() }

    private func configure() {
        avLayer.videoGravity = fillModel.videoGravity
        itemEndObserver = NotificationCenter.default.addObserver(forName: .AVPlayerItemDidPlayToEndTime, object: nil, queue: .main) { [weak self] note in
            guard let self, let item = self.player?.currentItem, note.object as? AVPlayerItem === item else { return }
            self.delegate?.playerVideo(playerFinished: self)
            if self.looping { item.seek(to: .zero); self.player?.play() } else { self.delegate?.playerVideo(playerFinishAll: self) }
        }
    }

    deinit {
        if let itemEndObserver { NotificationCenter.default.removeObserver(itemEndObserver) }
        if let timeObserver, let player { player.removeTimeObserver(timeObserver) }
        if let player { player.removeObserver(self, forKeyPath: #keyPath(AVPlayer.status)) }
        if let item = observedItem {
            item.removeObserver(self, forKeyPath: #keyPath(AVPlayerItem.status))
            item.removeObserver(self, forKeyPath: #keyPath(AVPlayerItem.loadedTimeRanges))
            item.removeObserver(self, forKeyPath: #keyPath(AVPlayerItem.duration))
        }
    }

    fileprivate func setupUrl(string: String) -> URL? {
        if let url = URL(string: string), url.scheme != nil { return url }
        return Bundle.main.url(forResource: string, withExtension: nil)
    }

    public func play() { player?.play(); delegate?.playerVideo(self, rate: player?.rate ?? 0) }
    public func pause() { player?.pause(); delegate?.playerVideo(self, rate: 0) }
    public func stop() { player?.pause(); player?.seek(to: .zero); delegate?.playerVideo(self, currentTime: 0) }
    public func volume(_ value: Double) { player?.volume = Float(max(0, min(1, value))) }

    public func replaceCurrentItem(with urlString: String, auto: Bool = true) {
        resetPlayer()
        guard let url = setupUrl(string: urlString) else { return }
        currentURL = url
        let item = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: item)
        player?.addObserver(self, forKeyPath: #keyPath(AVPlayer.status), options: [.new], context: nil)
        item.addObserver(self, forKeyPath: #keyPath(AVPlayerItem.status), options: [.new], context: nil)
        item.addObserver(self, forKeyPath: #keyPath(AVPlayerItem.loadedTimeRanges), options: [.new], context: nil)
        item.addObserver(self, forKeyPath: #keyPath(AVPlayerItem.duration), options: [.new], context: nil)
        observedItem = item
        avLayer.player = player
        addCurrentTimeObserver()
        if auto { player?.play() }
    }

    public func resetPlayer() {
        removeCurrentTimeObserver()
        if let player { player.removeObserver(self, forKeyPath: #keyPath(AVPlayer.status)); player.pause() }
        if let item = observedItem {
            item.removeObserver(self, forKeyPath: #keyPath(AVPlayerItem.status))
            item.removeObserver(self, forKeyPath: #keyPath(AVPlayerItem.loadedTimeRanges))
            item.removeObserver(self, forKeyPath: #keyPath(AVPlayerItem.duration))
        }
        observedItem = nil; player = nil; avLayer.player = nil; currentURL = nil
    }
    public func availableDuration() -> CMTimeRange { player?.currentItem?.loadedTimeRanges.first?.timeRangeValue ?? CMTimeRange(start: .zero, duration: .zero) }

    private func addCurrentTimeObserver() {
        guard let player, timeObserver == nil else { return }
        let interval = interval
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            guard let self else { return }
            self.delegate?.playerVideo(self, currentTime: time.seconds)
            if let duration = self.player?.currentItem?.duration.seconds, duration.isFinite { self.delegate?.playerVideo(self, duration: duration) }
            if let ranges = self.player?.currentItem?.loadedTimeRanges.map(\.timeRangeValue) { self.delegate?.playerVideo(self, loadedTimeRanges: ranges) }
        }
    }

    private func removeCurrentTimeObserver() { if let timeObserver, let player { player.removeTimeObserver(timeObserver); self.timeObserver = nil } }

    public override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey: Any]?, context: UnsafeMutableRawPointer?) {
        if let player = object as? AVPlayer, keyPath == #keyPath(AVPlayer.status) {
            delegate?.playerVideo(self, statusPlayer: player.status, error: player.error)
        } else if let item = object as? AVPlayerItem {
            if keyPath == #keyPath(AVPlayerItem.status) { delegate?.playerVideo(self, statusItemPlayer: item.status, error: item.error) }
            if keyPath == #keyPath(AVPlayerItem.loadedTimeRanges) { delegate?.playerVideo(self, loadedTimeRanges: item.loadedTimeRanges.map(\.timeRangeValue)) }
            if keyPath == #keyPath(AVPlayerItem.duration), item.duration.seconds.isFinite { delegate?.playerVideo(self, duration: item.duration.seconds) }
        }
    }

    public func screenshot() throws -> UIImage? {
        guard let playerItem = player?.currentItem else { return nil }
        let generator = AVAssetImageGenerator(asset: playerItem.asset); generator.appliesPreferredTrackTransform = true
        return try UIImage(cgImage: generator.copyCGImage(at: playerItem.currentTime(), actualTime: nil))
    }

    public func screenshotTime(_ time: Double? = nil) throws -> (UIImage, photoTime: CMTime)? {
        guard let asset = player?.currentItem?.asset else { return nil }
        let photoTime = CMTime(seconds: time ?? currentTime, preferredTimescale: 600)
        let generator = AVAssetImageGenerator(asset: asset); generator.appliesPreferredTrackTransform = true
        return (UIImage(cgImage: try generator.copyCGImage(at: photoTime, actualTime: nil)), photoTime)
    }
}

// MARK: - Reusable cells and collection-in-table helper

@MainActor public class JRTableCollectionConfigure: NSObject {
    fileprivate var sectionInset: UIEdgeInsets = .zero
    fileprivate var interitemSpacing: CGFloat = 0
    fileprivate var lineSpacing: CGFloat = 0
    fileprivate var cellName = "UICollectionViewCell"
    fileprivate var itemSize = CGSize(width: 44, height: 44)
    fileprivate var cellProvider: ((UICollectionView, IndexPath, Any) -> UICollectionViewCell)?
    fileprivate var selectionProvider: ((UICollectionView, IndexPath, Any) -> Void)?

    public func setSectionInset(by sectionInset: UIEdgeInsets) -> Self { self.sectionInset = sectionInset; return self }
    public func setInteritemSpacing(by minimumInteritemSpacing: CGFloat) -> Self { interitemSpacing = minimumInteritemSpacing; return self }
    public func setLineSpacing(by minimumLineSpacing: CGFloat) -> Self { lineSpacing = minimumLineSpacing; return self }
    public func setCollectionViewCell(by cellName: String, itemSize: CGSize, collectionViewCell: @escaping (UICollectionView, IndexPath, Any) -> UICollectionViewCell, collectionDidSelectItem: ((UICollectionView, IndexPath, Any) -> Void)? = nil) -> Self {
        self.cellName = cellName; self.itemSize = itemSize; self.cellProvider = collectionViewCell; self.selectionProvider = collectionDidSelectItem; return self
    }
}

@MainActor open class JRTableViewCell: UITableViewCell {
    public static func cell<T: UITableViewCell>(_ tableView: UITableView) -> T {
        let identifier = String(describing: T.self)
        tableView.register(T.self, forCellReuseIdentifier: identifier)
        return tableView.dequeueReusableCell(withIdentifier: identifier) as? T ?? T(style: .default, reuseIdentifier: identifier)
    }
}

@MainActor open class JRCollectionViewCell: UICollectionViewCell {
    public static var identifier: String { String(describing: self) }

    public static func cell<T: UICollectionViewCell>(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> T {
        let id = String(describing: T.self)
        collectionView.register(T.self, forCellWithReuseIdentifier: id)
        return collectionView.dequeueReusableCell(withReuseIdentifier: id, for: indexPath) as! T
    }
}

@MainActor public class JRTableCollectionCell: UITableViewCell, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    public var dataSource: [Any] = [] { didSet { collectionView?.reloadData(); invalidateIntrinsicContentSize() } }
    private var config: JRTableCollectionConfigure
    private var collectionView: UICollectionView?

    public static func cell(_ tableView: UITableView, config: JRTableCollectionConfigure) -> JRTableCollectionCell {
        let id = String(describing: JRTableCollectionCell.self)
        tableView.register(JRTableCollectionCell.self, forCellReuseIdentifier: id)
        let cell = tableView.dequeueReusableCell(withIdentifier: id) as? JRTableCollectionCell ?? JRTableCollectionCell(style: .default, reuseIdentifier: id, config: config)
        cell.config = config; cell.prepareCollectionView(); return cell
    }

    public static func getCellHeight() -> CGFloat { 44 }
    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) { config = JRTableCollectionConfigure(); super.init(style: style, reuseIdentifier: reuseIdentifier); prepareCollectionView() }
    fileprivate init(style: UITableViewCell.CellStyle, reuseIdentifier: String?, config: JRTableCollectionConfigure) { self.config = config; super.init(style: style, reuseIdentifier: reuseIdentifier); prepareCollectionView() }
    public required init?(coder: NSCoder) { config = JRTableCollectionConfigure(); super.init(coder: coder); prepareCollectionView() }

    private func prepareCollectionView() {
        if collectionView != nil { return }
        let layout = UICollectionViewFlowLayout(); layout.sectionInset = config.sectionInset; layout.minimumInteritemSpacing = config.interitemSpacing; layout.minimumLineSpacing = config.lineSpacing; layout.itemSize = config.itemSize
        let view = UICollectionView(frame: .zero, collectionViewLayout: layout)
        view.backgroundColor = .clear; view.dataSource = self; view.delegate = self; view.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(view)
        NSLayoutConstraint.activate([view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor), view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor), view.topAnchor.constraint(equalTo: contentView.topAnchor), view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor)])
        collectionView = view
    }

    public override func systemLayoutSizeFitting(_ targetSize: CGSize, withHorizontalFittingPriority horizontalFittingPriority: UILayoutPriority, verticalFittingPriority: UILayoutPriority) -> CGSize {
        let width = targetSize.width > 0 ? targetSize.width : bounds.width
        let columns = max(1, Int((width - config.sectionInset.left - config.sectionInset.right + config.interitemSpacing) / max(config.itemSize.width + config.interitemSpacing, 1)))
        let rows = Int(ceil(Double(dataSource.count) / Double(columns)))
        let height = config.sectionInset.top + config.sectionInset.bottom + CGFloat(rows) * config.itemSize.height + CGFloat(max(0, rows - 1)) * config.lineSpacing
        return CGSize(width: width, height: max(height, Self.getCellHeight()))
    }

    public func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { dataSource.count }
    public func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if let provider = config.cellProvider { return provider(collectionView, indexPath, dataSource[indexPath.item]) }
        let id = config.cellName; collectionView.register(UICollectionViewCell.self, forCellWithReuseIdentifier: id)
        return collectionView.dequeueReusableCell(withReuseIdentifier: id, for: indexPath)
    }
    public func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) { config.selectionProvider?(collectionView, indexPath, dataSource[indexPath.item]) }
}

// MARK: - Number entry controls

public enum JRKeyboardType: Hashable { case decimal, number, secury }
public enum JRCodeBorderStyle: Hashable { case limit, rounded }

public protocol JRNumberTextFieldDelegate: AnyObject { func done(_ numberTextField: JRNumberTextField, text: String) }

@MainActor public class JRNumberTextField: UIView, UITextFieldDelegate {
    private let textField = UITextField()
    public var maxLenght: Int = 0 { didSet { remain = max(0, maxLenght - text.count) } }
    public var remain: Int = 0
    public weak var delegate: JRNumberTextFieldDelegate?
    public var text: String { get { textField.text ?? "" } set { textField.text = newValue; remain = max(0, maxLenght - newValue.count) } }
    public var font: UIFont? { get { textField.font } set { textField.font = newValue } }
    public var textColor: UIColor? { get { textField.textColor } set { textField.textColor = newValue } }
    public var placeholder: String? { get { textField.placeholder } set { textField.placeholder = newValue } }
    public var textAlignment: NSTextAlignment { get { textField.textAlignment } set { textField.textAlignment = newValue } }
    public var keyboardType: JRKeyboardType = .number { didSet { textField.keyboardType = keyboardType.uiType } }
    public var borderStyle: UITextField.BorderStyle { get { textField.borderStyle } set { textField.borderStyle = newValue } }

    public override init(frame: CGRect) { super.init(frame: frame); setup() }
    public required init?(coder: NSCoder) { super.init(coder: coder); setup() }
    private func setup() { textField.delegate = self; textField.borderStyle = .none; textField.translatesAutoresizingMaskIntoConstraints = false; addSubview(textField); NSLayoutConstraint.activate([textField.leadingAnchor.constraint(equalTo: leadingAnchor), textField.trailingAnchor.constraint(equalTo: trailingAnchor), textField.topAnchor.constraint(equalTo: topAnchor), textField.bottomAnchor.constraint(equalTo: bottomAnchor)]) }
    public func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard string.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil || keyboardType == .decimal else { return false }
        let current = textField.text ?? ""
        guard let swiftRange = Range(range, in: current) else { return false }
        let result = current.replacingCharacters(in: swiftRange, with: string)
        guard maxLenght <= 0 || result.count <= maxLenght else { return false }
        remain = max(0, maxLenght - result.count)
        if maxLenght > 0 && result.count == maxLenght { DispatchQueue.main.async { self.delegate?.done(self, text: result) } }
        return true
    }
}

private extension JRKeyboardType {
    var uiType: UIKeyboardType { switch self { case .decimal: return .decimalPad; case .number: return .numberPad; case .secury: return .phonePad } }
}

@MainActor public class JRCodeNumberView: UIView, UITextFieldDelegate {
    public var codeNumberChangeBlock: ((String) -> Void)?
    public var isSecureTextEntry = false { didSet { fields.forEach { $0.isSecureTextEntry = isSecureTextEntry } } }
    public var inputTextNumber = 6 { didSet { rebuildFields() } }
    public var inputColor: UIColor = .label { didSet { fields.forEach { $0.textColor = inputColor } } }
    public var inputFont: UIFont = .systemFont(ofSize: 18) { didSet { fields.forEach { $0.font = inputFont } } }
    public var focusColor: UIColor = .systemBlue
    public var spreadColor: UIColor = .separator
    public var cursorColor: UIColor = .systemBlue
    public var keyboardType: JRKeyboardType = .number { didSet { fields.forEach { $0.keyboardType = keyboardType.uiType } } }
    public var borderStyle: JRCodeBorderStyle = .limit { didSet { setNeedsLayout() } }
    public var text: String { fields.compactMap(\.text).joined() }
    private var fields: [UITextField] = []
    public override init(frame: CGRect) { super.init(frame: frame); rebuildFields() }
    public required init?(coder: NSCoder) { super.init(coder: coder); rebuildFields() }
    private func rebuildFields() {
        fields.forEach { $0.removeFromSuperview() }; fields = []
        let stack = UIStackView(); stack.axis = .horizontal; stack.spacing = 8; stack.distribution = .fillEqually; stack.translatesAutoresizingMaskIntoConstraints = false; addSubview(stack)
        NSLayoutConstraint.activate([stack.leadingAnchor.constraint(equalTo: leadingAnchor), stack.trailingAnchor.constraint(equalTo: trailingAnchor), stack.topAnchor.constraint(equalTo: topAnchor), stack.bottomAnchor.constraint(equalTo: bottomAnchor)])
        for _ in 0..<max(1, inputTextNumber) { let field = UITextField(); field.delegate = self; field.textAlignment = .center; field.keyboardType = keyboardType.uiType; field.font = inputFont; field.textColor = inputColor; field.isSecureTextEntry = isSecureTextEntry; field.tintColor = cursorColor; field.layer.borderWidth = 1; field.layer.borderColor = spreadColor.cgColor; field.layer.cornerRadius = borderStyle == .rounded ? 6 : 0; stack.addArrangedSubview(field); fields.append(field) }
    }
    public override func draw(_ rect: CGRect) { super.draw(rect) }
    public func textFieldDidBeginEditing(_ textField: UITextField) { textField.layer.borderColor = focusColor.cgColor }
    public func textFieldDidEndEditing(_ textField: UITextField) { textField.layer.borderColor = spreadColor.cgColor }
    public func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard string.rangeOfCharacter(from: CharacterSet.decimalDigits.inverted) == nil else { return false }
        if string.isEmpty { textField.text = ""; codeNumberChangeBlock?(text); return false }
        textField.text = String(string.prefix(1)); codeNumberChangeBlock?(text)
        if let index = fields.firstIndex(of: textField), index + 1 < fields.count { fields[index + 1].becomeFirstResponder() } else { textField.resignFirstResponder() }
        return false
    }
}

// MARK: - Popover

@objc public enum JRPopoverViewType: Int { case up = 1, down = 2, left = 3, right = 4, auto = 5 }

@MainActor open class JRBubblePopView: UIView {
    private var dismissHandler: (() -> Void)?
    public override init(frame: CGRect) { super.init(frame: frame) }
    public required init?(coder: NSCoder) { super.init(coder: coder) }

    public func showView(_ view: UIView, color: UIColor = .white, directionType: JRPopoverViewType = .auto, sideOffset: CGFloat = 4, dismissHandler: (() -> Void)? = nil) {
        self.dismissHandler = dismissHandler
        backgroundColor = color
        let host = view.window ?? view.superview
        if let host {
            host.addSubview(self)
            let source = view.convert(view.bounds, to: host)
            let size = intrinsicContentSize == .zero ? bounds.size : intrinsicContentSize
            let point: CGPoint
            switch directionType {
            case .up: point = CGPoint(x: source.midX - size.width / 2, y: source.minY - size.height - sideOffset)
            case .down: point = CGPoint(x: source.midX - size.width / 2, y: source.maxY + sideOffset)
            case .left: point = CGPoint(x: source.minX - size.width - sideOffset, y: source.midY - size.height / 2)
            case .right: point = CGPoint(x: source.maxX + sideOffset, y: source.midY - size.height / 2)
            case .auto:
                point = source.maxY + size.height + sideOffset < host.bounds.height ? CGPoint(x: source.midX - size.width / 2, y: source.maxY + sideOffset) : CGPoint(x: source.midX - size.width / 2, y: source.minY - size.height - sideOffset)
            }
            frame = CGRect(origin: point, size: size)
        }
    }

    public func dismiss() { removeFromSuperview(); dismissHandler?(); dismissHandler = nil }
}

// MARK: - StoreKit models and payment manager

public struct JRInAppPayProduct: Codable {
    public var price: Double
    public var currencySymbol: String
    public var iapId: String
    public var title: String
    public init(price: Double = 0, currencySymbol: String = "", iapId: String = "", title: String = "") { self.price = price; self.currencySymbol = currencySymbol; self.iapId = iapId; self.title = title }
    private enum CodingKeys: String, CodingKey { case price, currencySymbol, iapId, title }
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        price = try values.decodeIfPresent(Double.self, forKey: .price) ?? 0
        currencySymbol = try values.decodeIfPresent(String.self, forKey: .currencySymbol) ?? ""
        iapId = try values.decodeIfPresent(String.self, forKey: .iapId) ?? ""
        title = try values.decodeIfPresent(String.self, forKey: .title) ?? ""
    }
}

public struct JRVerifyReceipt: Codable {
    public enum JRReceiptStatus: Int, Codable {
        case successful = 0, appStoreUnableToRead = 21000, receiptUncompliant = 21002, receiptUnableToVerify = 21003, keyError = 21004, orderServerError = 21005, receiptExpired = 21006, testEnvironmentError = 21007, productionEnvironmentError = 21008
        public var message: String {
            switch self { case .successful: return "成功"; case .appStoreUnableToRead: return "App Store 无法读取请求"; case .receiptUncompliant: return "收据格式不符合要求"; case .receiptUnableToVerify: return "收据无法验证"; case .keyError: return "共享密钥错误"; case .orderServerError: return "收据服务器暂时不可用"; case .receiptExpired: return "收据已过期"; case .testEnvironmentError: return "测试环境收据发送到生产环境"; case .productionEnvironmentError: return "生产环境收据发送到测试环境" }
        }
    }
    public struct ReceiptModel: Codable {
        public var receipt_type: String = ""
        public var app_item_id: Int = 0
        public var receipt_creation_date: String = ""
        public var bundle_id: String = ""
        public var original_purchase_date: String = ""
        public var adam_id: Int = 0
        public var receipt_creation_date_pst: String = ""
        public var request_date: String = ""
        public var request_date_pst: String = ""
        public var version_external_identifier: Int = 0
        public var request_date_ms: String = ""
        public var original_purchase_date_pst: String = ""
        public init(receipt_type: String = "", app_item_id: Int = 0, receipt_creation_date: String = "", bundle_id: String = "", original_purchase_date: String = "", adam_id: Int = 0, receipt_creation_date_pst: String = "", request_date: String = "", request_date_pst: String = "", version_external_identifier: Int = 0, request_date_ms: String = "", original_purchase_date_pst: String = "") { self.receipt_type = receipt_type; self.app_item_id = app_item_id; self.receipt_creation_date = receipt_creation_date; self.bundle_id = bundle_id; self.original_purchase_date = original_purchase_date; self.adam_id = adam_id; self.receipt_creation_date_pst = receipt_creation_date_pst; self.request_date = request_date; self.request_date_pst = request_date_pst; self.version_external_identifier = version_external_identifier; self.request_date_ms = request_date_ms; self.original_purchase_date_pst = original_purchase_date_pst }
        private enum CodingKeys: String, CodingKey { case receipt_type, app_item_id, receipt_creation_date, bundle_id, original_purchase_date, adam_id, receipt_creation_date_pst, request_date, request_date_pst, version_external_identifier, request_date_ms, original_purchase_date_pst }
        public init(from decoder: Decoder) throws {
            let values = try decoder.container(keyedBy: CodingKeys.self)
            receipt_type = try values.decodeIfPresent(String.self, forKey: .receipt_type) ?? ""
            app_item_id = try values.decodeIfPresent(Int.self, forKey: .app_item_id) ?? 0
            receipt_creation_date = try values.decodeIfPresent(String.self, forKey: .receipt_creation_date) ?? ""
            bundle_id = try values.decodeIfPresent(String.self, forKey: .bundle_id) ?? ""
            original_purchase_date = try values.decodeIfPresent(String.self, forKey: .original_purchase_date) ?? ""
            adam_id = try values.decodeIfPresent(Int.self, forKey: .adam_id) ?? 0
            receipt_creation_date_pst = try values.decodeIfPresent(String.self, forKey: .receipt_creation_date_pst) ?? ""
            request_date = try values.decodeIfPresent(String.self, forKey: .request_date) ?? ""
            request_date_pst = try values.decodeIfPresent(String.self, forKey: .request_date_pst) ?? ""
            version_external_identifier = try values.decodeIfPresent(Int.self, forKey: .version_external_identifier) ?? 0
            request_date_ms = try values.decodeIfPresent(String.self, forKey: .request_date_ms) ?? ""
            original_purchase_date_pst = try values.decodeIfPresent(String.self, forKey: .original_purchase_date_pst) ?? ""
        }
    }
    public var status: JRReceiptStatus
    public var environment: String
    public var receipt: ReceiptModel
    public init(status: JRReceiptStatus = .successful, environment: String = "", receipt: ReceiptModel = ReceiptModel()) { self.status = status; self.environment = environment; self.receipt = receipt }
    private enum CodingKeys: String, CodingKey { case status, environment, receipt }
    public init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        status = JRReceiptStatus(rawValue: try values.decodeIfPresent(Int.self, forKey: .status) ?? 0) ?? .receiptUnableToVerify
        environment = try values.decodeIfPresent(String.self, forKey: .environment) ?? ""
        receipt = try values.decodeIfPresent(ReceiptModel.self, forKey: .receipt) ?? ReceiptModel()
    }
}

public enum JRPaymentState: Hashable {
    case noPaymentPermission, addPaymentFailed, purchasing, purchased, cancel, restored, validationSuccess, validationFailed, failed, deferred, finished
    public var title: String {
        switch self { case .noPaymentPermission: return "无法支付"; case .addPaymentFailed: return "添加支付失败"; case .purchasing: return "支付中"; case .purchased: return "已购买"; case .cancel: return "已取消"; case .restored: return "已恢复"; case .validationSuccess: return "验证成功"; case .validationFailed: return "验证失败"; case .failed: return "支付失败"; case .deferred: return "等待处理"; case .finished: return "已完成" }
    }
}

public protocol JRInAppPurchaseDelegate: AnyObject {
    func in_purchase(_ manager: JRInAppPurchase, updatedTransaction state: JRPaymentState)
    func in_purchase(_ manager: JRInAppPurchase, products: [JRInAppPayProduct])
    func in_purchase(_ manager: JRInAppPurchase, orderId: String, receipt: String, handler: @escaping (Bool) -> Void)
}

public final class JRInAppPurchase: NSObject, SKProductsRequestDelegate, SKPaymentTransactionObserver {
    public static let sharedInstance = JRInAppPurchase()
    public weak var delegate: JRInAppPurchaseDelegate?
    private var productRequest: SKProductsRequest?
    private var orderId = ""
    private var verifyCompletion: ((JRVerifyReceipt?, Error?) -> Void)?
    public override init() { super.init(); SKPaymentQueue.default().add(self) }
    deinit { SKPaymentQueue.default().remove(self) }

    public func identifyCanMakePayment(widt productIds: Set<String>) {
        guard SKPaymentQueue.canMakePayments() else { delegate?.in_purchase(self, updatedTransaction: .noPaymentPermission); return }
        productRequest?.cancel(); let request = SKProductsRequest(productIdentifiers: productIds); productRequest = request; request.delegate = self; request.start()
    }
    public func pay(iapId: String, orderId: String) {
        self.orderId = orderId
        guard SKPaymentQueue.canMakePayments() else { delegate?.in_purchase(self, updatedTransaction: .noPaymentPermission); return }
        let request = SKProductsRequest(productIdentifiers: [iapId]); productRequest = request; request.delegate = self; request.start()
    }
    public func productsRequest(_ request: SKProductsRequest, didReceive response: SKProductsResponse) {
        let products = response.products.map { JRInAppPayProduct(price: $0.price.doubleValue, currencySymbol: $0.priceLocale.currencySymbol ?? "", iapId: $0.productIdentifier, title: $0.localizedTitle) }
        if !orderId.isEmpty, let product = response.products.first { SKPaymentQueue.default().add(SKPayment(product: product)); delegate?.in_purchase(self, updatedTransaction: .purchasing) }
        else { delegate?.in_purchase(self, products: products) }
    }
    public func request(_ request: SKRequest, didFailWithError error: Error) { delegate?.in_purchase(self, updatedTransaction: .addPaymentFailed) }
    public func requestDidFinish(_ request: SKRequest) { productRequest = nil }
    public func paymentQueue(_ queue: SKPaymentQueue, updatedTransactions transactions: [SKPaymentTransaction]) { transactions.forEach(handleTransaction) }
    private func handleTransaction(_ transaction: SKPaymentTransaction) {
        switch transaction.transactionState {
        case .purchased:
            delegate?.in_purchase(self, updatedTransaction: .purchased)
            if let receipt = Bundle.main.appStoreReceiptURL.flatMap({ try? Data(contentsOf: $0) })?.base64EncodedString() { delegate?.in_purchase(self, orderId: orderId, receipt: receipt) { _ in } }
            queueFinish(transaction)
        case .failed:
            delegate?.in_purchase(self, updatedTransaction: transaction.error is SKError && (transaction.error as? SKError)?.code == .paymentCancelled ? .cancel : .failed); queueFinish(transaction)
        case .restored: delegate?.in_purchase(self, updatedTransaction: .restored); queueFinish(transaction)
        case .deferred: delegate?.in_purchase(self, updatedTransaction: .deferred)
        case .purchasing: delegate?.in_purchase(self, updatedTransaction: .purchasing)
        @unknown default: break
        }
    }
    private func queueFinish(_ transaction: SKPaymentTransaction) { SKPaymentQueue.default().finishTransaction(transaction); orderId = ""; delegate?.in_purchase(self, updatedTransaction: .finished) }
    public func requestVerifyReceipt(receipt: String, isSandbox: Bool = false, completedBlock: @escaping (JRVerifyReceipt?, Error?) -> Void) {
        verifyCompletion = completedBlock
        let endpoint = URL(string: isSandbox ? "https://sandbox.itunes.apple.com/verifyReceipt" : "https://buy.itunes.apple.com/verifyReceipt")!
        var request = URLRequest(url: endpoint); request.httpMethod = "POST"; request.setValue("application/json", forHTTPHeaderField: "Content-Type"); request.httpBody = try? JSONSerialization.data(withJSONObject: ["receipt-data": receipt])
        URLSession.shared.dataTask(with: request) { [weak self] data, _, error in
            guard let self else { return }
            if let error { DispatchQueue.main.async { self.verifyCompletion?(nil, error) }; return }
            guard let data, let object = try? JSONDecoder().decode(JRVerifyReceipt.self, from: data) else { DispatchQueue.main.async { self.verifyCompletion?(nil, NSError(domain: "JRCategoriesLib", code: -1)) }; return }
            DispatchQueue.main.async { self.verifyCompletion?(object, nil) }
        }.resume()
    }
}

// MARK: - App Store and misc helpers

public final class JRAppStoreConnectSessionManager: NSObject {
    public static let manager = JRAppStoreConnectSessionManager()
    public var appId = ""
    private var country: String?
    public func config(id: String, country: String? = nil) { appId = id; self.country = country }
    public func getAppStoreConnect(completed: @escaping (Bool, Error?) -> Void) {
        guard !appId.isEmpty else { completed(false, NSError(domain: "JRCategoriesLib", code: 1, userInfo: [NSLocalizedDescriptionKey: "appId is empty"])); return }
        var components = URLComponents(string: "https://itunes.apple.com/lookup")!
        components.queryItems = [URLQueryItem(name: "id", value: appId)]
        if let country { components.queryItems?.append(URLQueryItem(name: "country", value: country)) }
        guard let url = components.url else { completed(false, NSError(domain: "JRCategoriesLib", code: 2)); return }
        URLSession.shared.dataTask(with: url) { data, _, error in
            if let error { DispatchQueue.main.async { completed(false, error) }; return }
            guard let data, let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any], (object["resultCount"] as? Int ?? 0) > 0 else { DispatchQueue.main.async { completed(false, NSError(domain: "JRCategoriesLib", code: 3)) }; return }
            DispatchQueue.main.async { completed(true, nil) }
        }.resume()
    }
}

public final class JRHandleTools: NSObject {
    public static let shared = JRHandleTools()
    public func wh_coordinatesFormat(_ latitude: Double, longitude: Double) -> (String, String) {
        let latDirection = latitude >= 0 ? "N" : "S"; let lonDirection = longitude >= 0 ? "E" : "W"
        return (String(format: "%.6f°%@", abs(latitude), latDirection), String(format: "%.6f°%@", abs(longitude), lonDirection))
    }
}

public final class logUt {
    public static func txt(_ message: Any..., file: String = #file, lineNumber: Int = #line) {
        #if DEBUG
        let name = (file as NSString).lastPathComponent
        print("[\(name):\(lineNumber)]", message.map { String(describing: $0) }.joined(separator: " "))
        #endif
    }
}

extension UIScrollView {
    @MainActor public func wh_scrollClipToImage() -> UIImage? {
        let original = contentOffset
        let renderer = UIGraphicsImageRenderer(size: contentSize)
        let image = renderer.image { _ in
            contentOffset = .zero
            layer.render(in: UIGraphicsGetCurrentContext()!)
        }
        contentOffset = original
        return image
    }
}
