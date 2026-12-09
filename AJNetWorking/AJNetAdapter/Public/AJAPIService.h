#import <Foundation/Foundation.h>
#import <AJNetworkCore/AJNetworkCore.h>

#import "AJAPIBusinessResponse.h"
#import "AJAPIRequestFactory.h"
#import "AJAPIResponseValidator.h"

NS_ASSUME_NONNULL_BEGIN

typedef void (^AJAPIServiceCompletion)(AJAPIBusinessResponse * _Nullable response,
                                          NSError * _Nullable error);

/// Core-facing request seam used by business services and deterministic tests.
@protocol AJAPIRequestPerforming <NSObject>

- (AJNetworkTask *)performRequest:(AJHTTPRequest *)request
               responseSerializer:(nullable id<AJResponseSerializing>)responseSerializer
                        completion:(AJNetworkCompletion)completion;
@end


@interface AJNetworkClient () <AJAPIRequestPerforming>

@end

NS_ASSUME_NONNULL_END
