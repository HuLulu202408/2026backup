//
//  JRNetworkManager.swift
//  JRCoreLib
//
//  Created by Asises on 2022/6/21.
//

import Moya
import Alamofire
public class JRNetworkConfig {
    public static let config = JRNetworkConfig()
    
    public var accessToken: String?
    
    public var updateNetworkHeader: ((inout [String: String]?)->())?
    
    public var updateBaseUrl: ((String) -> (String?))?
    
    public var logoutAction: ((Error)->())?
    
    public var serverError: ((JRError, String)->())?
    
}

public struct JRNetworkServe<T: TargetType> {
    
    public let provider: MoyaProvider<T>
    
    public init(provider: MoyaProvider<T> = defaultProvider()) {
        self.provider = provider
    }
    
    public static func defaultProvider() -> MoyaProvider<T> {
        return MoyaProvider<T>(endpointClosure: endpointClosure,
                               requestClosure: requestClosure,
                               plugins: [networkPlugin],
                               trackInflights: false)
    }
}

private let endpointClosure = { (target: TargetType) -> Endpoint in
    
    var url = target.baseURL.absoluteString + target.path
    if let updateUrl = JRNetworkConfig.config.updateBaseUrl?(target.baseURL.absoluteString) {
        url += updateUrl
    }
    
    var task = target.task
    
    var headers = target.headers
    JRNetworkConfig.config.updateNetworkHeader?(&headers)
            
    var endpoint = Endpoint(url: url,
                            sampleResponseClosure: { .networkResponse(200, target.sampleData) },
                            method: target.method,
                            task: task,
                            httpHeaderFields: headers)
    return endpoint
}


private let requestClosure = {(endpoint: Endpoint, closure: MoyaProvider.RequestResultClosure) -> Void in
    do {
        var request = try endpoint.urlRequest()
        request.timeoutInterval = 20
        closure(.success(request))
    } catch {
        closure(.failure(MoyaError.underlying(error, nil)))
    }
}

private let networkPlugin = NetworkActivityPlugin.init { (changeType, targetType) in
   
}

@frozen public enum ResponeList<T> {
    case success([T])
    case failure(JRError)
}

@frozen public enum ResponeObjc<T> {
    case success(T)
    case failure(JRError)
}

public extension MoyaProvider {
    @discardableResult
    func wh_requestObject<T: JRCodableJSON>(_ target: Target, objectType: T.Type, designatedPath: String? = nil, completion: @escaping (ResponeObjc<T>)->()) -> Cancellable? {
        return request(target, completion: {
            switch $0 {
            case .success(let response):
                do {
                    let responseObject = try response.mapObject(objectType.self, designatedPath: designatedPath)
                    completion(ResponeObjc<T>.success(responseObject))
                } catch {
                    if let err = error as? JRError {
                        JRNetworkConfig.config.serverError?(err, target.path)
                        completion(ResponeObjc<T>.failure(err))
                    } else {
                        let errNetwork = JRError(ResponeStatus.failed.rawValue, ResponeStatus.failed.message)
                        completion(ResponeObjc<T>.failure(errNetwork))
                    }
                }
            case .failure(let error):
                
                let errNetwork = JRError(ResponeStatus.failed.rawValue, error.localizedDescription)
                JRNetworkConfig.config.serverError?(errNetwork, target.path)
                completion(ResponeObjc<T>.failure(errNetwork))
            }
        })
    }
    
    @discardableResult
    func wh_requestList<T: JRCodableJSON>(_ target: Target, objectType: T.Type, designatedPath: String? = nil, completion: @escaping (ResponeList<T>)->()) -> Cancellable? {
        return request(target, completion: {
            switch $0 {
            case .success(let response):
                do {
                    let responseObject = try response.mapArray(objectType.self, designatedPath: designatedPath)
                    completion(ResponeList<T>.success(responseObject))
                } catch {
                    if let err = error as? JRError {
                        JRNetworkConfig.config.serverError?(err, target.path)
                        completion(ResponeList<T>.failure(err))
                    } else {
                        let errNetwork = JRError(ResponeStatus.failed.rawValue, ResponeStatus.failed.message)
                        completion(ResponeList<T>.failure(errNetwork))
                    }
                }
            case .failure(let error):
                
                let errNetwork = JRError(ResponeStatus.failed.rawValue, ResponeStatus.failed.message)
                JRNetworkConfig.config.serverError?(errNetwork, target.path)
                completion(ResponeList<T>.failure(errNetwork))
            }
        })
    }
    
}

