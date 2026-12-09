//
//  AJNetStatusMonitor.h
//  Ajme
//

#import <Foundation/Foundation.h>
#import <CoreTelephony/CTCellularData.h>

NS_ASSUME_NONNULL_BEGIN

/// The path status exposed by Network.framework.
typedef NS_ENUM(NSUInteger, AJNetStatus) {
    sAJNetStatusUnkown = 0,
    sAJNetStatusUnsatisfied,
    sAJNetStatusSatisfiable,
    sAJNetStatusReachable
};

/// Kept for source compatibility with the original network adapter.
typedef NS_ENUM(NSUInteger, AJNetPermission) {
    sAJNetPermissionUnkown = 0,
    sAJNetPermissionUnsatisfied,
    sAJNetPermissionSatisfiable,
    sAJNetPermissionReachable
};

typedef NS_ENUM(NSUInteger, AJNetConnectionType) {
    AJNetConnectionTypeUnknown = 0,
    AJNetConnectionTypeNone,
    AJNetConnectionTypeWiFi,
    AJNetConnectionTypeCellular,
    AJNetConnectionTypeOther
};

typedef NS_ENUM(NSUInteger, AJNetCellularPermission) {
    AJNetCellularPermissionUnknown = 0,
    AJNetCellularPermissionAllowed,
    AJNetCellularPermissionDenied
};

typedef void (^AJNetStatusChangedBlock)(AJNetStatus status);
typedef void (^AJNetDetailedStatusChangedBlock)(AJNetStatus status,
                                                 AJNetConnectionType connectionType,
                                                 AJNetCellularPermission cellularPermission);

/// Combines Network.framework path monitoring and CoreTelephony cellular-data
/// restriction monitoring. Both callbacks are delivered on the main queue.
@interface AJNetStatusMonitor : NSObject

@property (nonatomic, assign, readonly, getter=isReachable) BOOL reachable;
@property (nonatomic, assign, readonly) AJNetStatus status;
@property (nonatomic, assign, readonly) AJNetConnectionType connectionType;
@property (nonatomic, assign, readonly) AJNetCellularPermission cellularPermission;

/// Compatibility callback. It is retained for existing callers and fires for
/// path updates only; use detailedStatusChanged for cellular permission updates.
@property (nonatomic, copy, nullable) AJNetStatusChangedBlock statusChanged;

/// Called whenever path status, connection type, or cellular permission changes.
@property (nonatomic, copy, nullable) AJNetDetailedStatusChangedBlock detailedStatusChanged;

- (void)start;
- (void)stop;

@end

/// Deprecated compatibility wrapper. New code should use AJNetStatusMonitor.
///
/// This class no longer owns a second CTCellularData monitor; it forwards to
/// the same combined monitor implementation.
API_DEPRECATED("Use AJNetStatusMonitor instead", ios(15.0, API_TO_BE_DEPRECATED))
@interface AJCellularPermissionMonitor : NSObject

- (void)startMonitoring;
- (void)stopMonitoring;

@end

NS_ASSUME_NONNULL_END
