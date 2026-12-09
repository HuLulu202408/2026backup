#import <Foundation/Foundation.h>

@class AJHTTPRequest;
@protocol AJRequestURLResolving;

NS_ASSUME_NONNULL_BEGIN

@interface AJURLRequestFactory : NSObject

- (instancetype)initWithURLResolver:(nullable id<AJRequestURLResolving>)URLResolver
                     defaultHeaders:(nullable NSDictionary<NSString *, NSString *> *)defaultHeaders
                 defaultTimeoutInterval:(NSTimeInterval)defaultTimeoutInterval;

- (nullable NSURLRequest *)URLRequestForRequest:(AJHTTPRequest *)request
                                           error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
