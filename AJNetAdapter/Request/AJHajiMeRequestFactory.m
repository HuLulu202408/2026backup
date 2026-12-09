#import "AJHajiMeRequestFactory.h"
#import "AJHajiMeModelMapper.h"

static NSString * const AJHajiMeRequestFactoryErrorDomain = @"com.ajnetworking.hajime.request";

static NSError *AJHajiMeRequestError(NSString *description) {
    return [NSError errorWithDomain:AJHajiMeRequestFactoryErrorDomain code:1 userInfo:@{NSLocalizedDescriptionKey: description}];
}

@implementation AJHajiMeRequestFactory

- (AJHTTPRequest *)requestWithPath:(NSString *)path
                             method:(AJHTTPMethod)method
                         parameters:(NSDictionary<NSString *,id> *)parameters
                           encoding:(AJRequestEncoding)encoding
                            headers:(NSDictionary<NSString *,NSString *> *)headers
            authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                              error:(NSError **)error {
    return [self requestWithPath:path
                           method:method
                       parameters:parameters
                         encoding:encoding
                          headers:headers
                   multipartParts:nil
          authenticationRequirement:authenticationRequirement
                            error:error];
}

- (AJHTTPRequest *)requestWithPath:(NSString *)path
                             method:(AJHTTPMethod)method
                         parameters:(NSDictionary<NSString *,id> *)parameters
                           encoding:(AJRequestEncoding)encoding
                            headers:(NSDictionary<NSString *,NSString *> *)headers
                     multipartParts:(NSArray<AJMultipartPart *> *)multipartParts
            authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                              error:(NSError **)error {
    
    if (path.length == 0) {
        if (error) *error = AJHajiMeRequestError(@"A request path is required.");
        return nil;
    }
    if (method < AJHTTPMethodGET || method > AJHTTPMethodDELETE) {
        if (error) *error = AJHajiMeRequestError(@"The HTTP method is invalid.");
        return nil;
    }
    NSError *mappingError = nil;
    if (![AJHajiMeModelMapper validateFoundationValue:parameters ?: @{} allowNull:YES error:&mappingError]) {
        if (error) *error = mappingError;
        return nil;
    }
    if (encoding != AJRequestEncodingMultipart && multipartParts.count > 0) {
        if (error) *error = AJHajiMeRequestError(@"Multipart parts require multipart encoding.");
        return nil;
    }
    for (id value in multipartParts ?: @[]) {
        if (![value isKindOfClass:AJMultipartPart.class]) {
            if (error) *error = AJHajiMeRequestError(@"Multipart parts must be AJMultipartPart values.");
            return nil;
        }
        AJMultipartPart *part = value;
        if (part.name.length == 0 || (!part.data && !part.fileURL) || (part.data && part.fileURL)) {
            if (error) *error = AJHajiMeRequestError(@"Each multipart part must have a name and exactly one data source.");
            return nil;
        }
        if (part.fileURL && ![[NSFileManager defaultManager] fileExistsAtPath:part.fileURL.path]) {
            if (error) *error = AJHajiMeRequestError(@"The multipart file does not exist.");
            return nil;
        }
    }
    return [[AJHTTPRequest alloc] initWithURL:nil
                                         path:path
                                       method:method
                                   parameters:parameters ?: @{}
                                      headers:headers ?: @{}
                                     encoding:encoding
                                    bodyData:nil
                                 bodyFileURL:nil
                              multipartParts:multipartParts
                             timeoutInterval:0
                                cachePolicy:NSURLRequestUseProtocolCachePolicy
                       responseStorageMode:AJResponseStorageModeMemory
                    downloadDestinationURL:nil
                                     priority:AJRequestPriorityDefault
                                   retryMode:AJRequestRetryModeDefault
                  authenticationRequirement:authenticationRequirement
                    authenticationReplayLimit:0
                              idempotencyKey:nil
                        correlationIdentifier:nil];
}

@end
