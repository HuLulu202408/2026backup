#import "AJHajiMeConfigurationService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeConfigurationSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

@interface AJHajiMeConfigurationService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeConfigurationService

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

- (AJNetworkTask *)fetchCityListWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/sysConfig/city"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeConfigurationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)performJRGetPath:(NSString *)path completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:path
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeConfigurationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchPlayWithProjectsWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/playWithProject" completion:completion];
}

- (AJNetworkTask *)fetchSystemCityListWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/city" completion:completion];
}

- (AJNetworkTask *)fetchActivityInfoWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/activityInfo" completion:completion];
}

- (AJNetworkTask *)fetchSystemInfoWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysInfo" completion:completion];
}

- (AJNetworkTask *)fetchSystemIMWarningWordsWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysImWarning" completion:completion];
}

- (AJNetworkTask *)fetchSystemIMKeyWarningWordsWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysImKeyWarnWords" completion:completion];
}

- (AJNetworkTask *)fetchSystemIMDisabledWordsWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysImDisable" completion:completion];
}

- (AJNetworkTask *)fetchAppVersionWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self performJRGetPath:@"player/appInfo" completion:completion];
}

@end
