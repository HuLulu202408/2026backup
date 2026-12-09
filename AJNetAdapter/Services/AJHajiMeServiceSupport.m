#import "AJHajiMeServiceSupport.h"

@interface AJHajiMeServiceSupport ()
@property (nonatomic, strong) id<AJHajiMeRequestPerforming> requestPerformer;
@property (nonatomic, strong) AJHajiMeRequestFactory *requestFactory;
@property (nonatomic, strong) AJHajiMeResponseValidator *responseValidator;
@property (nonatomic, strong) AJDefaultResponseSerializer *JSONSerializer;
@end

@implementation AJHajiMeServiceSupport

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator {
    self = [super init];
    if (self) {
        _requestPerformer = requestPerformer;
        _requestFactory = requestFactory;
        _responseValidator = responseValidator;
        _JSONSerializer = [[AJDefaultResponseSerializer alloc] initWithType:AJResponseSerializationTypeJSON
                                                          allowsEmptyResponse:NO];
    }
    return self;
}

- (AJNetworkTask *)performPath:(NSString *)path
                         method:(AJHTTPMethod)method
                     parameters:(NSDictionary<NSString *,id> *)parameters
                       encoding:(AJRequestEncoding)encoding
                        headers:(NSDictionary<NSString *,NSString *> *)headers
                  multipartParts:(NSArray<AJMultipartPart *> *)multipartParts
     authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                  successCodes:(NSSet<NSNumber *> *)successCodes
                     completion:(AJHajiMeServiceCompletion)completion {
    NSError *requestError = nil;
    AJHTTPRequest *request = [self.requestFactory requestWithPath:path
                                                               method:method
                                                           parameters:parameters
                                                             encoding:encoding
                                                              headers:headers
                                                         multipartParts:multipartParts
                                              authenticationRequirement:authenticationRequirement
                                                                error:&requestError];
    if (!request) {
        if (completion) completion(nil, requestError);
        return nil;
    }

    return [self.requestPerformer performRequest:request
                               responseSerializer:self.JSONSerializer
                                        completion:^(AJHTTPResponse *response, id value, NSError *error) {
        if (error) {
            if (completion) completion(nil, error);
            return;
        }
        if (!response) {
            NSError *missingResponseError = [NSError errorWithDomain:AJHajiMeBusinessErrorDomain
                                                                  code:AJHajiMeBusinessErrorCodeInvalidHTTPStatus
                                                              userInfo:@{NSLocalizedDescriptionKey: @"The Core request returned no response."}];
            if (completion) completion(nil, missingResponseError);
            return;
        }
        AJHajiMeBusinessResponse *businessResponse = nil;
        NSError *validationError = nil;
        BOOL valid = [self.responseValidator validateValue:value
                                             HTTPResponse:response
                                              successCodes:successCodes
                                                  response:&businessResponse
                                                     error:&validationError];
        if (!valid) {
            if (completion) completion(businessResponse, validationError);
            return;
        }
        if (completion) completion(businessResponse, nil);
    }];
}

@end
