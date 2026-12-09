//
//  AJNetStatusMonitor.m
//  Ajme
//

#import "AJNetStatusMonitor.h"
#import <Network/Network.h>

static AJNetConnectionType AJConnectionTypeForPath(nw_path_t path) {
    if (path == nil) {
        return AJNetConnectionTypeUnknown;
    }

    nw_path_status_t pathStatus = nw_path_get_status(path);
    if (pathStatus == nw_path_status_unsatisfied) {
        return AJNetConnectionTypeNone;
    }

    if (nw_path_uses_interface_type(path, nw_interface_type_wifi)) {
        return AJNetConnectionTypeWiFi;
    }
    if (nw_path_uses_interface_type(path, nw_interface_type_cellular)) {
        return AJNetConnectionTypeCellular;
    }
    if (pathStatus == nw_path_status_invalid) {
        return AJNetConnectionTypeUnknown;
    }
    return AJNetConnectionTypeOther;
}

static AJNetStatus AJStatusForPath(nw_path_t path) {
    switch (nw_path_get_status(path)) {
        case nw_path_status_satisfied:
            return sAJNetStatusReachable;
        case nw_path_status_unsatisfied:
            return sAJNetStatusUnsatisfied;
        case nw_path_status_satisfiable:
            return sAJNetStatusSatisfiable;
        case nw_path_status_invalid:
        default:
            return sAJNetStatusUnkown;
    }
}

static AJNetCellularPermission AJCellularPermissionForState(CTCellularDataRestrictedState state) {
    switch (state) {
        case kCTCellularDataNotRestricted:
            return AJNetCellularPermissionAllowed;
        case kCTCellularDataRestricted:
            return AJNetCellularPermissionDenied;
        case kCTCellularDataRestrictedStateUnknown:
        default:
            return AJNetCellularPermissionUnknown;
    }
}

@interface AJNetStatusMonitor ()
@property (nonatomic, strong) nw_path_monitor_t monitor;
@property (nonatomic, strong) CTCellularData *cellularData;
@property (nonatomic, strong) dispatch_queue_t monitorQueue;
@property (nonatomic, assign, readwrite, getter=isReachable) BOOL reachable;
@property (nonatomic, assign, readwrite) AJNetStatus status;
@property (nonatomic, assign, readwrite) AJNetConnectionType connectionType;
@property (nonatomic, assign, readwrite) AJNetCellularPermission cellularPermission;
@property (nonatomic, assign) BOOL monitoring;
@property (nonatomic, assign) NSUInteger monitoringGeneration;
@end

@implementation AJNetStatusMonitor

- (instancetype)init {
    self = [super init];
    if (self) {
        _monitorQueue = dispatch_queue_create("com.ajme.network-status", DISPATCH_QUEUE_SERIAL);
        _status = sAJNetStatusUnkown;
        _connectionType = AJNetConnectionTypeUnknown;
        _cellularPermission = AJNetCellularPermissionUnknown;
        _reachable = NO;
    }
    return self;
}

- (void)start {
    @synchronized (self) {
        if (self.monitoring) {
            return;
        }

        self.monitoring = YES;
        self.monitoringGeneration += 1;
        NSUInteger generation = self.monitoringGeneration;

        nw_path_monitor_t monitor = nw_path_monitor_create();
        self.monitor = monitor;

        __weak typeof(self) weakSelf = self;
        nw_path_monitor_set_update_handler(monitor, ^(nw_path_t path) {
            __strong typeof(weakSelf) self = weakSelf;
            if (self == nil) {
                return;
            }

            dispatch_async(self.monitorQueue, ^{
                if (![self isMonitoringGenerationActive:generation]) {
                    return;
                }
                [self publishPath:path generation:generation];
            });
        });
        nw_path_monitor_set_queue(monitor, self.monitorQueue);
        nw_path_monitor_start(monitor);

        CTCellularData *cellularData = [[CTCellularData alloc] init];
        self.cellularData = cellularData;
        cellularData.cellularDataRestrictionDidUpdateNotifier = ^(CTCellularDataRestrictedState state) {
            __strong typeof(weakSelf) self = weakSelf;
            if (self == nil) {
                return;
            }

            dispatch_async(self.monitorQueue, ^{
                if (![self isMonitoringGenerationActive:generation]) {
                    return;
                }
                [self publishCellularState:state generation:generation];
            });
        };

        // CTCellularData does not itself present a permission alert. The
        // system may update this value after an actual cellular request.
        CTCellularDataRestrictedState initialState = cellularData.restrictedState;
        dispatch_async(self.monitorQueue, ^{
            if (![self isMonitoringGenerationActive:generation]) {
                return;
            }
            [self publishCellularState:initialState generation:generation];
        });
    }
}

- (void)stop {
    nw_path_monitor_t monitor = nil;
    CTCellularData *cellularData = nil;

    @synchronized (self) {
        if (!self.monitoring && self.monitor == nil && self.cellularData == nil) {
            return;
        }

        self.monitoring = NO;
        self.monitoringGeneration += 1;
        monitor = self.monitor;
        cellularData = self.cellularData;
        self.monitor = nil;
        self.cellularData = nil;
    }

    if (cellularData != nil) {
        cellularData.cellularDataRestrictionDidUpdateNotifier = nil;
    }
    if (monitor != nil) {
        nw_path_monitor_cancel(monitor);
    }
}

- (BOOL)isMonitoringGenerationActive:(NSUInteger)generation {
    @synchronized (self) {
        return self.monitoring && self.monitoringGeneration == generation;
    }
}

- (void)publishPath:(nw_path_t)path generation:(NSUInteger)generation {
    AJNetStatus status = AJStatusForPath(path);
    AJNetConnectionType connectionType = AJConnectionTypeForPath(path);
    [self publishStatus:status
         connectionType:connectionType
    cellularPermission:self.cellularPermission
       notifyLegacyBlock:YES
            generation:generation];
}

- (void)publishCellularState:(CTCellularDataRestrictedState)state generation:(NSUInteger)generation {
    AJNetCellularPermission permission = AJCellularPermissionForState(state);
    [self publishStatus:self.status
         connectionType:self.connectionType
    cellularPermission:permission
       notifyLegacyBlock:NO
            generation:generation];
}

- (void)publishStatus:(AJNetStatus)status
       connectionType:(AJNetConnectionType)connectionType
  cellularPermission:(AJNetCellularPermission)cellularPermission
     notifyLegacyBlock:(BOOL)notifyLegacyBlock
          generation:(NSUInteger)generation {
    if (![self isMonitoringGenerationActive:generation]) {
        return;
    }

    self.status = status;
    self.connectionType = connectionType;
    self.cellularPermission = cellularPermission;
    // `satisfiable` means a path could become usable after an interface or
    // user action becomes available. It is not a guarantee that a request can
    // be sent now, so only `satisfied` counts as reachable.
    self.reachable = (status == sAJNetStatusReachable);

    dispatch_async(dispatch_get_main_queue(), ^{
        if (![self isMonitoringGenerationActive:generation]) {
            return;
        }

        AJNetStatusChangedBlock statusChanged = self.statusChanged;
        AJNetDetailedStatusChangedBlock detailedStatusChanged = self.detailedStatusChanged;
        if (notifyLegacyBlock && statusChanged != nil) {
            statusChanged(status);
        }
        if (detailedStatusChanged != nil) {
            detailedStatusChanged(status, connectionType, cellularPermission);
        }
    });
}

@end

@interface AJCellularPermissionMonitor ()
@property (nonatomic, strong) AJNetStatusMonitor *statusMonitor;
@end

@implementation AJCellularPermissionMonitor

- (void)startMonitoring {
    if (self.statusMonitor == nil) {
        self.statusMonitor = [[AJNetStatusMonitor alloc] init];
    }
    [self.statusMonitor start];
}

- (void)stopMonitoring {
    [self.statusMonitor stop];
}

@end
