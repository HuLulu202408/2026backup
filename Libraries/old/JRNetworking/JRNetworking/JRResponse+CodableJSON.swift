//
//  JRResponse+CodableJSON.swift
//  JRCoreLib
//
//  Created by Asises on 2022/6/21.
//
import SmartCodable
import Moya
import Alamofire

public extension Response {
    
    func mapObject<T: JRCodableJSON>(_ object: T.Type, designatedPath: String? = nil) throws -> T {
        guard statusCode == 200 else {
            throw JRError(statusCode, ResponeStatus(rawValue: statusCode).message)
        }
        let responseString = String(data: self.data, encoding: .utf8)
        guard let responseJson = ResponseModel.deserialize(from: responseString) else {
            
            throw JRError(ResponeStatus.failed.rawValue, responseString ?? "")
        }
        
        let status = ResponeStatus(rawValue: responseJson.code)
        switch status {
        case .success:
            if let responseData = responseJson.data {
                if responseData is T {
                    return responseData as! T
                }
                guard let dic = responseData as? [String : Any] else {
                    return T.init()
                }
                
                if object.self == T.self, let designatedPath = designatedPath {
                    return dic[designatedPath] as! T
                }
                
                guard let obj = T.deserialize(from: dic, designatedPath: designatedPath) else {
                    return T.init()
                }
                return obj
            }
            
            return T.init()
        case .failed:
            throw JRError(ResponeStatus.failed.rawValue, ResponeStatus.failed.message)
        case .timeout:
            throw JRError(ResponeStatus.timeout.rawValue, ResponeStatus.timeout.message)
        case .logout:
            throw JRError(ResponeStatus.logout.rawValue, ResponeStatus.logout.message)
        case .refresh:
            throw JRError(ResponeStatus.refresh.rawValue, responseJson.errMsg)
        default:
            throw JRError(responseJson.code, responseJson.errMsg)
        }
    }
    
    func mapArray<T: JRCodableJSON>(_ type: T.Type, designatedPath: String? = nil) throws -> [T] {
        guard statusCode == 200 else {
            throw JRError(statusCode, ResponeStatus(rawValue: statusCode).message)
        }
        let responseString = String(data: self.data, encoding: .utf8)
        guard let responseJson = ResponseModel.deserialize(from: responseString) else {
            throw JRError(ResponeStatus.failed.rawValue, responseString ?? ResponeStatus.failed.message)
        }

        let status = ResponeStatus(rawValue: responseJson.code)

        switch status {
        case .success:
            if let responseData = responseJson.data {
                if let dic = responseData as? [String: Any] {
                    guard let designatedPath = designatedPath, let datas = dic[designatedPath] as? Array<Any> else {
                        return [T].init()
                    }
                    let objs = [T].deserialize(from: datas)
                    return objs!.compactMap { $0 }
                }
                guard let datas = responseData as? Array<Any> else {
                    return [T].init()
                }
                
                if datas is Array<T> {
                    return datas as! [T]
                }
                
                let objs = [T].deserialize(from: datas)
                return objs!.compactMap { $0 }
            }
            return [T].init()
        case .failed:
            throw JRError(ResponeStatus.failed.rawValue, ResponeStatus.failed.message)
        case .timeout:
            throw JRError(ResponeStatus.timeout.rawValue, ResponeStatus.timeout.message)
        case .logout:
            throw JRError(ResponeStatus.logout.rawValue, ResponeStatus.logout.message)
        case .refresh:
            throw JRError(ResponeStatus.refresh.rawValue, responseJson.errMsg)
        default:
            throw JRError(responseJson.code, responseJson.errMsg)
        }
    }
}


