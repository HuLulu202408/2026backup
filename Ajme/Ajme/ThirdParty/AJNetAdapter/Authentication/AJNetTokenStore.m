#import "AJNetTokenStore.h"

@interface AJNetTokenSnapshot ()
@property (nonatomic, copy, readwrite, nullable) NSString *accessToken;
@property (nonatomic, copy, readwrite, nullable) NSString *refreshToken;
@property (nonatomic, copy, readwrite, nullable) NSString *deviceFingerprint;
@end

@implementation AJNetTokenSnapshot

- (instancetype)initWithAccessToken:(NSString *)accessToken
                        refreshToken:(NSString *)refreshToken
                   deviceFingerprint:(NSString *)deviceFingerprint {
    self = [super init];
    if (self) {
        _accessToken = [accessToken copy];
        _refreshToken = [refreshToken copy];
        _deviceFingerprint = [deviceFingerprint copy];
    }
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    return [[AJNetTokenSnapshot allocWithZone:zone] initWithAccessToken:self.accessToken
                                                           refreshToken:self.refreshToken
                                                      deviceFingerprint:self.deviceFingerprint];
}

@end

@interface AJMemoryTokenStore ()
@property (nonatomic, strong) NSLock *lock;
@property (nonatomic, copy, readwrite, nullable) NSString *accessToken;
@property (nonatomic, copy, readwrite, nullable) NSString *refreshToken;
@property (nonatomic, copy, readwrite, nullable) NSString *deviceFingerprint;
@end

@implementation AJMemoryTokenStore

- (instancetype)initWithAccessToken:(NSString *)accessToken
                        refreshToken:(NSString *)refreshToken
                   deviceFingerprint:(NSString *)deviceFingerprint {
    self = [super init];
    if (self) {
        _lock = [NSLock new];
        _accessToken = [accessToken copy];
        _refreshToken = [refreshToken copy];
        _deviceFingerprint = [deviceFingerprint copy];
    }
    return self;
}

- (void)saveAccessToken:(NSString *)accessToken refreshToken:(NSString *)refreshToken {
    [self.lock lock];
    self.accessToken = [accessToken copy];
    if (refreshToken) self.refreshToken = [refreshToken copy];
    [self.lock unlock];
}

- (void)clearTokens {
    [self.lock lock];
    self.accessToken = nil;
    self.refreshToken = nil;
    [self.lock unlock];
}

- (NSString *)accessToken {
    [self.lock lock];
    NSString *value = [_accessToken copy];
    [self.lock unlock];
    return value;
}

- (NSString *)refreshToken {
    [self.lock lock];
    NSString *value = [_refreshToken copy];
    [self.lock unlock];
    return value;
}

- (NSString *)deviceFingerprint {
    [self.lock lock];
    NSString *value = [_deviceFingerprint copy];
    [self.lock unlock];
    return value;
}

- (AJNetTokenSnapshot *)currentSnapshot {
    [self.lock lock];
    AJNetTokenSnapshot *snapshot = [[AJNetTokenSnapshot alloc] initWithAccessToken:_accessToken
                                                                       refreshToken:_refreshToken
                                                                  deviceFingerprint:_deviceFingerprint];
    [self.lock unlock];
    return snapshot;
}

@end
