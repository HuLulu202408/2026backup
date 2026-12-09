#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// Coupon list and order-coupon query endpoints.
@interface AJNetCouponMoudelService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-C01: POST /player/userCoupon/list with JSON NSInteger/NSString values.
- (nullable AJNetworkTask *)fetchCouponsWithCurrent:(NSInteger)current
                                               size:(NSInteger)size
                                             status:(NSString *)status
                                         completion:(AJAPIServiceCompletion)completion;

/// JR-C02: POST /player/userCoupon/queryOrderCouponList with four JSON String values.
- (nullable AJNetworkTask *)fetchOrderCouponsWithOrderPrice:(NSString *)orderPrice
                                            serviceStartTime:(NSString *)serviceStartTime
                                            serviceDuration:(NSString *)serviceDuration
                                             orderTotalPrice:(NSString *)orderTotalPrice
                                                  completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
