//
//  AJNetCoreAdapter
    

#import <Foundation/Foundation.h>
#import "AJNetStatusMonitor.h"
#import <AJNetworkCore/AJNetworkCore.h>
#import "AJNetTokenStore.h"
#import "AJBusinessAdapter.h"
NS_ASSUME_NONNULL_BEGIN

@class AJMAppConfig;


typedef void (^CoreAdapterInitErrorHandler)(NSString * message);

@interface AJAPIAuthTokeEntity:NSObject<AJNetTokenStore>
- (instancetype)init;

/// Creates a store using a custom Keychain service, useful for app variants or
/// tests that must not share credentials with the production bundle.
- (instancetype)initWithKeychainService:(NSString *)service NS_DESIGNATED_INITIALIZER;
@end


@interface AJNetCoreAdapter : NSObject
@property (nonatomic, strong, readonly) AJNetAuthMoudelService *authentication;
@property (nonatomic, strong, readonly) AJNetUserMoudelService *userMoudelAPIs;
@property (nonatomic, strong, readonly) AJNetOrderMoudelService *orderMoudelAPIS;
@property (nonatomic, strong, readonly) AJNetCouponMoudelService *couponAPIS;
@property (nonatomic, strong, readonly) AJNetSettingsMoudelService *configAPISService;
@property (nonatomic, strong, readonly) AJNetMessageMoudelService *messageMoudelAPIs;
@property (nonatomic, strong, readonly) AJNetMapMoudelService *mapMoudelAPIs;
@property (nonatomic, strong, readonly) AJNetSafetyMediaService *safetyMediaAPIs;
@property (nonatomic, strong, readonly) AJNetSafetyContactService *safetyContactAPIs;
@property (nonatomic, strong, readonly) AJNetComplaintService *complaintAPIs;
@property (nonatomic, strong, readonly) AJNetWalletMoudelService *walletAPIs;
@property (nonatomic, strong, readonly) AJNetBlacklistMoudelService *blacklistAPIs;
@property (nonatomic, strong, readonly) AJNetDiagnosticsService *diagnosticsAPIs;

@property (nonatomic, strong, readonly) AJNetStatusMonitor *netStatusMonitor;

+ (AJNetCoreAdapter *)singleAdapter;

/// Activates the network stack with the already selected App base URL.
- (BOOL)activeProviderWithBaseURL:(nullable NSURL *)baseURL
                          Failured:(CoreAdapterInitErrorHandler)failedHandler;

/// Compatibility wrapper for callers that still hold the App configuration.
- (BOOL)activeProviderWithConf:(AJMAppConfig *)config
                      Failured:(CoreAdapterInitErrorHandler)failedHandler;
@end

NS_ASSUME_NONNULL_END
