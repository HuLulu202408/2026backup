//
//  AJMNetworkAdapter.h
//  Ajme
//

#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>
#import "AJNetStatusMonitor.h"
#import "AJBusinessAdapter.h"

@class AJMAppConfig;

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSString * const AJMNetworkAdapterErrorDomain;

typedef NS_ENUM(NSInteger, AJMNetworkAdapterErrorCode) {
    AJMNetworkAdapterErrorCodeInvalidConfiguration = 1,
    AJMNetworkAdapterErrorCodeInvalidBaseURL,
};

/// App-owned configuration for the Core and Business Adapter binding.
///
/// Environment selection and path composition happen outside the Business
/// Adapter. The Adapter receives the already selected base URL and forwards
/// each service path to the Core URL resolver unchanged.
///
/// The token store is intentionally injectable. Production apps should provide
/// a thread-safe Keychain-backed implementation of AJHajiMeTokenStore instead
/// of relying on the default in-memory store.
@interface AJMNetworkStackOptions : NSObject <NSCopying>

/// Required App-provided base URL. No default host is supplied by the Adapter.
@property (nonatomic, copy, nullable) NSURL *baseURL;
@property (nonatomic, strong, nullable) id<AJNetTokenStore> tokenStore;
@property (nonatomic, copy, nullable) NSString *deviceFingerprint;

@property (nonatomic, copy) NSURLSessionConfiguration *sessionConfiguration;
@property (nonatomic, copy) NSDictionary<NSString *, NSString *> *defaultHeaders;
@property (nonatomic, assign) NSTimeInterval defaultTimeoutInterval;
@property (nonatomic, strong) NSOperationQueue *callbackQueue;
@property (nonatomic, assign) NSUInteger maximumConcurrentRequests;
@property (nonatomic, assign) NSURLRequestCachePolicy defaultCachePolicy;
@property (nonatomic, assign) NSUInteger maximumAuthenticationReplayCount;
@property (nonatomic, assign) NSUInteger maximumRetryCount;

/// Optional Core extension points supplied by the host app.
@property (nonatomic, strong, nullable) id<AJRetryPolicy> retryPolicy;
@property (nonatomic, strong, nullable) id<AJNetworkCache> cache;
@property (nonatomic, strong, nullable) id<AJNetworkMonitoring> monitor;
@property (nonatomic, strong, nullable) id<AJNetworkSecurityPolicy> securityPolicy;
@property (nonatomic, copy) NSArray<id<AJNetworkInterceptor>> *interceptors;
@property (nonatomic, strong) id<AJResponseSerializing> responseSerializer;


+ (instancetype)defaultOptionsWithBaseURL:(nullable NSURL *)baseURL
                                 tokenStore:(nullable id<AJNetTokenStore>)tokenStore;

- (instancetype)init NS_DESIGNATED_INITIALIZER;

@end

/// The single App-owned entry point for AJNetworkCore and AJBusinessAdapter.
///
/// Pages and use cases should consume the typed business services exposed here.
/// The Core client remains available for upload/download orchestration such as
/// a third-party pre-signed URL handoff.
@interface AJMNetCoreProvider : NSObject




- (nullable instancetype)initWithBaseURL:(NSURL *)baseURL
                              tokenStore:(nullable id<AJNetTokenStore>)tokenStore
                                    error:(NSError * _Nullable * _Nullable)error;
/// Compatibility initializer. Prefer initWithBaseURL:tokenStore:error: so the
/// Adapter receives only the App-selected endpoint.
- (nullable instancetype)initWithAppConfig:(AJMAppConfig *)appConfig
                                tokenStore:(nullable id<AJNetTokenStore>)tokenStore
                                      error:(NSError * _Nullable * _Nullable)error;

- (nullable instancetype)initWithOptions:(AJMNetworkStackOptions *)options
                                    error:(NSError * _Nullable * _Nullable)error NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;


@property (nonatomic, strong, readonly) AJMNetworkStackOptions *options;
@property (nonatomic, strong, readonly) AJNetworkClient *client;
@property (nonatomic, strong, readonly) id<AJNetTokenStore> tokenStore;



- (void)invalidateAndCancel;

@end

NS_ASSUME_NONNULL_END
