import Foundation

public class JRNetworkConfig {
    public static let config = JRNetworkConfig()

    public var accessToken: String?
    public var updateNetworkHeader: ((inout [String: String]?) -> ())?
    public var updateBaseUrl: ((String) -> String?)?
    public var logoutAction: ((any Error) -> ())?
    public var serverError: ((JRError, String) -> ())?

    /// Request timeout in seconds. Defaults to 20 seconds.
    public var requestTimeout: TimeInterval = 20
    /// Set to zero to disable retries. Only idempotent HTTP methods are retried by default.
    public var retryLimit: UInt = 0
    /// Enables metadata-only request and response logging.
    public var isNetworkLoggingEnabled = false
    /// Receives sanitized network log lines. Defaults to printing in DEBUG builds.
    public var networkLogHandler: ((String) -> Void)?

    private init() {}
}
