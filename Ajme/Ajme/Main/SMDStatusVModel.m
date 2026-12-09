//
//  SMDStatusVModel
    

#import "SMDStatusVModel.h"

@interface SMDStatusVModel ()

@end

@implementation SMDStatusVModel


static SMDStatusVModel * _instance;
+ (SMDStatusVModel *)defaultStatusModel{
    
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [SMDStatusVModel new];
    });
    return _instance;
}

- (instancetype)init{
    if (self = [super init]) {
        
    }
    return self;
}

- (void)netRechabilityMonitorStart{
    [AJNetCoreAdapter singleAdapter].netStatusMonitor.detailedStatusChanged = ^(AJNetStatus status, AJNetConnectionType connectionType, AJNetCellularPermission cellularPermission)
    {
        BOOL pathReachable = (status == sAJNetStatusReachable);
        BOOL cellularRestricted = (connectionType == AJNetConnectionTypeCellular &&
                                   cellularPermission == AJNetCellularPermissionDenied);
        
        BOOL reachable = pathReachable && !cellularRestricted;
        SMDStatusVModel.defaultStatusModel.netRechable = reachable;
        if (self.didNetStatusUpdated)
        {
            self.didNetStatusUpdated(reachable);
        }
    };
    [[AJNetCoreAdapter singleAdapter].netStatusMonitor start];
}

@end
