#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// System and city configuration endpoints backed by source-confirmed JR and legacy contracts.
@interface AJNetSettingsMoudelService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-H02: GET /player/sysConfig/city with no query parameters.
- (nullable AJNetworkTask *)fetchCityListWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S01: GET /player/sysConfig/playWithProject with form headers.
- (nullable AJNetworkTask *)fetchPlayWithProjectsWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S02: GET /player/sysConfig/city with form headers. This is distinct from LEG-H02's header contract.
- (nullable AJNetworkTask *)fetchSystemCityListWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S03: GET /player/sysConfig/activityInfo with form headers.
- (nullable AJNetworkTask *)fetchActivityInfoWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S04: GET /player/sysConfig/sysInfo with form headers.
- (nullable AJNetworkTask *)fetchSystemInfoWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S05: GET /player/sysConfig/sysImWarning with form headers.
- (nullable AJNetworkTask *)fetchSystemIMWarningWordsWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S06: GET /player/sysConfig/sysImKeyWarnWords with form headers.
- (nullable AJNetworkTask *)fetchSystemIMKeyWarningWordsWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S07: GET /player/sysConfig/sysImDisable with form headers.
- (nullable AJNetworkTask *)fetchSystemIMDisabledWordsWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S08: GET /player/appInfo with form headers. The source reads the returned version value.
- (nullable AJNetworkTask *)fetchAppVersionWithCompletion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
