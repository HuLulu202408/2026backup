import Foundation
import Moya

final class JRNetworkLoggerPlugin: PluginType {
    private let sensitiveHeaderNames: Set<String> = [
        "authorization", "proxy-authorization", "cookie", "set-cookie", "x-api-key", "x-auth-token"
    ]

    func willSend(_ request: RequestType, target: TargetType) {
        guard let request = request.request else {
            log("-> \(target.method.rawValue) \(target.path) [request unavailable]")
            return
        }

        let url = request.url.map(sanitizedURL) ?? target.path
        let headers = (request.allHTTPHeaderFields ?? [:]).map { name, value in
            let safeValue = sensitiveHeaderNames.contains(name.lowercased()) ? "<redacted>" : value
            return "\(name): \(safeValue)"
        }.sorted().joined(separator: ", ")
        log("-> \(request.httpMethod ?? target.method.rawValue) \(url) headers=[\(headers)]")
    }

    func didReceive(_ result: Result<Response, MoyaError>, target: TargetType) {
        switch result {
        case .success(let response):
            log("<- \(target.method.rawValue) \(sanitizedURL(target.baseURL.appendingPathComponent(target.path))) status=\(response.statusCode)")
        case .failure(let error):
            log("<- \(target.method.rawValue) \(target.path) error=\(error.localizedDescription)")
        }
    }

    private func sanitizedURL(_ url: URL) -> String {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
            return url.path
        }
        if let items = components.queryItems {
            let sensitiveQueryNames: Set<String> = ["token", "access_token", "refresh_token", "api_key", "key"]
            components.queryItems = items.map { item in
                sensitiveQueryNames.contains(item.name.lowercased())
                    ? URLQueryItem(name: item.name, value: "<redacted>")
                    : item
            }
        }
        return components.url?.absoluteString ?? url.path
    }

    private func log(_ message: String) {
        let config = JRNetworkConfig.config
        if let handler = config.networkLogHandler {
            handler("[JRNetworking] \(message)")
        } else {
            #if DEBUG
            print("[JRNetworking] \(message)")
            #endif
        }
    }
}
