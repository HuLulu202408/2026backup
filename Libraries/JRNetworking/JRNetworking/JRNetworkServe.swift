import Foundation
import Moya
import Alamofire

public struct JRNetworkServe<T> where T: Moya.TargetType {
    public let provider: MoyaProvider<T>

    public init(provider: MoyaProvider<T> = Self.defaultProvider()) {
        self.provider = provider
    }

    public static func defaultProvider() -> MoyaProvider<T> {
        let config = JRNetworkConfig.config
        let timeout = config.requestTimeout.isFinite && config.requestTimeout > 0
            ? config.requestTimeout
            : 20
        let retryLimit = config.retryLimit
        let interceptor: (any RequestInterceptor)? = retryLimit > 0
            ? RetryPolicy(retryLimit: retryLimit)
            : nil
        let session = Session(configuration: URLSessionConfiguration.af.default, interceptor: interceptor)
        let plugins: [PluginType] = config.isNetworkLoggingEnabled ? [JRNetworkLoggerPlugin()] : []
        return MoyaProvider<T>(endpointClosure: { target in
            var headers: [String: String]? = target.headers
            if let updateNetworkHeader = config.updateNetworkHeader {
                updateNetworkHeader(&headers)
            } else if headers?["Authorization"] == nil,
                      let accessToken = config.accessToken,
                      !accessToken.isEmpty {
                if headers == nil { headers = [:] }
                headers!["Authorization"] = accessToken
            }

            let targetURL = URL(target: target)
            let url = Self.url(for: targetURL, target: target, config: config)
            return Endpoint(
                url: url.absoluteString,
                sampleResponseClosure: { .networkResponse(200, target.sampleData) },
                method: target.method,
                task: target.task,
                httpHeaderFields: headers
            )
        }, requestClosure: { endpoint, completion in
            do {
                var request = try endpoint.urlRequest()
                request.timeoutInterval = timeout
                completion(.success(request))
            } catch {
                completion(.failure(MoyaError.underlying(error, nil)))
            }
        }, session: session, plugins: plugins)
    }

    private static func url(for targetURL: URL, target: T, config: JRNetworkConfig) -> URL {
        guard let updateBaseUrl = config.updateBaseUrl,
              let baseURL = updateBaseUrl(target.baseURL.absoluteString),
              let updatedBaseURL = URL(string: baseURL) else {
            return targetURL
        }

        let base = updatedBaseURL.absoluteString.hasSuffix("/")
            ? String(updatedBaseURL.absoluteString.dropLast())
            : updatedBaseURL.absoluteString
        let path = target.path.hasPrefix("/") ? target.path : "/\(target.path)"
        return URL(string: base + path) ?? targetURL
    }
}
