//
//  JRNetworking+Status.swift
//  JRCoreLib
//
//  Created by Asises on 2022/6/21.
//


enum ResponeStatus: Int, JRCaseDefaultable {
    case success = 200
    case unowned = -111
    case failed = 9999
    case timeout = -1001
    case logout = 401
    case getaway = 404
    case refresh = 50001
    init(rawValue: Int) {
        switch rawValue {
        case 0, 200:
            self = .success
        case -1001:
            self = .timeout
        case 401, 403, 405, 406, 30001, 30002, 30004, 30005, 30006, 30007, 30008, 100014, 100015:
            self = .logout
        case 404:
            self = .getaway
        case 50001:
            self = .refresh
        default:
            self = .unowned
        }
    }
    
    var message: String  {
        switch self {
        case .success:
            return "请求成功"
        case .timeout:
            return "请求超时，请稍后再试!"
        case .logout:
            return ""
        case .getaway:
            return "请求地址不存在"
        default:
            return "网络开小差了~请刷新重试"
        }
    }
}

