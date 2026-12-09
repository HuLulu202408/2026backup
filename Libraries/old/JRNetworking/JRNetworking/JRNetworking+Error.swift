//
//  JRNetworking+Error.swift
//  JRCoreLib
//
//  Created by Asises on 2022/6/21.
//

import Foundation

public struct JRError: Error {
    public var code: Int
    public var message: String
    public var loaclizedDescription: String = ""
    
    init(_ code: Int, _ message: String) {
        self.code = code
        let error = ResponeStatus(rawValue: code)
        if error == .refresh {
            self.message = message
        } else {
            self.message = error.message
        }
        self.loaclizedDescription = message
        if error == .logout {
            JRNetworkConfig.config.logoutAction?(NSError(domain: message, code: code))
        }
    }
}
