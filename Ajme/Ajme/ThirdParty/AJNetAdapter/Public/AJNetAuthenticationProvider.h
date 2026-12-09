#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>
#import "AJNetTokenStore.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJHajiMeTokenRefreshCompletion)(NSString * _Nullable accessToken,
                                               NSString * _Nullable refreshToken,
                                               NSError * _Nullable error);

typedef void (^AJNetTokenSnapshotRefreshCompletion)(NSString * _Nullable accessToken,
                                                    NSString * _Nullable refreshToken,
                                                    NSError * _Nullable error);

@protocol AJHajiMeTokenRefreshing <NSObject>
- (void)refreshWithDeviceFingerprint:(NSString *)deviceFingerprint
                          completion:(AJHajiMeTokenRefreshCompletion)completion;
@optional
- (void)refreshWithAccessToken:(nullable NSString *)accessToken
                    refreshToken:(nullable NSString *)refreshToken
              deviceFingerprint:(NSString *)deviceFingerprint
                       completion:(AJNetTokenSnapshotRefreshCompletion)completion;
@end

/// A block-backed refresh service keeps the network implementation injectable.
@interface AJNetTokenRefreshService : NSObject <AJHajiMeTokenRefreshing>

- (instancetype)initWithRefreshBlock:(void (^)(NSString *deviceFingerprint,
                                                AJHajiMeTokenRefreshCompletion completion))refreshBlock;
- (instancetype)initWithSnapshotRefreshBlock:(void (^)(NSString * _Nullable accessToken,
                                                        NSString * _Nullable refreshToken,
                                                        NSString *deviceFingerprint,
                                                        AJNetTokenSnapshotRefreshCompletion completion))refreshBlock;
- (instancetype)init NS_UNAVAILABLE;

@end

@interface AJNetAuthenticationProvider : NSObject <AJAuthenticationProvider, AJNetworkResponsePolicy>

- (instancetype)initWithTokenStore:(id<AJNetTokenStore>)tokenStore
                    refreshService:(id<AJHajiMeTokenRefreshing>)refreshService;

/// Called once when the current-session 30004 is confirmed. The Adapter does
/// not navigate UI; the host app decides how to present login.
@property (nonatomic, copy, nullable) void (^sessionInvalidationHandler)(NSError *error);

- (void)beginSession;
- (void)endSession;
- (instancetype)init NS_UNAVAILABLE;

@end

FOUNDATION_EXPORT NSString * const AJHajiMeAuthenticationErrorDomain;

typedef NS_ENUM(NSInteger, AJNetAuthenticationErrorCode) {
    AJNetAuthenticationErrorCodeConfiguration = 1,
    AJNetAuthenticationErrorCodeRefreshFailed,
    AJNetAuthenticationErrorCodeStaleResponse,
    AJNetAuthenticationErrorCodeSessionInvalidated,
};

FOUNDATION_EXPORT NSString * const AJNetAuthenticationServerCodeKey;
FOUNDATION_EXPORT NSString * const AJNetAuthenticationRequestGenerationKey;
FOUNDATION_EXPORT NSString * const AJNetAuthenticationCurrentGenerationKey;

NS_ASSUME_NONNULL_END
