#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AJNetTokenSnapshot : NSObject <NSCopying>

@property (nonatomic, copy, readonly, nullable) NSString *accessToken;
@property (nonatomic, copy, readonly, nullable) NSString *refreshToken;
@property (nonatomic, copy, readonly, nullable) NSString *deviceFingerprint;

- (instancetype)initWithAccessToken:(nullable NSString *)accessToken
                        refreshToken:(nullable NSString *)refreshToken
                   deviceFingerprint:(nullable NSString *)deviceFingerprint NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

@end

@protocol AJNetTokenStore <NSObject>

@property (nonatomic, copy, readonly, nullable) NSString *accessToken;
@property (nonatomic, copy, readonly, nullable) NSString *refreshToken;
@property (nonatomic, copy, readonly, nullable) NSString *deviceFingerprint;

- (void)saveAccessToken:(NSString *)accessToken
           refreshToken:(nullable NSString *)refreshToken;
- (void)clearTokens;

@optional
/// Returns one atomic credential snapshot when the concrete store supports it.
- (AJNetTokenSnapshot *)currentSnapshot;

@end

/// A thread-safe in-memory store for tests and dependency injection.
@interface AJMemoryTokenStore : NSObject <AJNetTokenStore>

- (instancetype)initWithAccessToken:(nullable NSString *)accessToken
                        refreshToken:(nullable NSString *)refreshToken
                   deviceFingerprint:(nullable NSString *)deviceFingerprint;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
