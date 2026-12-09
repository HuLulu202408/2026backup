#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// User profile, asset and avatar endpoints.
@interface AJNetUserMoudelService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-U03: GET /player/user/detail.
- (nullable AJNetworkTask *)fetchCurrentUserWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-U04: POST /player/user/updateNickName with URL query parameters.
- (nullable AJNetworkTask *)updateNickname:(NSString *)nickname
                                    userID:(NSString *)userID
                                completion:(AJAPIServiceCompletion)completion;

/// LEG-U05: Multipart POST /player/user/updateAvatar/{userId}; code 100003 uses the legacy playWith fallback.
- (nullable AJNetworkTask *)updateAvatarForUserID:(NSString *)userID
                                          filePath:(NSString *)filePath
                                        completion:(AJAPIServiceCompletion)completion;

/// LEG-U07: GET /player/user/assets.
- (nullable AJNetworkTask *)fetchUserAssetsWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-H01: GET /player/userAddress/findNearUser with three Double query values.
- (nullable AJNetworkTask *)fetchNearbyUsersWithCenterLongitude:(double)centerLongitude
                                                 centerLatitude:(double)centerLatitude
                                                   radiusMeters:(double)radiusMeters
                                                     completion:(AJAPIServiceCompletion)completion;

/// JR-U02: POST /player/user/updateBaseUserInfo with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)updateBaseUserInfoWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                     completion:(AJAPIServiceCompletion)completion;

/// JR-U07: POST /player/user/otherUserDetail with JSON String values.
- (nullable AJNetworkTask *)fetchOtherUserDetailForPlayerID:(NSString *)playerID
                                                  playWithID:(NSString *)playWithID
                                                  completion:(AJAPIServiceCompletion)completion;

/// JR-U08: POST /player/user/userLike with JSON String and Int values.
- (nullable AJNetworkTask *)updateUserLikeStatus:(NSInteger)status
                                         playerID:(NSString *)playerID
                                       playWithID:(NSString *)playWithID
                                       completion:(AJAPIServiceCompletion)completion;

/// JR-U09: POST /player/curated/selection/list with JSON String and CGFloat values.
- (nullable AJNetworkTask *)fetchCuratedUsersWithSex:(NSString *)sex
                                           longitude:(CGFloat)longitude
                                            latitude:(CGFloat)latitude
                                            sortType:(NSString *)sortType
                                          completion:(AJAPIServiceCompletion)completion;

/// JR-U10: POST /player/userAddress/updateUserAddress with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)updateUserAddressWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                    completion:(AJAPIServiceCompletion)completion;

/// JR-U11: POST /player/red/envelope/pay with JSON String and Int values.
- (nullable AJNetworkTask *)payRedEnvelopeWithType:(NSString *)redEnvelopeType
                                           payType:(NSInteger)payType
                                   transferAmount:(NSString *)transferAmount
                                           orderID:(NSString *)orderID
                                         completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
