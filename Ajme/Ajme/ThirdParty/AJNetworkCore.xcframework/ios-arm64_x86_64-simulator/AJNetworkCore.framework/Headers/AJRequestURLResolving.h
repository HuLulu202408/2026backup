#import <Foundation/Foundation.h>

@class AJHTTPRequest;

NS_ASSUME_NONNULL_BEGIN

@protocol AJRequestURLResolving <NSObject>

- (nullable NSURL *)resolveURLForRequest:(AJHTTPRequest *)request
                                   error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
