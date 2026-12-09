#import "AJNetDiagnosticsService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeDiagnosticsSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

@interface AJNetDiagnosticsService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetDiagnosticsService

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator {
    self = [super init];
    if (self) {
        _support = [[AJHajiMeServiceSupport alloc] initWithRequestPerformer:requestPerformer
                                                               requestFactory:requestFactory
                                                           responseValidator:responseValidator];
    }
    return self;
}

- (AJNetworkTask *)saveDiagnosticLogWithParameters:(NSDictionary<NSString *,id> *)parameters
                                          completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/sysLog/save"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeDiagnosticsSuccessCodes()
                           completion:completion];
}

@end
