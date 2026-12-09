import Foundation
import Network

@objc public final class JRNetworkMonitor: NSObject {
    public enum NetworkPathStatus: Equatable, Hashable {
        case satisfied
        case unsatisfied
        case requiresConnection
    }

    public enum NetworkInterfaceType: Equatable, Hashable {
        case wifi
        case cellular
        case wiredEthernet
        case other
    }

    public static let shared = JRNetworkMonitor()
    public var statusChangeHandler: ((NetworkPathStatus, NetworkInterfaceType) -> Void)?

    private let stateLock = NSLock()
    private var monitor: NWPathMonitor?
    private var connected = false
    private var isMonitoring = false

    @objc override public init() {
        super.init()
    }

    public func isConnected() -> Bool {
        stateLock.lock()
        defer { stateLock.unlock() }
        return connected
    }

    public func startMonitor() {
        stateLock.lock()
        guard !isMonitoring else {
            stateLock.unlock()
            return
        }
        let pathMonitor = NWPathMonitor()
        monitor = pathMonitor
        isMonitoring = true
        stateLock.unlock()

        pathMonitor.pathUpdateHandler = { [weak self, weak pathMonitor] path in
            guard let self else { return }
            let status = Self.status(for: path.status)
            let interface = Self.interface(for: path)

            self.stateLock.lock()
            guard self.isMonitoring, self.monitor === pathMonitor else {
                self.stateLock.unlock()
                return
            }
            self.connected = status == .satisfied
            let handler = self.statusChangeHandler
            self.stateLock.unlock()

            guard let handler else { return }
            DispatchQueue.main.async {
                self.stateLock.lock()
                let shouldNotify = self.isMonitoring
                self.stateLock.unlock()
                if shouldNotify {
                    handler(status, interface)
                }
            }
        }
        pathMonitor.start(queue: DispatchQueue(label: "com.cipin.JRNetworking.monitor"))
    }

    public func stopMonitor() {
        stateLock.lock()
        let pathMonitor = monitor
        monitor = nil
        isMonitoring = false
        connected = false
        stateLock.unlock()
        pathMonitor?.cancel()
    }

    private static func status(for status: NWPath.Status) -> NetworkPathStatus {
        switch status {
        case .satisfied: return .satisfied
        case .requiresConnection: return .requiresConnection
        case .unsatisfied: return .unsatisfied
        @unknown default: return .unsatisfied
        }
    }

    private static func interface(for path: NWPath) -> NetworkInterfaceType {
        if path.usesInterfaceType(.wifi) { return .wifi }
        if path.usesInterfaceType(.cellular) { return .cellular }
        if path.usesInterfaceType(.wiredEthernet) { return .wiredEthernet }
        return .other
    }
}
