#import "AJHajiMeUserService.h"

#import "AJHajiMeServiceSupport.h"

@interface AJHajiMeUserService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
- (nullable AJNetworkTask *)performAvatarUploadAtPath:(NSString *)path
                                                  part:(AJMultipartPart *)part
                                            completion:(AJHajiMeServiceCompletion)completion;
@end

@implementation AJHajiMeUserService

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

- (AJNetworkTask *)fetchCurrentUserWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/user/detail"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)updateNickname:(NSString *)nickname
                            userID:(NSString *)userID
                        completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/user/updateNickName"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"nickName": nickname, @"userId": userID }
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)fetchUserAssetsWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/user/assets"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)fetchNearbyUsersWithCenterLongitude:(double)centerLongitude
                                         centerLatitude:(double)centerLatitude
                                           radiusMeters:(double)radiusMeters
                                             completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userAddress/findNearUser"
                               method:AJHTTPMethodGET
                           parameters:@{ @"centerLng": @(centerLongitude),
                                         @"centerLat": @(centerLatitude),
                                         @"radiusMeters": @(radiusMeters) }
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)updateAvatarForUserID:(NSString *)userID
                                filePath:(NSString *)filePath
                              completion:(AJHajiMeServiceCompletion)completion {
    NSURL *fileURL = [NSURL fileURLWithPath:filePath];
    NSString *extension = fileURL.pathExtension;
    NSString *lowercaseExtension = extension.lowercaseString;
    NSString *MIMEType = [lowercaseExtension isEqualToString:@"png"] ? @"image/png" :
        ([lowercaseExtension isEqualToString:@"heic"] ? @"image/heic" : @"image/jpeg");
    NSString *filename = [NSString stringWithFormat:@"avatar.%@", extension.length ? extension : @"jpg"];
    AJMultipartPart *part = [AJMultipartPart filePartWithName:@"file"
                                                       fileURL:fileURL
                                                      filename:filename
                                                      MIMEType:MIMEType];

    return [self performAvatarUploadAtPath:[NSString stringWithFormat:@"player/user/updateAvatar/%@", userID]
                                      part:part
                                completion:^(AJHajiMeBusinessResponse *response, NSError *error) {
        if (response.businessCode.integerValue == 100003) {
            [self performAvatarUploadAtPath:[NSString stringWithFormat:@"playWith/user/updateAvatar/%@", userID]
                                        part:part
                                  completion:completion];
            return;
        }
        if (completion) completion(response, error);
    }];
}

- (AJNetworkTask *)performAvatarUploadAtPath:(NSString *)path
                                        part:(AJMultipartPart *)part
                                  completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:path
                               method:AJHTTPMethodPOST
                           parameters:nil
                             encoding:AJRequestEncodingMultipart
                              headers:nil
                       multipartParts:@[part]
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)updateBaseUserInfoWithParameters:(NSDictionary<NSString *,id> *)parameters
                                           completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/user/updateBaseUserInfo"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)fetchOtherUserDetailForPlayerID:(NSString *)playerID
                                          playWithID:(NSString *)playWithID
                                          completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/user/otherUserDetail"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"playerId": playerID, @"playWithId": playWithID }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)updateUserLikeStatus:(NSInteger)status
                                 playerID:(NSString *)playerID
                               playWithID:(NSString *)playWithID
                               completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/user/userLike"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"status": @(status), @"playerId": playerID, @"playWithId": playWithID }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)fetchCuratedUsersWithSex:(NSString *)sex
                                   longitude:(CGFloat)longitude
                                    latitude:(CGFloat)latitude
                                    sortType:(NSString *)sortType
                                  completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/curated/selection/list"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"sex": sex,
                                         @"longitude": @(longitude),
                                         @"latitude": @(latitude),
                                         @"sortType": sortType }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)updateUserAddressWithParameters:(NSDictionary<NSString *,id> *)parameters
                                            completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userAddress/updateUserAddress"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)payRedEnvelopeWithType:(NSString *)redEnvelopeType
                                   payType:(NSInteger)payType
                           transferAmount:(NSString *)transferAmount
                                   orderID:(NSString *)orderID
                                 completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/red/envelope/pay"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"redEnvelopeType": redEnvelopeType,
                                         @"payType": @(payType),
                                         @"transferAmount": transferAmount,
                                         @"orderId": orderID }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

@end
