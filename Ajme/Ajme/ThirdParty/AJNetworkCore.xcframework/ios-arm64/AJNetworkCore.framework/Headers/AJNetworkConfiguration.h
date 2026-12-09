#import <Foundation/Foundation.h>

@protocol AJAuthenticationProvider;
@protocol AJNetworkInterceptor;
@protocol AJNetworkMonitoring;
@protocol AJNetworkCache;
@protocol AJNetworkSecurityPolicy;
@protocol AJRequestURLResolving;
@protocol AJRetryPolicy;
@protocol AJResponseSerializing;
@protocol AJNetworkResponsePolicy;

NS_ASSUME_NONNULL_BEGIN

@interface AJNetworkConfiguration : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSURLSessionConfiguration *sessionConfiguration;
@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSString *> *defaultHeaders;
/// A value of 0 uses the Core default baseline of 60 seconds.
@property (nonatomic, assign, readonly) NSTimeInterval defaultTimeoutInterval;
@property (nonatomic, strong, readonly) NSOperationQueue *callbackQueue;
/// A value of 0 delegates request concurrency to NSURLSession.
@property (nonatomic, assign, readonly) NSUInteger maximumConcurrentRequests;
@property (nonatomic, assign, readonly) NSURLRequestCachePolicy defaultCachePolicy;
@property (nonatomic, assign, readonly) NSUInteger maximumAuthenticationReplayCount;
/// Core automatic retry safety cap. The legacy initializer defaults this to 3; 0 disables Core retries.
@property (nonatomic, assign, readonly) NSUInteger maximumRetryCount;
/// Maximum retries requested by the injected response policy.
@property (nonatomic, assign, readonly) NSUInteger maximumResponsePolicyRetryCount;
@property (nonatomic, strong, readonly, nullable) id<AJRequestURLResolving> URLResolver;
@property (nonatomic, strong, readonly, nullable) id<AJAuthenticationProvider> authenticationProvider;
@property (nonatomic, strong, readonly, nullable) id<AJRetryPolicy> retryPolicy;
@property (nonatomic, strong, readonly, nullable) id<AJNetworkCache> cache;
@property (nonatomic, strong, readonly, nullable) id<AJNetworkMonitoring> monitor;
@property (nonatomic, strong, readonly, nullable) id<AJNetworkSecurityPolicy> securityPolicy;
@property (nonatomic, strong, readonly, nullable) id<AJNetworkResponsePolicy> responsePolicy;
@property (nonatomic, copy, readonly) NSArray<id<AJNetworkInterceptor>> *interceptors;
@property (nonatomic, strong, readonly) id<AJResponseSerializing> defaultResponseSerializer;

- (instancetype)initWithSessionConfiguration:(NSURLSessionConfiguration *)sessionConfiguration
                              defaultHeaders:(nullable NSDictionary<NSString *, NSString *> *)defaultHeaders
                       defaultTimeoutInterval:(NSTimeInterval)defaultTimeoutInterval
                                callbackQueue:(NSOperationQueue *)callbackQueue
                     maximumConcurrentRequests:(NSUInteger)maximumConcurrentRequests
                          defaultCachePolicy:(NSURLRequestCachePolicy)defaultCachePolicy
               maximumAuthenticationReplayCount:(NSUInteger)maximumAuthenticationReplayCount
                                  URLResolver:(nullable id<AJRequestURLResolving>)URLResolver
                         authenticationProvider:(nullable id<AJAuthenticationProvider>)authenticationProvider
                                   retryPolicy:(nullable id<AJRetryPolicy>)retryPolicy
                                          cache:(nullable id<AJNetworkCache>)cache
                                        monitor:(nullable id<AJNetworkMonitoring>)monitor
                                securityPolicy:(nullable id<AJNetworkSecurityPolicy>)securityPolicy
                                   interceptors:(nullable NSArray<id<AJNetworkInterceptor>> *)interceptors
                     defaultResponseSerializer:(id<AJResponseSerializing>)defaultResponseSerializer;

- (instancetype)initWithSessionConfiguration:(NSURLSessionConfiguration *)sessionConfiguration
                              defaultHeaders:(nullable NSDictionary<NSString *, NSString *> *)defaultHeaders
                       defaultTimeoutInterval:(NSTimeInterval)defaultTimeoutInterval
                                callbackQueue:(NSOperationQueue *)callbackQueue
                    maximumConcurrentRequests:(NSUInteger)maximumConcurrentRequests
                         defaultCachePolicy:(NSURLRequestCachePolicy)defaultCachePolicy
              maximumAuthenticationReplayCount:(NSUInteger)maximumAuthenticationReplayCount
                         maximumRetryCount:(NSUInteger)maximumRetryCount
                                  URLResolver:(nullable id<AJRequestURLResolving>)URLResolver
                         authenticationProvider:(nullable id<AJAuthenticationProvider>)authenticationProvider
                                   retryPolicy:(nullable id<AJRetryPolicy>)retryPolicy
                                          cache:(nullable id<AJNetworkCache>)cache
                                        monitor:(nullable id<AJNetworkMonitoring>)monitor
                                securityPolicy:(nullable id<AJNetworkSecurityPolicy>)securityPolicy
                                  interceptors:(nullable NSArray<id<AJNetworkInterceptor>> *)interceptors
                     defaultResponseSerializer:(id<AJResponseSerializing>)defaultResponseSerializer NS_DESIGNATED_INITIALIZER;

- (instancetype)initWithSessionConfiguration:(NSURLSessionConfiguration *)sessionConfiguration
                              defaultHeaders:(nullable NSDictionary<NSString *, NSString *> *)defaultHeaders
                       defaultTimeoutInterval:(NSTimeInterval)defaultTimeoutInterval
                                callbackQueue:(NSOperationQueue *)callbackQueue
                    maximumConcurrentRequests:(NSUInteger)maximumConcurrentRequests
                         defaultCachePolicy:(NSURLRequestCachePolicy)defaultCachePolicy
              maximumAuthenticationReplayCount:(NSUInteger)maximumAuthenticationReplayCount
                         maximumRetryCount:(NSUInteger)maximumRetryCount
                                  URLResolver:(nullable id<AJRequestURLResolving>)URLResolver
                         authenticationProvider:(nullable id<AJAuthenticationProvider>)authenticationProvider
                                   retryPolicy:(nullable id<AJRetryPolicy>)retryPolicy
                                          cache:(nullable id<AJNetworkCache>)cache
                                        monitor:(nullable id<AJNetworkMonitoring>)monitor
                                securityPolicy:(nullable id<AJNetworkSecurityPolicy>)securityPolicy
                                  interceptors:(nullable NSArray<id<AJNetworkInterceptor>> *)interceptors
                     defaultResponseSerializer:(id<AJResponseSerializing>)defaultResponseSerializer
                                responsePolicy:(nullable id<AJNetworkResponsePolicy>)responsePolicy
                   maximumResponsePolicyRetryCount:(NSUInteger)maximumResponsePolicyRetryCount;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
