//
//  JRNetworkMonitor.swift
//  JRNetworking
//
//  Created by Asises on 2022/6/21.
//

import UIKit
import Network

public class JRNetworkMonitor: NSObject {

    
    public enum NetworkPathStatus {
        case satisfied
        case unsatisfied
        case requiresConnection
    }

    public enum NetworkInterfaceType {
        case wifi
        case cellular
        case wiredEthernet
        case other
    }
    
    public static let shared = JRNetworkMonitor()
    private let queue = DispatchQueue.global()
    private let monitor: NWPathMonitor

    var status: NetworkPathStatus = .unsatisfied
    
    
    public var statusChangeHandler: ((JRNetworkMonitor.NetworkPathStatus, JRNetworkMonitor.NetworkInterfaceType) -> Void)?

    public override init() {
        monitor = NWPathMonitor()
    }
}

extension JRNetworkMonitor {
    
    public func isConnected() -> Bool {
        monitor.currentPath.status == .satisfied
    }
    
    
    public func startMonitor() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let `self` else { return }
            var status: NetworkPathStatus = .unsatisfied
            var type: NetworkInterfaceType = .other
            
            
            if path.status == .satisfied {
                status = .satisfied
            }
            
            if path.status == .requiresConnection {
                status = .requiresConnection
            }
            
            if path.status == .unsatisfied {
                status = .unsatisfied
            }
            
            if path.usesInterfaceType(.wifi) {
                type = .wifi
            } else if path.usesInterfaceType(.cellular) {
                type = .cellular
            } else if path.usesInterfaceType(.wiredEthernet) {
                type = .wiredEthernet
            }
            
            DispatchQueue.main.async {
                self.statusChangeHandler?(status, type)
            }
        }
        monitor.start(queue: queue)
    }
    
    public func stopMonitor() {
        monitor.cancel()
    }
}
