#import <Foundation/Foundation.h>

@class AJHTTPRequest;
@class AJHTTPResponse;

NS_ASSUME_NONNULL_BEGIN

@protocol AJNetworkCache <NSObject>

- (void)cachedResponseForRequest:(AJHTTPRequest *)request
                      completion:(void (^)(AJHTTPResponse * _Nullable response))completion;
- (void)storeResponse:(AJHTTPResponse *)response
          forRequest:(AJHTTPRequest *)request
          completion:(void (^)(NSError * _Nullable error))completion;
- (void)removeCachedResponseForRequest:(AJHTTPRequest *)request
                            completion:(void (^)(NSError * _Nullable error))completion;

@end

NS_ASSUME_NONNULL_END
