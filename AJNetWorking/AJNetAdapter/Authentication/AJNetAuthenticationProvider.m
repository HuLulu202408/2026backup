#import "AJNetAuthenticationProvider.h"

NSString * const AJHajiMeAuthenticationErrorDomain = @"com.ajnetworking.hajime.authentication";
NSString * const AJNetAuthenticationServerCodeKey = @"AJNetAuthenticationServerCode";
NSString * const AJNetAuthenticationRequestGenerationKey = @"AJNetAuthenticationRequestGeneration";
NSString * const AJNetAuthenticationCurrentGenerationKey = @"AJNetAuthenticationCurrentGeneration";

static NSError *AJNetAuthenticationError(AJNetAuthenticationErrorCode code,
                                         NSString *description,
                                         NSNumber *serverCode,
                                         NSUInteger requestGeneration,
                                         NSUInteger currentGeneration) {
    NSMutableDictionary *userInfo = [NSMutableDictionary dictionaryWithObject:description
                                                                          forKey:NSLocalizedDescriptionKey];
    if (serverCode) userInfo[AJNetAuthenticationServerCodeKey] = serverCode;
    userInfo[AJNetAuthenticationRequestGenerationKey] = @(requestGeneration);
    userInfo[AJNetAuthenticationCurrentGenerationKey] = @(currentGeneration);
    return [NSError errorWithDomain:AJHajiMeAuthenticationErrorDomain code:code userInfo:userInfo];
}

static NSNumber *AJNetBusinessCodeFromResponse(AJHTTPResponse *response) {
    if (!response.data.length) return nil;
    NSError *error = nil;
    id value = [NSJSONSerialization JSONObjectWithData:response.data options:NSJSONReadingAllowFragments error:&error];
    if (error || ![value isKindOfClass:NSDictionary.class]) return nil;
    id code = value[@"code"];
    if ([code isKindOfClass:NSNumber.class]) return code;
    if (![code isKindOfClass:NSString.class]) return nil;
    NSScanner *scanner = [NSScanner scannerWithString:[(NSString *)code stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]];
    long long integerValue = 0;
    return [scanner scanLongLong:&integerValue] && scanner.isAtEnd ? @(integerValue) : nil;
}

static NSNumber *AJNetBusinessCodeFromError(NSError *error) {
    id value = error.userInfo[@"AJHajiMeBusinessCode"];
    if ([value isKindOfClass:NSNumber.class]) return value;
    if (![value isKindOfClass:NSString.class]) return nil;
    NSScanner *scanner = [NSScanner scannerWithString:[(NSString *)value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]]];
    long long integerValue = 0;
    return [scanner scanLongLong:&integerValue] && scanner.isAtEnd ? @(integerValue) : nil;
}

@interface AJNetTokenRefreshService ()
@property (nonatomic, copy) void (^refreshBlock)(NSString *, AJHajiMeTokenRefreshCompletion);
@property (nonatomic, copy) void (^snapshotRefreshBlock)(NSString *, NSString *, NSString *, AJNetTokenSnapshotRefreshCompletion);
@end

@implementation AJNetTokenRefreshService

- (instancetype)initWithRefreshBlock:(void (^)(NSString *, AJHajiMeTokenRefreshCompletion))refreshBlock {
    self = [super init];
    if (self) _refreshBlock = [refreshBlock copy];
    return self;
}

- (instancetype)initWithSnapshotRefreshBlock:(void (^)(NSString *, NSString *, NSString *, AJNetTokenSnapshotRefreshCompletion))refreshBlock {
    self = [super init];
    if (self) _snapshotRefreshBlock = [refreshBlock copy];
    return self;
}

- (void)refreshWithDeviceFingerprint:(NSString *)deviceFingerprint
                          completion:(AJHajiMeTokenRefreshCompletion)completion {
    if (self.refreshBlock) {
        self.refreshBlock(deviceFingerprint, completion);
        return;
    }
    if (self.snapshotRefreshBlock) {
        self.snapshotRefreshBlock(nil, nil, deviceFingerprint, completion);
        return;
    }
    if (completion) completion(nil, nil, AJNetAuthenticationError(AJNetAuthenticationErrorCodeConfiguration,
                                                                   @"No token refresh service is configured.", nil, 0, 0));
}

- (void)refreshWithAccessToken:(NSString *)accessToken
                    refreshToken:(NSString *)refreshToken
              deviceFingerprint:(NSString *)deviceFingerprint
                       completion:(AJNetTokenSnapshotRefreshCompletion)completion {
    if (self.snapshotRefreshBlock) {
        self.snapshotRefreshBlock(accessToken, refreshToken, deviceFingerprint, completion);
        return;
    }
    if (self.refreshBlock) {
        self.refreshBlock(deviceFingerprint, completion);
        return;
    }
    if (completion) completion(nil, nil, AJNetAuthenticationError(AJNetAuthenticationErrorCodeConfiguration,
                                                                   @"No token refresh service is configured.", nil, 0, 0));
}

@end

@interface AJNetAuthRequestState : NSObject <NSCopying>
@property (nonatomic, copy) NSString *requestIdentifier;
@property (nonatomic, assign) NSUInteger sessionGeneration;
@property (nonatomic, assign) NSUInteger tokenGeneration;
@property (nonatomic, copy, nullable) NSString *accessToken;
@property (nonatomic, copy, nullable) NSString *refreshToken;
@property (nonatomic, copy, nullable) NSString *deviceFingerprint;
@end

@implementation AJNetAuthRequestState

- (id)copyWithZone:(NSZone *)zone {
    AJNetAuthRequestState *copy = [AJNetAuthRequestState new];
    copy.requestIdentifier = self.requestIdentifier;
    copy.sessionGeneration = self.sessionGeneration;
    copy.tokenGeneration = self.tokenGeneration;
    copy.accessToken = self.accessToken;
    copy.refreshToken = self.refreshToken;
    copy.deviceFingerprint = self.deviceFingerprint;
    return copy;
}

@end

@interface AJNetAuthenticationProvider ()
@property (nonatomic, strong) id<AJNetTokenStore> tokenStore;
@property (nonatomic, strong) id<AJHajiMeTokenRefreshing> refreshService;
@property (nonatomic, strong) dispatch_queue_t stateQueue;
@property (nonatomic, strong) NSMutableDictionary<NSString *, AJNetAuthRequestState *> *requestStates;
@property (nonatomic, strong) NSMutableArray *refreshWaiters;
@property (nonatomic, assign) NSUInteger sessionGeneration;
@property (nonatomic, assign) NSUInteger tokenGeneration;
@property (nonatomic, copy, nullable) NSString *observedAccessToken;
@property (nonatomic, copy, nullable) NSString *observedRefreshToken;
@property (nonatomic, assign) BOOL refreshInFlight;
@property (nonatomic, strong, nullable) AJNetAuthRequestState *refreshState;
@property (nonatomic, assign) BOOL sessionInvalidationSent;
@end

@implementation AJNetAuthenticationProvider

- (instancetype)initWithTokenStore:(id<AJNetTokenStore>)tokenStore
                    refreshService:(id<AJHajiMeTokenRefreshing>)refreshService {
    self = [super init];
    if (self) {
        _tokenStore = tokenStore;
        _refreshService = refreshService;
        _stateQueue = dispatch_queue_create("com.ajnetadapter.authentication", DISPATCH_QUEUE_SERIAL);
        _requestStates = [NSMutableDictionary dictionary];
        _refreshWaiters = [NSMutableArray array];
    }
    return self;
}

- (AJNetTokenSnapshot *)tokenSnapshot {
    if ([self.tokenStore respondsToSelector:@selector(currentSnapshot)]) {
        return [self.tokenStore currentSnapshot];
    }
    return [[AJNetTokenSnapshot alloc] initWithAccessToken:self.tokenStore.accessToken
                                             refreshToken:self.tokenStore.refreshToken
                                        deviceFingerprint:self.tokenStore.deviceFingerprint];
}

- (void)observeSnapshot:(AJNetTokenSnapshot *)snapshot {
    BOOL changed = ![self.observedAccessToken isEqualToString:snapshot.accessToken] ||
        ![self.observedRefreshToken isEqualToString:snapshot.refreshToken];
    if (changed) {
        self.tokenGeneration += 1;
        self.observedAccessToken = [snapshot.accessToken copy];
        self.observedRefreshToken = [snapshot.refreshToken copy];
    }
}

- (AJNetAuthRequestState *)stateForRequest:(AJHTTPRequest *)request snapshot:(AJNetTokenSnapshot *)snapshot {
    AJNetAuthRequestState *state = [AJNetAuthRequestState new];
    state.requestIdentifier = request.requestIdentifier;
    state.sessionGeneration = self.sessionGeneration;
    state.tokenGeneration = self.tokenGeneration;
    state.accessToken = snapshot.accessToken;
    state.refreshToken = snapshot.refreshToken;
    state.deviceFingerprint = snapshot.deviceFingerprint;
    return state;
}

- (AJAuthenticationContext *)contextForSnapshot:(AJNetTokenSnapshot *)snapshot {
    if (snapshot.accessToken.length == 0) return nil;
    NSMutableDictionary *headers = [NSMutableDictionary dictionaryWithObject:snapshot.accessToken forKey:@"token"];
    if (snapshot.refreshToken.length > 0) headers[@"X-Refresh-Token"] = snapshot.refreshToken;
    return [[AJAuthenticationContext alloc] initWithRequestHeaders:headers expirationDate:nil];
}

- (void)authenticationContextForRequest:(AJHTTPRequest *)request
                             completion:(AJAuthenticationContextCompletion)completion {
    AJNetTokenSnapshot *snapshot = [self tokenSnapshot];
    if (snapshot.accessToken.length == 0) {
        if (completion) completion(nil, nil);
        return;
    }
    dispatch_sync(self.stateQueue, ^{
        [self observeSnapshot:snapshot];
        self.requestStates[request.requestIdentifier] = [self stateForRequest:request snapshot:snapshot];
    });
    if (completion) completion([self contextForSnapshot:snapshot], nil);
}

- (void)beginSession {
    dispatch_sync(self.stateQueue, ^{
        self.sessionGeneration += 1;
        self.tokenGeneration = 0;
        self.observedAccessToken = nil;
        self.observedRefreshToken = nil;
        self.sessionInvalidationSent = NO;
        [self.requestStates removeAllObjects];
    });
}

- (void)endSession {
    dispatch_sync(self.stateQueue, ^{
        self.sessionGeneration += 1;
        self.tokenGeneration = 0;
        self.observedAccessToken = nil;
        self.observedRefreshToken = nil;
        [self.requestStates removeAllObjects];
        [self.tokenStore clearTokens];
    });
}

- (BOOL)invalidateForCurrentFailureOnStateQueue:(NSError *)error {
    if (self.sessionInvalidationSent) return NO;
    self.sessionInvalidationSent = YES;
    self.sessionGeneration += 1;
    self.tokenGeneration = 0;
    self.observedAccessToken = nil;
    self.observedRefreshToken = nil;
    [self.requestStates removeAllObjects];
    [self.tokenStore clearTokens];
    return YES;
}

- (void)refreshAuthenticationForRequest:(AJHTTPRequest *)request
                             completion:(AJAuthenticationContextCompletion)completion {
    __block AJNetAuthRequestState *state = nil;
    dispatch_sync(self.stateQueue, ^{ state = [self.requestStates[request.requestIdentifier] copy]; });
    if (!state) {
        AJNetTokenSnapshot *snapshot = [self tokenSnapshot];
        dispatch_sync(self.stateQueue, ^{
            [self observeSnapshot:snapshot];
            state = [self stateForRequest:request snapshot:snapshot];
        });
    }
    [self refreshIfNeededForState:state completion:completion];
}

- (void)refreshIfNeededForState:(AJNetAuthRequestState *)state
                     completion:(AJAuthenticationContextCompletion)completion {
    if (!completion) return;
    dispatch_async(self.stateQueue, ^{
        if (state.sessionGeneration != self.sessionGeneration) {
            completion(nil, AJNetAuthenticationError(AJNetAuthenticationErrorCodeStaleResponse,
                                                     @"The authentication response belongs to an old session.", nil,
                                                     state.tokenGeneration, self.tokenGeneration));
            return;
        }
        if (state.tokenGeneration < self.tokenGeneration) {
            completion([self contextForSnapshot:[self tokenSnapshot]], nil);
            return;
        }
        [self.refreshWaiters addObject:[completion copy]];
        if (self.refreshInFlight) return;
        self.refreshInFlight = YES;
        self.refreshState = [state copy];
        AJNetAuthRequestState *expected = [state copy];
        id<AJHajiMeTokenRefreshing> service = self.refreshService;
        void (^finish)(NSString *, NSString *, NSError *) = ^(NSString *accessToken, NSString *refreshToken, NSError *error) {
            dispatch_async(self.stateQueue, ^{
                NSArray *waiters = [self.refreshWaiters copy];
                [self.refreshWaiters removeAllObjects];
                self.refreshInFlight = NO;
                self.refreshState = nil;
                NSError *finalError = error;
                AJAuthenticationContext *context = nil;
                BOOL shouldNotifySessionInvalidation = NO;
                if (!finalError && accessToken.length > 0) {
                    if (expected.sessionGeneration != self.sessionGeneration) {
                        finalError = AJNetAuthenticationError(AJNetAuthenticationErrorCodeStaleResponse,
                                                             @"The refresh result belongs to an old session.", nil,
                                                             expected.tokenGeneration, self.tokenGeneration);
                    } else {
                        AJNetTokenSnapshot *current = [self tokenSnapshot];
                        if (self.tokenGeneration > expected.tokenGeneration && current.accessToken.length > 0) {
                            context = [self contextForSnapshot:current];
                        } else {
                            [self.tokenStore saveAccessToken:accessToken refreshToken:refreshToken];
                            AJNetTokenSnapshot *installed = [self tokenSnapshot];
                            self.tokenGeneration += 1;
                            self.observedAccessToken = installed.accessToken;
                            self.observedRefreshToken = installed.refreshToken;
                            context = [self contextForSnapshot:installed];
                        }
                    }
                }
                NSNumber *refreshBusinessCode = AJNetBusinessCodeFromError(finalError);
                if (refreshBusinessCode.integerValue == 30004) {
                    finalError = AJNetAuthenticationError(AJNetAuthenticationErrorCodeSessionInvalidated,
                                                         @"The refresh token is no longer valid.",
                                                         refreshBusinessCode, expected.tokenGeneration, self.tokenGeneration);
                    shouldNotifySessionInvalidation = [self invalidateForCurrentFailureOnStateQueue:finalError];
                }
                if (!context && !finalError) {
                    finalError = AJNetAuthenticationError(AJNetAuthenticationErrorCodeRefreshFailed,
                                                         @"Token refresh returned no access token.", nil,
                                                         expected.tokenGeneration, self.tokenGeneration);
                }
                for (AJAuthenticationContextCompletion waiter in waiters) waiter([context copy], finalError);
                if (shouldNotifySessionInvalidation && self.sessionInvalidationHandler) {
                    void (^handler)(NSError *) = [self.sessionInvalidationHandler copy];
                    dispatch_async(dispatch_get_main_queue(), ^{ handler(finalError); });
                }
            });
        };
        if (!service) {
            finish(nil, nil, AJNetAuthenticationError(AJNetAuthenticationErrorCodeConfiguration,
                                                      @"No token refresh service is configured.", nil,
                                                      expected.tokenGeneration, self.tokenGeneration));
        } else if ([service respondsToSelector:@selector(refreshWithAccessToken:refreshToken:deviceFingerprint:completion:)]) {
            [service refreshWithAccessToken:expected.accessToken
                                refreshToken:expected.refreshToken
                          deviceFingerprint:expected.deviceFingerprint ?: @""
                                   completion:finish];
        } else if ([service respondsToSelector:@selector(refreshWithDeviceFingerprint:completion:)]) {
            [service refreshWithDeviceFingerprint:expected.deviceFingerprint ?: @"" completion:finish];
        } else {
            finish(nil, nil, AJNetAuthenticationError(AJNetAuthenticationErrorCodeConfiguration,
                                                      @"The token refresh service does not implement a refresh method.", nil,
                                                      expected.tokenGeneration, self.tokenGeneration));
        }
    });
}

- (void)invalidateForCurrentFailure:(NSError *)error {
    __block BOOL shouldNotify = NO;
    dispatch_sync(self.stateQueue, ^{
        shouldNotify = [self invalidateForCurrentFailureOnStateQueue:error];
    });
    if (shouldNotify && self.sessionInvalidationHandler) {
        void (^handler)(NSError *) = [self.sessionInvalidationHandler copy];
        dispatch_async(dispatch_get_main_queue(), ^{ handler(error); });
    }
}

- (void)evaluateRequest:(AJHTTPRequest *)request
               response:(AJHTTPResponse *)response
                  error:(NSError *)error
             retryCount:(NSUInteger)retryCount
             completion:(void (^)(AJNetworkResponseDecision decision, NSError * _Nullable error))completion {
    if (!completion || !response || request.authenticationRequirement == AJRequestAuthenticationRequirementNone ||
        [request.path hasSuffix:@"player/refreshToken"]) {
        if (completion) completion(AJNetworkResponseDecisionFinish, error);
        return;
    }
    NSNumber *businessCode = AJNetBusinessCodeFromResponse(response);
    BOOL statusAuthFailure = response.statusCode == 401 || response.statusCode == 403;
    BOOL shortTokenExpired = businessCode.integerValue == 30003;
    BOOL staleOrInvalid = businessCode.integerValue == 30004;
    if (!statusAuthFailure && !shortTokenExpired && !staleOrInvalid) {
        completion(AJNetworkResponseDecisionFinish, error);
        return;
    }
    __block AJNetAuthRequestState *state = nil;
    dispatch_sync(self.stateQueue, ^{ state = [self.requestStates[request.requestIdentifier] copy]; });
    if (!state) {
        completion(AJNetworkResponseDecisionFinish, error);
        return;
    }
    __block NSUInteger currentSession = 0;
    __block NSUInteger currentToken = 0;
    dispatch_sync(self.stateQueue, ^{
        AJNetTokenSnapshot *snapshot = [self tokenSnapshot];
        [self observeSnapshot:snapshot];
        currentSession = self.sessionGeneration;
        currentToken = self.tokenGeneration;
    });
    if (state.sessionGeneration != currentSession) {
        NSError *staleError = AJNetAuthenticationError(AJNetAuthenticationErrorCodeStaleResponse,
                                                       @"A response from an old session was ignored.",
                                                       businessCode, state.tokenGeneration, currentToken);
        completion(AJNetworkResponseDecisionFinish, staleError);
        return;
    }
    if (staleOrInvalid) {
        if (state.tokenGeneration < currentToken && retryCount == 0) {
            completion(AJNetworkResponseDecisionRetry, nil);
            return;
        }
        NSError *sessionError = AJNetAuthenticationError(AJNetAuthenticationErrorCodeSessionInvalidated,
                                                        @"The current session is no longer valid.",
                                                        businessCode, state.tokenGeneration, currentToken);
        [self invalidateForCurrentFailure:sessionError];
        completion(AJNetworkResponseDecisionFinish, sessionError);
        return;
    }
    if (state.tokenGeneration < currentToken && retryCount == 0) {
        completion(AJNetworkResponseDecisionRetry, nil);
        return;
    }
    [self refreshIfNeededForState:state completion:^(AJAuthenticationContext *context, NSError *refreshError) {
        completion(refreshError || !context ? AJNetworkResponseDecisionFinish : AJNetworkResponseDecisionRetry,
                   refreshError);
    }];
}

@end
