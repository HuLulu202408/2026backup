import Foundation
import Moya

@frozen public enum ResponeList<T> {
    case success([T])
    case failure(JRError)
}

@frozen public enum ResponeObjc<T> {
    case success(T)
    case failure(JRError)
}

private enum JRResponseMapping {
    static let successCode = 200

    static func json(from response: Response) throws -> Any {
        try response.mapJSON()
    }

    static func payload(from json: Any, designatedPath: String?) throws -> Any {
        guard let dictionary = dictionary(from: json) else {
            guard let designatedPath, !designatedPath.isEmpty else { return json }
            throw JRError(code: -1002, message: "Response path '\(designatedPath)' was not found")
        }

        let responseCode = intValue(dictionary["code"]) ?? successCode
        if responseCode != successCode {
            let message = stringValue(dictionary["message"]) ?? stringValue(dictionary["msg"]) ?? "Request failed"
            throw JRError(code: responseCode, message: message)
        }

        let businessData = dictionary["data"] ?? json
        guard let designatedPath, !designatedPath.isEmpty else {
            return businessData
        }

        if let value = value(at: designatedPath, in: businessData) {
            return value
        }
        if let value = value(at: designatedPath, in: json) {
            return value
        }
        throw JRError(code: -1002, message: "Response path '\(designatedPath)' was not found")
    }

    static func decode<T: JRCodableJSON>(
        _ value: Any,
        as type: T.Type,
        allowNullString: Bool = false
    ) throws -> T {
        let normalizedValue = jsonObject(from: value) ?? value

        if let value = normalizedValue as? T {
            return value
        }

        // Mutation endpoints such as /sysLog/save legitimately return data: null.
        // String has no optional representation in this API, so expose that
        // successful no-content response as an empty string when no nested path
        // was requested. Designated paths remain strict for values such as version.
        if allowNullString, normalizedValue is NSNull, type == String.self {
            return "" as! T
        }

        if type == String.self, let value = stringValue(normalizedValue) {
            return value as! T
        }
        if type == Bool.self, let value = boolValue(normalizedValue) {
            return value as! T
        }
        if type == Int.self, let value = intValue(normalizedValue) {
            return value as! T
        }
        if type == Double.self, let value = doubleValue(normalizedValue) {
            return value as! T
        }

        if let dictionary = dictionary(from: normalizedValue), let model = T.deserialize(from: dictionary) {
            return model
        }
        if let data = try? JSONSerialization.data(withJSONObject: normalizedValue, options: [.fragmentsAllowed]),
           let model = T.deserialize(from: data) {
            return model
        }
        throw JRError(code: -1003, message: "Unable to decode response as \(T.self)")
    }

    static func decodeArray<T: JRCodableJSON>(_ value: Any, as type: T.Type) throws -> [T] {
        let normalizedValue = jsonObject(from: value) ?? value
        guard let values = array(from: normalizedValue) else {
            throw JRError(code: -1003, message: "Unable to decode response as [\(T.self)]")
        }

        // Use SmartCodable's collection decoder first so nested values and nulls
        // follow the same rules as a single object. Keep the item-by-item path as
        // a fallback for models that need per-element type coercion.
        if let models = [T].deserialize(from: values), models.count == values.count {
            return models
        }
        return try values.map { try decode($0, as: type) }
    }

    static func dictionary(from value: Any) -> [String: Any]? {
        if let dictionary = value as? [String: Any] {
            return dictionary
        }
        if let dictionary = value as? NSDictionary {
            var result: [String: Any] = [:]
            dictionary.forEach { key, value in
                if let key = key as? String {
                    result[key] = value
                }
            }
            return result
        }
        return nil
    }

    static func array(from value: Any) -> [Any]? {
        if let array = value as? [Any] {
            return array
        }
        if let array = value as? NSArray {
            return array.map { $0 }
        }
        return nil
    }

    /// Normalizes Foundation bridge types and supports APIs that return a JSON
    /// object/array encoded inside a string.
    static func jsonObject(from value: Any) -> Any? {
        if let string = value as? String,
           let data = string.data(using: .utf8),
           let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) {
            return object
        }
        if let data = value as? Data,
           let object = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) {
            return object
        }
        if let bridgedDictionary = value as? NSDictionary {
            return Self.dictionary(from: bridgedDictionary)
        }
        if let bridgedArray = value as? NSArray {
            return Self.array(from: bridgedArray)
        }
        return value
    }

    static func value(at path: String, in value: Any) -> Any? {
        var current: Any? = value
        for component in path.split(separator: ".").map(String.init) {
            guard !component.isEmpty else { continue }
            guard let dictionary = current as? [String: Any] else { return nil }
            current = dictionary[component]
        }
        return current
    }

    static func intValue(_ value: Any?) -> Int? {
        if let value = value as? Int { return value }
        if let value = value as? NSNumber { return value.intValue }
        if let value = value as? String {
            if let integer = Int(value) { return integer }
            if let decimal = Double(value), decimal.isFinite { return Int(decimal) }
        }
        return nil
    }

    static func doubleValue(_ value: Any?) -> Double? {
        if let value = value as? Double { return value }
        if let value = value as? NSNumber { return value.doubleValue }
        if let value = value as? String { return Double(value) }
        return nil
    }

    static func boolValue(_ value: Any?) -> Bool? {
        if let value = value as? Bool { return value }
        if let value = value as? NSNumber { return value.boolValue }
        if let value = value as? String {
            switch value.lowercased() {
            case "true", "yes", "y", "1": return true
            case "false", "no", "n", "0": return false
            default: return nil
            }
        }
        return nil
    }

    static func stringValue(_ value: Any?) -> String? {
        if let value = value as? String { return value }
        if let value = value as? NSNumber { return value.stringValue }
        return nil
    }

    static func error(from source: Error) -> JRError {
        if let error = source as? JRError { return error }
        if let moyaError = source as? MoyaError {
            if let response = moyaError.response {
                let code = response.statusCode
                let message = (try? response.mapJSON()).flatMap { json -> String? in
                    guard let dictionary = json as? [String: Any] else { return nil }
                    return stringValue(dictionary["message"]) ?? stringValue(dictionary["msg"])
                } ?? moyaError.localizedDescription
                return JRError(code: code, message: message)
            }
            if case .underlying(let underlying, _) = moyaError {
                return Self.error(from: underlying)
            }
            let code = (moyaError as NSError).code
            return JRError(code: code == 0 ? -1001 : code, message: moyaError.localizedDescription)
        }
        let nsError = source as NSError
        return JRError(code: nsError.code == 0 ? -1001 : nsError.code, message: nsError.localizedDescription)
    }
}

extension Response {
    final public func mapObject<T>(_ object: T.Type, designatedPath: String? = nil) throws -> T where T: JRCodableJSON {
        try _ = filterSuccessfulStatusCodes()
        let json = try JRResponseMapping.json(from: self)
        let payload = try JRResponseMapping.payload(from: json, designatedPath: designatedPath)
        return try JRResponseMapping.decode(
            payload,
            as: object,
            allowNullString: designatedPath == nil
        )
    }

    final public func mapArray<T>(_ type: T.Type, designatedPath: String? = nil) throws -> [T] where T: JRCodableJSON {
        try _ = filterSuccessfulStatusCodes()
        let json = try JRResponseMapping.json(from: self)
        let payload = try JRResponseMapping.payload(from: json, designatedPath: designatedPath)
        return try JRResponseMapping.decodeArray(payload, as: type)
    }
}

extension MoyaProvider {
    @discardableResult
    public func wh_requestObject<T>(
        _ target: Target,
        objectType: T.Type,
        designatedPath: String? = nil,
        completion: @escaping (ResponeObjc<T>) -> Void
    ) -> (any Cancellable)? where T: JRCodableJSON {
        request(target) { result in
            switch result {
            case .success(let response):
                do {
                    completion(.success(try response.mapObject(objectType, designatedPath: designatedPath)))
                } catch {
                    let mapped = JRResponseMapping.error(from: error)
                    JRResponseMapping.notify(mapped, path: target.path)
                    completion(.failure(mapped))
                }
            case .failure(let error):
                let mapped = JRResponseMapping.error(from: error)
                JRResponseMapping.notify(mapped, path: target.path)
                completion(.failure(mapped))
            }
        }
    }

    @discardableResult
    public func wh_requestList<T>(
        _ target: Target,
        objectType: T.Type,
        designatedPath: String? = nil,
        completion: @escaping (ResponeList<T>) -> Void
    ) -> (any Cancellable)? where T: JRCodableJSON {
        request(target) { result in
            switch result {
            case .success(let response):
                do {
                    completion(.success(try response.mapArray(objectType, designatedPath: designatedPath)))
                } catch {
                    let mapped = JRResponseMapping.error(from: error)
                    JRResponseMapping.notify(mapped, path: target.path)
                    completion(.failure(mapped))
                }
            case .failure(let error):
                let mapped = JRResponseMapping.error(from: error)
                JRResponseMapping.notify(mapped, path: target.path)
                completion(.failure(mapped))
            }
        }
    }

    public func clsLog(error: NSError) {
        #if DEBUG
        print("[JRNetworking] \(error.domain) (\(error.code)): \(JRResponseMapping.redacted(error.localizedDescription))")
        #endif
    }

    public func getTimeZoneDescription() -> Bool {
        let current = TimeZone.current
        return current.secondsFromGMT() == current.secondsFromGMT(for: Date())
    }
}

private extension JRResponseMapping {
    static func notify(_ error: JRError, path: String) {
        if [30001, 30002, 30004, 30005, 30006, 30007].contains(error.code)
        {
            JRNetworkConfig.config.logoutAction?(error)
        }
        JRNetworkConfig.config.serverError?(error, path)
    }

    static func redacted(_ value: String) -> String {
        let sensitiveKeys = ["authorization", "x-refresh-token", "token", "idcard", "face"]
        return sensitiveKeys.reduce(value) { result, key in
            result.replacingOccurrences(of: "(?i)\\b\(key)\\s*[:=]\\s*[^,; ]+", with: "\(key)=<redacted>", options: .regularExpression)
        }
    }
}
