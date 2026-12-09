#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Diagnostic log requests. Log policy and redaction remain outside the Adapter.
@interface AJHajiMeDiagnosticsService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-X01: POST /player/sysLog/save with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)saveDiagnosticLogWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                  completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
