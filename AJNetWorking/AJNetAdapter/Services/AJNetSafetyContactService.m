#import "AJNetSafetyContactService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeSafetyContactSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeSafetyContactJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

@interface AJNetSafetyContactService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetSafetyContactService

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

- (AJNetworkTask *)fetchEmergencyContactsWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/list"
                               method:AJHTTPMethodPOST
                           parameters:nil
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeSafetyContactJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyContactSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchEmergencyContactDetailWithID:(NSString *)emergencyContactID
                                           completion:(AJAPIServiceCompletion)completion {
    NSString *path = [NSString stringWithFormat:@"player/userEmergencyContact/detail/%@", emergencyContactID];
    return [self.support performPath:path
                               method:AJHTTPMethodPOST
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyContactSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)updateEmergencyContactWithID:(NSString *)emergencyContactID
                                          phone:(NSString *)phone
                                           name:(NSString *)name
                                     completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/update"
                               method:AJHTTPMethodPOST
                           parameters:@{
                               @"emergencyContactId": @(emergencyContactID.longLongValue),
                               @"phone": phone,
                               @"name": name
                           }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeSafetyContactJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyContactSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)deleteEmergencyContactWithID:(NSString *)emergencyContactID
                                      completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/del"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"emergencyContactId": @(emergencyContactID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeSafetyContactJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyContactSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)addEmergencyContactWithUserID:(NSString *)userID
                                            phone:(NSString *)phone
                                             name:(NSString *)name
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/add"
                               method:AJHTTPMethodPOST
                           parameters:@{
                               @"userId": @(userID.longLongValue),
                               @"phone": phone,
                               @"name": name
                           }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeSafetyContactJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyContactSuccessCodes()
                           completion:completion];
}

@end
