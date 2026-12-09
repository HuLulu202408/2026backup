#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// Diagnostic log requests. Log policy and redaction remain outside the Adapter.
@interface AJNetDiagnosticsService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-X01: POST /player/sysLog/save with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)saveDiagnosticLogWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                  completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
