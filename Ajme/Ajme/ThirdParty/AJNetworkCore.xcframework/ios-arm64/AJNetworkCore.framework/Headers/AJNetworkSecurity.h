#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJTLSPolicyCompletion)(NSURLSessionAuthChallengeDisposition disposition,
                                      NSURLCredential * _Nullable credential);

@protocol AJNetworkSecurityPolicy <NSObject>

- (void)evaluateAuthenticationChallenge:(NSURLAuthenticationChallenge *)challenge
                               forTask:(nullable NSURLSessionTask *)task
                           completion:(AJTLSPolicyCompletion)completion;

@end

NS_ASSUME_NONNULL_END
