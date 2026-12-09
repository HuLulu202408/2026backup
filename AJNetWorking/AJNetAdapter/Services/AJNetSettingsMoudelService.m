#import "AJNetSettingsMoudelService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeConfigurationSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

@interface AJNetSettingsMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetSettingsMoudelService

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

- (AJNetworkTask *)fetchCityListWithCompletion:(AJAPIServiceCompletion)completion {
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

- (AJNetworkTask *)performJRGetPath:(NSString *)path
          authenticationRequirement:(AJRequestAuthenticationRequirement)authenticationRequirement
                         completion:(AJAPIServiceCompletion)completion {
    
    return [self.support performPath:path
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:authenticationRequirement
                        successCodes:AJHajiMeConfigurationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchPlayWithProjectsWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/playWithProject" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchSystemCityListWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/city" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchActivityInfoWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/activityInfo" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchSystemInfoWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysInfo" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchSystemIMWarningWordsWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysImWarning" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchSystemIMKeyWarningWordsWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysImKeyWarnWords" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchSystemIMDisabledWordsWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/sysConfig/sysImDisable" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

- (AJNetworkTask *)fetchAppVersionWithCompletion:(AJAPIServiceCompletion)completion {
    return [self performJRGetPath:@"player/appInfo" authenticationRequirement:AJRequestAuthenticationRequirementOptional completion:completion];
}

@end
