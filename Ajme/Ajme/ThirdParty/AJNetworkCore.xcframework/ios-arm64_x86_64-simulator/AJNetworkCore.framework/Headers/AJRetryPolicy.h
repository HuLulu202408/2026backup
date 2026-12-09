#import <Foundation/Foundation.h>

@class AJHTTPRequest;
@class AJHTTPResponse;

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, AJRetryDecision) {
    AJRetryDecisionDoNotRetry = 0,
    AJRetryDecisionRetryAfterDelay,
};

@interface AJRetryContext : NSObject

@property (nonatomic, strong, readonly) AJHTTPRequest *request;
@property (nonatomic, strong, readonly, nullable) AJHTTPResponse *response;
@property (nonatomic, strong, readonly, nullable) NSError *error;
@property (nonatomic, assign, readonly) NSUInteger retryCount;

- (instancetype)initWithRequest:(AJHTTPRequest *)request
                        response:(nullable AJHTTPResponse *)response
                           error:(nullable NSError *)error
                      retryCount:(NSUInteger)retryCount NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

@protocol AJRetryPolicy <NSObject>

- (AJRetryDecision)decisionForContext:(AJRetryContext *)context
                                delay:(NSTimeInterval * _Nonnull)delay;

@end

@interface AJDefaultRetryPolicy : NSObject <AJRetryPolicy>

@property (nonatomic, assign, readonly) NSUInteger maximumRetryCount;
@property (nonatomic, assign, readonly) NSTimeInterval baseDelay;
@property (nonatomic, assign, readonly) NSTimeInterval maximumDelay;
@property (nonatomic, assign, readonly) BOOL usesJitter;

- (instancetype)initWithMaximumRetryCount:(NSUInteger)maximumRetryCount
                                baseDelay:(NSTimeInterval)baseDelay
                             maximumDelay:(NSTimeInterval)maximumDelay
                               usesJitter:(BOOL)usesJitter NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
