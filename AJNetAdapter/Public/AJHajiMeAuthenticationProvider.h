#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>
#import "AJHajiMeTokenStore.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJHajiMeTokenRefreshCompletion)(NSString * _Nullable accessToken,
                                               NSString * _Nullable refreshToken,
                                               NSError * _Nullable error);

@protocol AJHajiMeTokenRefreshing <NSObject>
- (void)refreshWithDeviceFingerprint:(NSString *)deviceFingerprint
                          completion:(AJHajiMeTokenRefreshCompletion)completion;
@end

/// A block-backed refresh service keeps the network implementation injectable.
@interface AJHajiMeTokenRefreshService : NSObject <AJHajiMeTokenRefreshing>

- (instancetype)initWithRefreshBlock:(void (^)(NSString *deviceFingerprint,
                                                AJHajiMeTokenRefreshCompletion completion))refreshBlock;
- (instancetype)init NS_UNAVAILABLE;

@end

@interface AJHajiMeAuthenticationProvider : NSObject <AJAuthenticationProvider>

- (instancetype)initWithTokenStore:(id<AJHajiMeTokenStore>)tokenStore
                    refreshService:(id<AJHajiMeTokenRefreshing>)refreshService;
- (instancetype)init NS_UNAVAILABLE;

@end

FOUNDATION_EXPORT NSString * const AJHajiMeAuthenticationErrorDomain;

NS_ASSUME_NONNULL_END
