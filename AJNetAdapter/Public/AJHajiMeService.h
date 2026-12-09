#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

#import "AJHajiMeBusinessResponse.h"
#import "AJHajiMeRequestFactory.h"
#import "AJHajiMeResponseValidator.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJHajiMeServiceCompletion)(AJHajiMeBusinessResponse * _Nullable response,
                                          NSError * _Nullable error);

/// Core-facing request seam used by business services and deterministic tests.
@protocol AJHajiMeRequestPerforming <NSObject>
- (AJNetworkTask *)performRequest:(AJHTTPRequest *)request
               responseSerializer:(nullable id<AJResponseSerializing>)responseSerializer
                        completion:(AJNetworkCompletion)completion;
@end

@interface AJNetworkClient (AJHajiMeRequestPerforming) <AJHajiMeRequestPerforming>
@end

NS_ASSUME_NONNULL_END
