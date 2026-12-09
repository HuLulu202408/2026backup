#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol AJHajiMeTokenStore <NSObject>

@property (nonatomic, copy, readonly, nullable) NSString *accessToken;
@property (nonatomic, copy, readonly, nullable) NSString *refreshToken;
@property (nonatomic, copy, readonly, nullable) NSString *deviceFingerprint;

- (void)saveAccessToken:(NSString *)accessToken
           refreshToken:(nullable NSString *)refreshToken;
- (void)clearTokens;

@end

/// A thread-safe in-memory store for tests and dependency injection.
@interface AJHajiMeMemoryTokenStore : NSObject <AJHajiMeTokenStore>

- (instancetype)initWithAccessToken:(nullable NSString *)accessToken
                        refreshToken:(nullable NSString *)refreshToken
                   deviceFingerprint:(nullable NSString *)deviceFingerprint;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
