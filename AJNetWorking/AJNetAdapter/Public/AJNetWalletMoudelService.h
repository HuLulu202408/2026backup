#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// Wallet summary and bill requests. Wallet models and presentation remain outside the Adapter.
@interface AJNetWalletMoudelService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-W01: GET /player/walletAccount/detailSummary with no query parameters.
- (nullable AJNetworkTask *)fetchWalletSummaryWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-W02: GET /player/walletAccount/bills with a String month and optional positive Int type.
- (nullable AJNetworkTask *)fetchWalletBillsWithMonth:(NSString *)month
                                                 type:(nullable NSNumber *)type
                                           completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
