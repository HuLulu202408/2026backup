//
//  AJMNetworkAdapter.m
//  Ajme
//

#import "AJMNetCoreProvider.h"
#import "AJMAppConfig.h"

NSString * const AJMNetworkAdapterErrorDomain = @"AJMNetworkAdapterErrorDomain";

static NSError *AJMNetworkAdapterMakeError(AJMNetworkAdapterErrorCode code, NSString *message) {
    return [NSError errorWithDomain:AJMNetworkAdapterErrorDomain
                                code:code
                            userInfo:@{NSLocalizedDescriptionKey: message}];
}

static BOOL AJMNetworkAdapterIsValidBaseURL(NSURL *URL) {
    if (!URL) {
        return NO;
    }
    NSString *scheme = URL.scheme.lowercaseString;
    return ([scheme isEqualToString:@"https"] || [scheme isEqualToString:@"http"]) &&
        URL.host.length > 0;
}

@implementation AJMNetworkStackOptions

+ (instancetype)defaultOptionsWithBaseURL:(NSURL *)baseURL
                                 tokenStore:(id<AJNetTokenStore>)tokenStore {
    AJMNetworkStackOptions *options = [[self alloc] init];
    options.baseURL = baseURL;
    options.tokenStore = tokenStore;
    return options;
}

- (instancetype)init {
    self = [super init];
    if (!self) {
        return nil;
    }

    _sessionConfiguration = [NSURLSessionConfiguration defaultSessionConfiguration];
    _defaultHeaders = @{ @"Accept": @"application/json" };
    _defaultTimeoutInterval = 60.0;
    _callbackQueue = [[NSOperationQueue alloc] init];
    _callbackQueue.maxConcurrentOperationCount = 1;
    _callbackQueue.name = @"com.hajime.ajme.network.callback";
    _maximumConcurrentRequests = 0;
    _defaultCachePolicy = NSURLRequestUseProtocolCachePolicy;
    // Business Adapter owns the complete 401/403/30003/30004 flow. Core
    // still supplies authentication headers, but must not run a second
    // independent refresh coordinator.
    _maximumAuthenticationReplayCount = 0;
    _maximumRetryCount = 3;
    _interceptors = @[];
    _responseSerializer = [[AJDefaultResponseSerializer alloc]
        initWithType:AJResponseSerializationTypeJSON
        allowsEmptyResponse:NO];

    
    return self;
}

- (id)copyWithZone:(NSZone *)zone {
    AJMNetworkStackOptions *copy = [[[self class] allocWithZone:zone] init];
    copy.baseURL = self.baseURL;
    copy.tokenStore = self.tokenStore;
    copy.deviceFingerprint = self.deviceFingerprint;
    copy.sessionConfiguration = self.sessionConfiguration;
    copy.defaultHeaders = self.defaultHeaders;
    copy.defaultTimeoutInterval = self.defaultTimeoutInterval;
    copy.callbackQueue = self.callbackQueue;
    copy.maximumConcurrentRequests = self.maximumConcurrentRequests;
    copy.defaultCachePolicy = self.defaultCachePolicy;
    copy.maximumAuthenticationReplayCount = self.maximumAuthenticationReplayCount;
    copy.maximumRetryCount = self.maximumRetryCount;
    copy.retryPolicy = self.retryPolicy;
    copy.cache = self.cache;
    copy.monitor = self.monitor;
    copy.securityPolicy = self.securityPolicy;
    copy.interceptors = self.interceptors;
    copy.responseSerializer = self.responseSerializer;
    return copy;
}

@end

@interface AJMNetCoreProvider ()

@property (nonatomic, strong, readwrite) AJMNetworkStackOptions *options;
@property (nonatomic, strong, readwrite) id<AJNetTokenStore> tokenStore;
@property (nonatomic, strong, readwrite) AJNetworkClient *client;
@property (nonatomic, strong) AJNetAuthMoudelService *authenticationService;

@end

@implementation AJMNetCoreProvider


- (instancetype)initWithBaseURL:(NSURL *)baseURL
                       tokenStore:(id<AJNetTokenStore>)tokenStore
                             error:(NSError **)error {
    AJMNetworkStackOptions *options =
        [AJMNetworkStackOptions defaultOptionsWithBaseURL:baseURL
                                                tokenStore:tokenStore];
    
    return [self initWithOptions:options error:error];
}

- (instancetype)initWithAppConfig:(AJMAppConfig *)appConfig
                        tokenStore:(id<AJNetTokenStore>)tokenStore
                              error:(NSError **)error {
    if (!appConfig)
    {
        if (error) {
            *error = AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidConfiguration,
                @"AJMAppConfig must not be nil.");
        }

        return nil;
    }
    

    NSURL *baseURL = appConfig.baseURL.length > 0
        ? [NSURL URLWithString:appConfig.baseURL]
        : nil;
    if (!AJMNetworkAdapterIsValidBaseURL(baseURL)) {
        if (error) {
            *error = AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidBaseURL,
                @"AJMAppConfig must provide a valid baseURL value.");
        }
        return nil;
    }

    AJMNetworkStackOptions *options =
        [AJMNetworkStackOptions defaultOptionsWithBaseURL:baseURL
                                                tokenStore:tokenStore];
    
    return [self initWithOptions:options error:error];
}

- (instancetype)initWithOptions:(AJMNetworkStackOptions *)options
                            error:(NSError **)error {
    
    if (!options)
    {
        if (error) {
            *error = AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidConfiguration,
                @"AJMNetworkStackOptions must not be nil.");
        }
        return nil;
    }

    if (!options.baseURL)
    {
        if (error) {
            *error = AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidBaseURL,
                @"baseURL must be provided by the App configuration.");
        }
        return nil;
    }

    self = [super init];
    if (!self) {
        return nil;
    }

    _options = [options copy];
    _tokenStore = _options.tokenStore;
    if (!_tokenStore)
    {
        NSString *deviceFingerprint = _options.deviceFingerprint ?: @"device-id";
        _tokenStore = [[AJMemoryTokenStore alloc]
            initWithAccessToken:nil
                   refreshToken:nil
              deviceFingerprint:deviceFingerprint];
        _options.tokenStore = _tokenStore;
    }

    if (!AJMNetworkAdapterIsValidBaseURL(_options.baseURL)) {
        if (error) {
            *error = AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidBaseURL,
                @"baseURL must be an absolute HTTP or HTTPS URL with a host.");
        }
        return nil;
    }
    if (!_options.sessionConfiguration || !_options.callbackQueue || !_options.responseSerializer) {
        if (error) {
            *error = AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidConfiguration,
                @"sessionConfiguration, callbackQueue and responseSerializer are required.");
        }
        return nil;
    }

    
    
    AJAPIHostResolver *hostResolver =
        [[AJAPIHostResolver alloc] initWithBaseURL:_options.baseURL];
    
    AJAPIURLResolver *URLResolver =
        [[AJAPIURLResolver alloc] initWithHostResolver:hostResolver];
    
    
    AJNetHeaderInterceptor *headerInterceptor =
        [[AJNetHeaderInterceptor alloc] initWithHostResolver:hostResolver];

    // The service is created after the refresh block. __block keeps the
    // captured reference updateable once the authentication service exists,
    // while __weak avoids a client -> provider -> refresh block -> service
    // retain cycle.
    __block __weak AJNetAuthMoudelService *weakAuthentication = nil;
    
    AJNetTokenRefreshService *refreshService =
        [[AJNetTokenRefreshService alloc]
            initWithSnapshotRefreshBlock:^(NSString *accessToken,
                                           NSString *refreshToken,
                                           NSString *deviceFingerprint,
                                           AJNetTokenSnapshotRefreshCompletion completion) {
            
        AJNetAuthMoudelService *authentication = weakAuthentication;
        if (!authentication) {
            completion(nil, nil, AJMNetworkAdapterMakeError(
                AJMNetworkAdapterErrorCodeInvalidConfiguration,
                @"Authentication service is unavailable."));
            return;
        }
        [authentication refreshWithAccessToken:accessToken
                                   refreshToken:refreshToken
                             deviceFingerprint:deviceFingerprint
                                      completion:completion];
    }];
    
    AJNetAuthenticationProvider *authenticationProvider =
        [[AJNetAuthenticationProvider alloc]
            initWithTokenStore:_tokenStore
                refreshService:refreshService];

    NSMutableArray<id<AJNetworkInterceptor>> *interceptors =
        [_options.interceptors mutableCopy] ?: [NSMutableArray array];
    [interceptors insertObject:headerInterceptor atIndex:0];

    AJNetworkConfiguration *networkConfiguration =
        [[AJNetworkConfiguration alloc]
            initWithSessionConfiguration:_options.sessionConfiguration
                           defaultHeaders:_options.defaultHeaders
                    defaultTimeoutInterval:_options.defaultTimeoutInterval
                             callbackQueue:_options.callbackQueue
                  maximumConcurrentRequests:_options.maximumConcurrentRequests
                       defaultCachePolicy:_options.defaultCachePolicy
            // Authentication replay is coordinated by AJNetAuthenticationProvider;
            // allowing Core's legacy coordinator here would create a second
            // refresh path for the same 401 response.
            maximumAuthenticationReplayCount:0
                       maximumRetryCount:_options.maximumRetryCount
                             URLResolver:URLResolver
                authenticationProvider:authenticationProvider
                           retryPolicy:_options.retryPolicy
                          cache:_options.cache
                        monitor:_options.monitor
                 securityPolicy:_options.securityPolicy
                  interceptors:interceptors
       defaultResponseSerializer:_options.responseSerializer
                    responsePolicy:authenticationProvider
       maximumResponsePolicyRetryCount:1];
    

    _client = [[AJNetworkClient alloc] initWithConfiguration:networkConfiguration];

    // The refresh block is installed before the Core client exists. Build the
    // concrete service after the client and then publish it through the
    // captured weak reference. The provider retains the service so refresh
    // callbacks remain available for the lifetime of the client.
    self.authenticationService = [[AJNetAuthMoudelService alloc]
        initWithRequestPerformer:_client
                   requestFactory:[AJAPIRequestFactory new]
               responseValidator:[AJAPIResponseValidator new]];
    weakAuthentication = self.authenticationService;

    return self;
}



- (void)invalidateAndCancel {
    [self.client invalidateAndCancel];
}

@end
