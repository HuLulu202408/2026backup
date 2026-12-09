#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// Blacklist requests backed by the source-confirmed JR contracts.
@interface AJNetBlacklistMoudelService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-B01: POST /player/userBlacklist/add with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)addBlacklistWithParameters:(NSDictionary<NSString *, id> *)parameters
                                            completion:(AJAPIServiceCompletion)completion;

/// JR-B02: POST /player/userBlacklist/list with a JSON String playwithId.
- (nullable AJNetworkTask *)fetchBlacklistWithPlayWithID:(NSString *)playWithID
                                              completion:(AJAPIServiceCompletion)completion;

/// JR-B03: GET /player/userBlacklist/detail/{blacklistId} with a path ID.
- (nullable AJNetworkTask *)fetchBlacklistDetailWithID:(NSString *)blacklistID
                                            completion:(AJAPIServiceCompletion)completion;

/// JR-B04: POST /player/userBlacklist/del/{blacklistId} with a form request.
- (nullable AJNetworkTask *)deleteBlacklistWithID:(NSString *)blacklistID
                                        completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
