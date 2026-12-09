#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// System and city configuration endpoints backed by source-confirmed JR and legacy contracts.
@interface AJHajiMeConfigurationService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-H02: GET /player/sysConfig/city with no query parameters.
- (nullable AJNetworkTask *)fetchCityListWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S01: GET /player/sysConfig/playWithProject with form headers.
- (nullable AJNetworkTask *)fetchPlayWithProjectsWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S02: GET /player/sysConfig/city with form headers. This is distinct from LEG-H02's header contract.
- (nullable AJNetworkTask *)fetchSystemCityListWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S03: GET /player/sysConfig/activityInfo with form headers.
- (nullable AJNetworkTask *)fetchActivityInfoWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S04: GET /player/sysConfig/sysInfo with form headers.
- (nullable AJNetworkTask *)fetchSystemInfoWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S05: GET /player/sysConfig/sysImWarning with form headers.
- (nullable AJNetworkTask *)fetchSystemIMWarningWordsWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S06: GET /player/sysConfig/sysImKeyWarnWords with form headers.
- (nullable AJNetworkTask *)fetchSystemIMKeyWarningWordsWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S07: GET /player/sysConfig/sysImDisable with form headers.
- (nullable AJNetworkTask *)fetchSystemIMDisabledWordsWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S08: GET /player/appInfo with form headers. The source reads the returned version value.
- (nullable AJNetworkTask *)fetchAppVersionWithCompletion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
