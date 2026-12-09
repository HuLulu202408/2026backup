#import "AJNetBlacklistMoudelService.h"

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

@interface AJNetBlacklistMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetBlacklistMoudelService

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

- (AJNetworkTask *)addBlacklistWithParameters:(NSDictionary<NSString *,id> *)parameters
                                    completion:(AJAPIServiceCompletion)completion {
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
                                      completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userBlacklist/list"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"playwithId": @(playWithID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeBlacklistJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeBlacklistSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchBlacklistDetailWithID:(NSString *)blacklistID
                                    completion:(AJAPIServiceCompletion)completion {
    NSString *path = [NSString stringWithFormat:@"player/userBlacklist/detail/%@", blacklistID];
    return [self.support performPath:path
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeBlacklistFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeBlacklistSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)deleteBlacklistWithID:(NSString *)blacklistID
                                completion:(AJAPIServiceCompletion)completion {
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
