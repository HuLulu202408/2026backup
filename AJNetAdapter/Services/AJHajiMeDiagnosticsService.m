#import "AJHajiMeDiagnosticsService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeDiagnosticsSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

@interface AJHajiMeDiagnosticsService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeDiagnosticsService

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator {
    self = [super init];
    if (self) {
        _support = [[AJHajiMeServiceSupport alloc] initWithRequestPerformer:requestPerformer
                                                               requestFactory:requestFactory
                                                           responseValidator:responseValidator];
    }
    return self;
}

- (AJNetworkTask *)saveDiagnosticLogWithParameters:(NSDictionary<NSString *,id> *)parameters
                                          completion:(AJHajiMeServiceCompletion)completion {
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
