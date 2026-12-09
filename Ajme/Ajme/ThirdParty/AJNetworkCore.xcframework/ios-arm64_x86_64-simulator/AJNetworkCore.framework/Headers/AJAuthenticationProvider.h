#import <Foundation/Foundation.h>

@class AJHTTPRequest;

NS_ASSUME_NONNULL_BEGIN

@interface AJAuthenticationContext : NSObject <NSCopying>

@property (nonatomic, copy, readonly) NSDictionary<NSString *, NSString *> *requestHeaders;
@property (nonatomic, strong, readonly, nullable) NSDate *expirationDate;

- (instancetype)initWithRequestHeaders:(NSDictionary<NSString *, NSString *> *)requestHeaders
                        expirationDate:(nullable NSDate *)expirationDate NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

typedef void (^AJAuthenticationContextCompletion)(AJAuthenticationContext * _Nullable context,
                                                  NSError * _Nullable error);

@protocol AJAuthenticationProvider <NSObject>

- (void)authenticationContextForRequest:(AJHTTPRequest *)request
                             completion:(AJAuthenticationContextCompletion)completion;
- (void)refreshAuthenticationForRequest:(AJHTTPRequest *)request
                             completion:(AJAuthenticationContextCompletion)completion;

@end

@interface AJAuthenticationCoordinator : NSObject

- (instancetype)initWithProvider:(id<AJAuthenticationProvider>)provider
            maximumReplayCount:(NSUInteger)maximumReplayCount;

- (void)contextForRequest:(AJHTTPRequest *)request
               completion:(AJAuthenticationContextCompletion)completion;
- (void)refreshForRequest:(AJHTTPRequest *)request
               completion:(AJAuthenticationContextCompletion)completion;

/// Returns whether this request may perform another authentication replay.
- (BOOL)canReplayRequest:(AJHTTPRequest *)request;

/// Cancels this request's pending context or refresh waiter. An in-flight
/// provider refresh is shared with other requests and is not cancelled.
- (void)cancelRequest:(AJHTTPRequest *)request;

/// Releases replay and cancellation state after a request has completed.
- (void)forgetRequest:(AJHTTPRequest *)request;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
