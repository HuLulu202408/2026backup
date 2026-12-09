#import "AJAPIURLResolver.h"
#import "AJAPIHostResolver.h"

static NSString * const AJHajiMeURLResolverErrorDomain = @"com.ajnetworking.hajime.url";

static NSError *AJHajiMeURLResolverError(NSString *description) {
    return [NSError errorWithDomain:AJHajiMeURLResolverErrorDomain
                                code:1
                            userInfo:@{NSLocalizedDescriptionKey: description}];
}

@interface AJAPIURLResolver ()
@property (nonatomic, strong, readwrite) AJAPIHostResolver *hostResolver;
@end

@implementation AJAPIURLResolver

- (instancetype)initWithHostResolver:(AJAPIHostResolver *)hostResolver {
    self = [super init];
    if (self) _hostResolver = hostResolver;
    return self;
}

- (NSURL *)resolveURLForRequest:(AJHTTPRequest *)request error:(NSError **)error {
    if (!request) {
        if (error) *error = AJHajiMeURLResolverError(@"A request is required.");
        return nil;
    }

    NSURL *explicitURL = request.URL;
    if (!explicitURL && request.path.length > 0) {
        NSURLComponents *pathComponents = [NSURLComponents componentsWithString:request.path];
        if (pathComponents.scheme.length > 0) {
            explicitURL = pathComponents.URL;
        }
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
    NSString *relativePath = relativeComponents.percentEncodedPath.length > 0
        ? relativeComponents.percentEncodedPath
        : relativeComponents.path;
    if (relativePath.length == 0) {
        if (error) *error = AJHajiMeURLResolverError(@"A request path is required.");
        return nil;
    }

    while ([relativePath hasPrefix:@"/"]) {
        relativePath = [relativePath substringFromIndex:1];
    }
    if (relativePath.length == 0) {
        if (error) *error = AJHajiMeURLResolverError(@"A request path is required.");
        return nil;
    }

    NSURL *baseURL = self.hostResolver.baseURL;
    if (![self isSupportedURL:baseURL]) {
        if (error) *error = AJHajiMeURLResolverError(@"A valid HTTP or HTTPS base URL is required.");
        return nil;
    }

    NSURLComponents *components = [NSURLComponents componentsWithURL:baseURL resolvingAgainstBaseURL:NO];
    NSString *basePath = components.percentEncodedPath ?: @"";
    while ([basePath hasSuffix:@"/"] && basePath.length > 0) {
        basePath = [basePath substringToIndex:basePath.length - 1];
    }
    NSString *resolvedPath = basePath.length > 0
        ? [NSString stringWithFormat:@"%@/%@", basePath, relativePath]
        : [@"/" stringByAppendingString:relativePath];
    components.percentEncodedPath = resolvedPath;
    components.percentEncodedQuery = relativeComponents.percentEncodedQuery;
    components.percentEncodedFragment = relativeComponents.percentEncodedFragment;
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
