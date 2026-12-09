#import "AJNetAuthMoudelService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeAuthenticationSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeAuthenticationJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

@interface AJNetAuthMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetAuthMoudelService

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

- (AJNetworkTask *)sendLoginCodeForMobile:(NSString *)mobile
                                completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/login/sendSmsCode"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"mobile": mobile }
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementNone
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)loginWithParameters:(NSDictionary<NSString *,id> *)parameters
                             completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/login"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementNone
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)refreshAccessTokenWithDeviceFingerprint:(NSString *)deviceFingerprint
                                                  completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/refreshToken"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"deviceFingerprint": deviceFingerprint }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementNone
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)checkLogoutEligibilityWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/checkLogout"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)sendLogoutCodeForMobile:(NSString *)mobile
                                  completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/logout/sendSmsCode"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"mobile": mobile }
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)logoutAccountWithVerificationCode:(NSString *)verificationCode
                                             completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/logout"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"verifyCode": verificationCode }
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)bindOpenIDWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/bindOpenId"
                               method:AJHTTPMethodPOST
                           parameters:@{}
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)logoutCurrentSessionWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/loginOut"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)fetchRealNameAuthInfoWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/getRealNameAuthInfo"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeAuthenticationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchFaceH5LivenessWithComparisonType:(NSInteger)comparisonType
                                               idCardName:(NSString *)idCardName
                                             idCardNumber:(NSString *)idCardNumber
                                              completion:(AJAPIServiceCompletion)completion {
    NSString *trimmedName = [idCardName stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    return [self.support performPath:@"player/ks/face/h5/liveness"
                               method:AJHTTPMethodGET
                           parameters:@{ @"comparisonType": @(comparisonType),
                                         @"idcardName": trimmedName,
                                         @"idcardNumber": idCardNumber }
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeAuthenticationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)requestFaceSDKVerifyTokenWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"/player/ks/face/sdk/verify"
                               method:AJHTTPMethodPOST
                           parameters:nil
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeAuthenticationJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeAuthenticationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)submitFaceSDKLivenessResultWithBizToken:(NSString *)bizToken
                                                 completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"2ec3a810-e759-428c-8df9-12619364e590"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"biz_token": bizToken }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeAuthenticationJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeAuthenticationSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)verifyFaceSDKWithBizToken:(NSString *)bizToken
                                  idCardName:(NSString *)idCardName
                                idCardNumber:(NSString *)idCardNumber
                                    verifyID:(NSString *)verifyID
                                  completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/ks/face/sdk/verify"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"biz_token": bizToken,
                                         @"idcard_name": idCardName,
                                         @"idcard_number": idCardNumber,
                                         @"verify_id": verifyID }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeAuthenticationJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeAuthenticationSuccessCodes()
                           completion:completion];
}

- (void)refreshWithDeviceFingerprint:(NSString *)deviceFingerprint
                          completion:(AJHajiMeTokenRefreshCompletion)completion {
    [self refreshAccessTokenWithDeviceFingerprint:deviceFingerprint completion:^(AJAPIBusinessResponse *response, NSError *error) {
        if (error) {
            if (completion) completion(nil, nil, error);
            return;
        }
        if (![response.data isKindOfClass:NSDictionary.class]) {
            NSError *mappingError = [NSError errorWithDomain:AJHajiMeAuthenticationErrorDomain
                                                         code:1
                                                     userInfo:@{NSLocalizedDescriptionKey: @"The token refresh response data is not a dictionary."}];
            if (completion) completion(nil, nil, mappingError);
            return;
        }
        NSDictionary *data = response.data;
        NSString *accessToken = [data[@"token"] isKindOfClass:NSString.class] ? data[@"token"] : nil;
        NSString *refreshToken = [data[@"refreshToken"] isKindOfClass:NSString.class] ? data[@"refreshToken"] : nil;
        if (accessToken.length == 0) {
            NSError *mappingError = [NSError errorWithDomain:AJHajiMeAuthenticationErrorDomain
                                                         code:1
                                                     userInfo:@{NSLocalizedDescriptionKey: @"The token refresh response did not contain token."}];
            if (completion) completion(nil, refreshToken, mappingError);
            return;
        }
        if (completion) completion(accessToken, refreshToken, nil);
    }];
}

- (void)refreshWithAccessToken:(NSString *)accessToken
                    refreshToken:(NSString *)refreshToken
              deviceFingerprint:(NSString *)deviceFingerprint
                       completion:(AJNetTokenSnapshotRefreshCompletion)completion {
    NSDictionary *headers = refreshToken.length > 0
        ? @{ @"Content-Type": @"application/json", @"X-Refresh-Token": refreshToken }
        : @{ @"Content-Type": @"application/json" };
    [self.support performPath:@"player/refreshToken"
                       method:AJHTTPMethodPOST
                   parameters:@{ @"deviceFingerprint": deviceFingerprint ?: @"" }
                     encoding:AJRequestEncodingJSON
                      headers:headers
                 multipartParts:nil
     authenticationRequirement:AJRequestAuthenticationRequirementNone
                  successCodes:[NSSet setWithObject:@200]
                     completion:^(AJAPIBusinessResponse *response, NSError *error) {
        if (error) {
            if (completion) completion(nil, nil, error);
            return;
        }
        NSDictionary *data = [response.data isKindOfClass:NSDictionary.class] ? response.data : nil;
        NSString *newAccessToken = [data[@"token"] isKindOfClass:NSString.class] ? data[@"token"] : nil;
        NSString *newRefreshToken = [data[@"refreshToken"] isKindOfClass:NSString.class] ? data[@"refreshToken"] : nil;
        if (newAccessToken.length == 0) {
            NSError *mappingError = [NSError errorWithDomain:AJHajiMeAuthenticationErrorDomain
                                                         code:1
                                                     userInfo:@{NSLocalizedDescriptionKey: @"The token refresh response did not contain token."}];
            if (completion) completion(nil, newRefreshToken, mappingError);
            return;
        }
        if (completion) completion(newAccessToken, newRefreshToken, nil);
    }];
}

@end
