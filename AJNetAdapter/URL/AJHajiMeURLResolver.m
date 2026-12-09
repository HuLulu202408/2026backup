#import "AJHajiMeURLResolver.h"
#import "AJHajiMeHostResolver.h"

static NSString * const AJHajiMeURLResolverErrorDomain = @"com.ajnetworking.hajime.url";

static NSError *AJHajiMeURLResolverError(NSString *description) {
    return [NSError errorWithDomain:AJHajiMeURLResolverErrorDomain
                                code:1
                            userInfo:@{NSLocalizedDescriptionKey: description}];
}

@interface AJHajiMeURLResolver ()
@property (nonatomic, strong, readwrite) AJHajiMeHostResolver *hostResolver;
@end

@implementation AJHajiMeURLResolver

- (instancetype)initWithHostResolver:(AJHajiMeHostResolver *)hostResolver {
    self = [super init];
    if (self) _hostResolver = hostResolver;
    return self;
}

- (NSURL *)resolveURLForRequest:(AJHTTPRequest *)request error:(NSError **)error {
    NSURL *explicitURL = request.URL;
    if (!explicitURL && ([request.path hasPrefix:@"http://"] || [request.path hasPrefix:@"https://"])) {
        explicitURL = [NSURL URLWithString:request.path];
    }
    if (explicitURL) {
        if (![self isSupportedURL:explicitURL]) {
            if (error) *error = AJHajiMeURLResolverError(@"Only HTTP and HTTPS URLs are supported.");
            return nil;
        }
        return explicitURL;
    }
    NSString *path = request.path;
    if (path.length == 0) {
        if (error) *error = AJHajiMeURLResolverError(@"A request path or URL is required.");
        return nil;
    }
    NSURLComponents *relativeComponents = [NSURLComponents componentsWithString:path];
    NSString *relativeQuery = relativeComponents.percentEncodedQuery;
    NSString *relativeFragment = relativeComponents.percentEncodedFragment;
    path = relativeComponents.path.length > 0 ? relativeComponents.path : path;
    while ([path hasPrefix:@"/"]) path = [path substringFromIndex:1];
    
    NSURL *baseURL = [path hasPrefix:@"message/"] ? self.hostResolver.rootBaseURL : self.hostResolver.customerBaseURL;
    
    if (![path hasPrefix:@"player/"] && ![path hasPrefix:@"playWith/"] && ![path hasPrefix:@"message/"]) {
        path = [@"player/" stringByAppendingString:path];
    }
    NSURLComponents *components = [NSURLComponents componentsWithURL:baseURL resolvingAgainstBaseURL:NO];
    NSString *basePath = components.path ?: @"";
    if (![basePath hasSuffix:@"/"] && basePath.length > 0) basePath = [basePath stringByAppendingString:@"/"];
    NSString *resolvedPath = [basePath stringByAppendingString:path];
    if (![resolvedPath hasPrefix:@"/"]) resolvedPath = [@"/" stringByAppendingString:resolvedPath];
    components.path = resolvedPath;
    components.percentEncodedQuery = relativeQuery;
    components.percentEncodedFragment = relativeFragment;
    NSURL *resolved = components.URL;
    if (!resolved || ![self isSupportedURL:resolved]) {
        if (error) *error = AJHajiMeURLResolverError(@"The business URL could not be resolved.");
        return nil;
    }
    return resolved;
}

- (BOOL)isSupportedURL:(NSURL *)URL {
    return ([URL.scheme.lowercaseString isEqualToString:@"https"] || [URL.scheme.lowercaseString isEqualToString:@"http"]) && URL.host.length > 0;
}

@end
