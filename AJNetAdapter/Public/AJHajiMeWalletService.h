#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Wallet summary and bill requests. Wallet models and presentation remain outside the Adapter.
@interface AJHajiMeWalletService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-W01: GET /player/walletAccount/detailSummary with no query parameters.
- (nullable AJNetworkTask *)fetchWalletSummaryWithCompletion:(AJHajiMeServiceCompletion)completion;

/// LEG-W02: GET /player/walletAccount/bills with a String month and optional positive Int type.
- (nullable AJNetworkTask *)fetchWalletBillsWithMonth:(NSString *)month
                                                 type:(nullable NSNumber *)type
                                           completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
