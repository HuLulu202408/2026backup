#import "AJNetHeaderInterceptor.h"
#import "AJAPIHostResolver.h"

@interface AJNetHeaderInterceptor ()
@property (nonatomic, strong) AJAPIHostResolver *hostResolver;
@end

@implementation AJNetHeaderInterceptor

- (instancetype)initWithHostResolver:(AJAPIHostResolver *)hostResolver {
    self = [super init];
    if (self) _hostResolver = hostResolver;
    return self;
}

- (void)adaptURLRequest:(NSURLRequest *)request
      requestDescriptor:(AJHTTPRequest *)requestDescriptor
             completion:(AJRequestAdaptationCompletion)completion {
    NSMutableURLRequest *adapted = [request mutableCopy];
    NSString *host = request.URL.host.lowercaseString;
    BOOL firstParty = [host isEqualToString:self.hostResolver.baseURL.host.lowercaseString];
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
