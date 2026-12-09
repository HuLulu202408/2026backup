#import "AJHajiMeHeaderInterceptor.h"
#import "AJHajiMeHostResolver.h"

@interface AJHajiMeHeaderInterceptor ()
@property (nonatomic, strong) AJHajiMeHostResolver *hostResolver;
@end

@implementation AJHajiMeHeaderInterceptor

- (instancetype)initWithHostResolver:(AJHajiMeHostResolver *)hostResolver {
    self = [super init];
    if (self) _hostResolver = hostResolver;
    return self;
}

- (void)adaptURLRequest:(NSURLRequest *)request
      requestDescriptor:(AJHTTPRequest *)requestDescriptor
             completion:(AJRequestAdaptationCompletion)completion {
    NSMutableURLRequest *adapted = [request mutableCopy];
    NSString *host = request.URL.host.lowercaseString;
    BOOL firstParty = [host isEqualToString:self.hostResolver.customerBaseURL.host.lowercaseString] ||
                      [host isEqualToString:self.hostResolver.rootBaseURL.host.lowercaseString];
    if (firstParty && ![adapted valueForHTTPHeaderField:@"platform"]) {
        [adapted setValue:@"ios" forHTTPHeaderField:@"platform"];
    }
    if (completion) completion(adapted, nil);
}

- (void)processResponse:(AJHTTPResponse *)response
     requestDescriptor:(AJHTTPRequest *)requestDescriptor
             completion:(AJResponseProcessingCompletion)completion {
    if (completion) completion(response, nil);
}

- (void)networkRequestDidFinish:(AJHTTPRequest *)requestDescriptor
                       response:(AJHTTPResponse *)response
                          error:(NSError *)error {
}

@end
