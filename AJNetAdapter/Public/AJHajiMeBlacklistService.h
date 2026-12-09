#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Blacklist requests backed by the source-confirmed JR contracts.
@interface AJHajiMeBlacklistService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-B01: POST /player/userBlacklist/add with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)addBlacklistWithParameters:(NSDictionary<NSString *, id> *)parameters
                                            completion:(AJHajiMeServiceCompletion)completion;

/// JR-B02: POST /player/userBlacklist/list with a JSON String playwithId.
- (nullable AJNetworkTask *)fetchBlacklistWithPlayWithID:(NSString *)playWithID
                                              completion:(AJHajiMeServiceCompletion)completion;

/// JR-B03: GET /player/userBlacklist/detail with a form query String ID.
- (nullable AJNetworkTask *)fetchBlacklistDetailWithID:(NSString *)blacklistID
                                            completion:(AJHajiMeServiceCompletion)completion;

/// JR-B04: POST /player/userBlacklist/del/{blacklistId} with a form request.
- (nullable AJNetworkTask *)deleteBlacklistWithID:(NSString *)blacklistID
                                        completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
