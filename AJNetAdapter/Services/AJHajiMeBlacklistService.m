#import "AJHajiMeBlacklistService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeBlacklistSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeBlacklistJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

static NSDictionary<NSString *, NSString *> *AJHajiMeBlacklistFormHeaders(void) {
    return @{ @"Content-Type": @"application/x-www-form-urlencoded" };
}

@interface AJHajiMeBlacklistService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeBlacklistService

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

- (AJNetworkTask *)addBlacklistWithParameters:(NSDictionary<NSString *,id> *)parameters
                                    completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userBlacklist/add"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeBlacklistJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeBlacklistSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchBlacklistWithPlayWithID:(NSString *)playWithID
                                      completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userBlacklist/list"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"playwithId": playWithID }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeBlacklistJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeBlacklistSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchBlacklistDetailWithID:(NSString *)blacklistID
                                    completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userBlacklist/detail"
                               method:AJHTTPMethodGET
                           parameters:@{ @"blacklistId": blacklistID }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeBlacklistFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeBlacklistSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)deleteBlacklistWithID:(NSString *)blacklistID
                                completion:(AJHajiMeServiceCompletion)completion {
    NSString *path = [NSString stringWithFormat:@"player/userBlacklist/del/%@", blacklistID];
    return [self.support performPath:path
                               method:AJHTTPMethodPOST
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeBlacklistFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeBlacklistSuccessCodes()
                           completion:completion];
}

@end
