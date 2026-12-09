#import <Foundation/Foundation.h>

@class AJHTTPRequest;
@class AJHTTPResponse;

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJRequestAdaptationCompletion)(NSURLRequest * _Nullable request,
                                              NSError * _Nullable error);
typedef void (^AJResponseProcessingCompletion)(AJHTTPResponse * _Nullable response,
                                               NSError * _Nullable error);

@protocol AJNetworkInterceptor <NSObject>

- (void)adaptURLRequest:(NSURLRequest *)request
      requestDescriptor:(AJHTTPRequest *)requestDescriptor
             completion:(AJRequestAdaptationCompletion)completion;

- (void)processResponse:(AJHTTPResponse *)response
     requestDescriptor:(AJHTTPRequest *)requestDescriptor
             completion:(AJResponseProcessingCompletion)completion;

- (void)networkRequestDidFinish:(AJHTTPRequest *)requestDescriptor
                       response:(nullable AJHTTPResponse *)response
                          error:(nullable NSError *)error;

@end

NS_ASSUME_NONNULL_END
