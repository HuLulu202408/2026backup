#import "AJHajiMeAuthenticationProvider.h"

NSString * const AJHajiMeAuthenticationErrorDomain = @"com.ajnetworking.hajime.authentication";

static NSError *AJHajiMeAuthenticationError(NSString *description) {
    return [NSError errorWithDomain:AJHajiMeAuthenticationErrorDomain
                                code:1
                            userInfo:@{NSLocalizedDescriptionKey: description}];
}

@interface AJHajiMeTokenRefreshService ()
@property (nonatomic, copy) void (^refreshBlock)(NSString *, AJHajiMeTokenRefreshCompletion);
@end

@implementation AJHajiMeTokenRefreshService

- (instancetype)initWithRefreshBlock:(void (^)(NSString *, AJHajiMeTokenRefreshCompletion))refreshBlock {
    self = [super init];
    if (self) _refreshBlock = [refreshBlock copy];
    return self;
}

- (void)refreshWithDeviceFingerprint:(NSString *)deviceFingerprint
                          completion:(AJHajiMeTokenRefreshCompletion)completion {
    if (!self.refreshBlock) {
        if (completion) completion(nil, nil, AJHajiMeAuthenticationError(@"No token refresh service is configured."));
        return;
    }
    self.refreshBlock(deviceFingerprint, completion);
}

@end

@interface AJHajiMeAuthenticationProvider ()
@property (nonatomic, strong) id<AJHajiMeTokenStore> tokenStore;
@property (nonatomic, strong) id<AJHajiMeTokenRefreshing> refreshService;
@end

@implementation AJHajiMeAuthenticationProvider

- (instancetype)initWithTokenStore:(id<AJHajiMeTokenStore>)tokenStore
                    refreshService:(id<AJHajiMeTokenRefreshing>)refreshService {
    self = [super init];
    if (self) {
        _tokenStore = tokenStore;
        _refreshService = refreshService;
    }
    return self;
}

- (void)authenticationContextForRequest:(AJHTTPRequest *)request
                             completion:(AJAuthenticationContextCompletion)completion {
    NSString *accessToken = self.tokenStore.accessToken;
    if (accessToken.length == 0) {
        if (completion) completion(nil, nil);
        return;
    }
    NSMutableDictionary *headers = [NSMutableDictionary dictionaryWithObject:accessToken forKey:@"Authorization"];
    if (self.tokenStore.refreshToken.length > 0) headers[@"X-Refresh-Token"] = self.tokenStore.refreshToken;
    if (completion) completion([[AJAuthenticationContext alloc] initWithRequestHeaders:headers expirationDate:nil], nil);
}

- (void)refreshAuthenticationForRequest:(AJHTTPRequest *)request
                             completion:(AJAuthenticationContextCompletion)completion {
    NSString *fingerprint = self.tokenStore.deviceFingerprint;
    if (fingerprint.length == 0) {
        if (completion) completion(nil, AJHajiMeAuthenticationError(@"A device fingerprint is required to refresh authentication."));
        return;
    }
    [self.refreshService refreshWithDeviceFingerprint:fingerprint completion:^(NSString *accessToken, NSString *refreshToken, NSError *error) {
        if (error || accessToken.length == 0) {
            if (completion) completion(nil, error ?: AJHajiMeAuthenticationError(@"Token refresh returned no access token."));
            return;
        }
        [self.tokenStore saveAccessToken:accessToken refreshToken:refreshToken];
        NSMutableDictionary *headers = [NSMutableDictionary dictionaryWithObject:accessToken forKey:@"Authorization"];
        if (refreshToken.length > 0) headers[@"X-Refresh-Token"] = refreshToken;
        if (completion) completion([[AJAuthenticationContext alloc] initWithRequestHeaders:headers expirationDate:nil], nil);
    }];
}

@end
