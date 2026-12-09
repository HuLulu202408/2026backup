#import <Foundation/Foundation.h>
#import "AJNetworkTask.h"

@class AJHTTPRequest;
@class AJHTTPResponse;
@class AJNetworkConfiguration;
@protocol AJResponseSerializing;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJNetworkResponseDecision) {
    AJNetworkResponseDecisionFinish = 0,
    AJNetworkResponseDecisionRetry,
};

/// Business-neutral response hook. Core executes the decision but does not
/// interpret business codes or authentication semantics.
@protocol AJNetworkResponsePolicy <NSObject>

- (void)evaluateRequest:(AJHTTPRequest *)request
               response:(nullable AJHTTPResponse *)response
                  error:(nullable NSError *)error
             retryCount:(NSUInteger)retryCount
             completion:(void (^)(AJNetworkResponseDecision decision,
                                  NSError * _Nullable error))completion;

@end

@interface AJNetworkClient : NSObject

@property (nonatomic, copy, readonly) AJNetworkConfiguration *configuration;

- (instancetype)initWithConfiguration:(AJNetworkConfiguration *)configuration;

- (AJNetworkTask *)performRequest:(AJHTTPRequest *)request
               responseSerializer:(nullable id<AJResponseSerializing>)responseSerializer
                        completion:(AJNetworkCompletion)completion;

- (void)cancelAllRequests;
- (void)invalidateAndCancel;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
