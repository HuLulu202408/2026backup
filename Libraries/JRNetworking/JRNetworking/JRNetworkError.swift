import Foundation

public struct JRError: Error {
    public var code: Int
    public var message: String
    public var loaclizedDescription: String

    public init(code: Int, message: String, loaclizedDescription: String? = nil) {
        self.code = code
        self.message = message
        self.loaclizedDescription = loaclizedDescription ?? message
    }
}

extension JRError: LocalizedError {
    public var errorDescription: String? { loaclizedDescription }
}
