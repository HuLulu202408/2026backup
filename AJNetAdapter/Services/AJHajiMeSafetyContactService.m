#import "AJHajiMeSafetyContactService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeSafetyContactSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeSafetyContactJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

@interface AJHajiMeSafetyContactService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeSafetyContactService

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

- (AJNetworkTask *)fetchEmergencyContactsWithCompletion:(AJHajiMeServiceCompletion)completion {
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
                                           completion:(AJHajiMeServiceCompletion)completion {
    NSString *path = [NSString stringWithFormat:@"player/userEmergencyContact/detail/%@", emergencyContactID];
    return [self.support performPath:path
                               method:AJHTTPMethodPOST
                           parameters:nil
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeSafetyContactJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyContactSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)updateEmergencyContactWithID:(NSString *)emergencyContactID
                                          phone:(NSString *)phone
                                           name:(NSString *)name
                                     completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/update"
                               method:AJHTTPMethodPOST
                           parameters:@{
                               @"emergencyContactId": emergencyContactID,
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
                                      completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/del"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"emergencyContactId": emergencyContactID }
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
                                       completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userEmergencyContact/add"
                               method:AJHTTPMethodPOST
                           parameters:@{
                               @"userId": userID,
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
