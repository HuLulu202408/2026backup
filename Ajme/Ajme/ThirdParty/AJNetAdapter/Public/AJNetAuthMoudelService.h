#import <Foundation/Foundation.h>

#import "AJAPIService.h"
#import "AJNetAuthenticationProvider.h"

NS_ASSUME_NONNULL_BEGIN

/// Authentication and token endpoints with source-confirmed request encodings.
@interface AJNetAuthMoudelService : NSObject <AJHajiMeTokenRefreshing>

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-U01: POST /player/login/sendSmsCode with URL query parameters.
- (nullable AJNetworkTask *)sendLoginCodeForMobile:(NSString *)mobile
                                         completion:(AJAPIServiceCompletion)completion;

/// LEG-U02: POST /player/login with a JSON object assembled by the business layer.
- (nullable AJNetworkTask *)loginWithParameters:(NSDictionary<NSString *, id> *)parameters
                                      completion:(AJAPIServiceCompletion)completion;

/// LEG-U06: POST /player/refreshToken with a JSON deviceFingerprint.
- (nullable AJNetworkTask *)refreshAccessTokenWithDeviceFingerprint:(NSString *)deviceFingerprint
                                                           completion:(AJAPIServiceCompletion)completion;

/// JR-U03: GET /player/user/checkLogout.
- (nullable AJNetworkTask *)checkLogoutEligibilityWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-U04: POST /player/user/logout/sendSmsCode with form parameters.
- (nullable AJNetworkTask *)sendLogoutCodeForMobile:(NSString *)mobile
                                           completion:(AJAPIServiceCompletion)completion;

/// JR-U05: POST /player/user/logout with a form verification code.
- (nullable AJNetworkTask *)logoutAccountWithVerificationCode:(NSString *)verificationCode
                                                     completion:(AJAPIServiceCompletion)completion;

/// JR-U06: POST /player/user/bindOpenId with the source-confirmed empty JSON object.
- (nullable AJNetworkTask *)bindOpenIDWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-U12: GET /player/loginOut with form headers.
- (nullable AJNetworkTask *)logoutCurrentSessionWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-A01: GET /player/user/getRealNameAuthInfo with no parameters.
- (nullable AJNetworkTask *)fetchRealNameAuthInfoWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-A02: GET /player/ks/face/h5/liveness with an NSInteger and two String query values.
- (nullable AJNetworkTask *)fetchFaceH5LivenessWithComparisonType:(NSInteger)comparisonType
                                                         idCardName:(NSString *)idCardName
                                                       idCardNumber:(NSString *)idCardNumber
                                                        completion:(AJAPIServiceCompletion)completion;

/// LEG-A03: POST /player/ks/face/sdk/verify with no parameters and a String result.
- (nullable AJNetworkTask *)requestFaceSDKVerifyTokenWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-A04: POST /2ec3a810-e759-428c-8df9-12619364e590 with a String JSON value and a Bool result.
- (nullable AJNetworkTask *)submitFaceSDKLivenessResultWithBizToken:(NSString *)bizToken
                                                           completion:(AJAPIServiceCompletion)completion;

/// LEG-A05: POST /player/ks/face/sdk/verify with four String JSON values and a Bool result.
- (nullable AJNetworkTask *)verifyFaceSDKWithBizToken:(NSString *)bizToken
                                            idCardName:(NSString *)idCardName
                                          idCardNumber:(NSString *)idCardNumber
                                              verifyID:(NSString *)verifyID
                                            completion:(AJAPIServiceCompletion)completion;

/// Core authentication-provider bridge. Reads source-confirmed `token` and `refreshToken` values from data.
- (void)refreshWithDeviceFingerprint:(NSString *)deviceFingerprint
                          completion:(AJHajiMeTokenRefreshCompletion)completion;
- (void)refreshWithAccessToken:(nullable NSString *)accessToken
                    refreshToken:(nullable NSString *)refreshToken
              deviceFingerprint:(NSString *)deviceFingerprint
                       completion:(AJNetTokenSnapshotRefreshCompletion)completion;

@end

NS_ASSUME_NONNULL_END
