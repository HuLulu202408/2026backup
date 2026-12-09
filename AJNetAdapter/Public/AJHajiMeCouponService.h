#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Coupon list and order-coupon query endpoints.
@interface AJHajiMeCouponService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-C01: POST /player/userCoupon/list with JSON NSInteger/NSString values.
- (nullable AJNetworkTask *)fetchCouponsWithCurrent:(NSInteger)current
                                               size:(NSInteger)size
                                             status:(NSString *)status
                                         completion:(AJHajiMeServiceCompletion)completion;

/// JR-C02: POST /player/userCoupon/queryOrderCouponList with four JSON String values.
- (nullable AJNetworkTask *)fetchOrderCouponsWithOrderPrice:(NSString *)orderPrice
                                            serviceStartTime:(NSString *)serviceStartTime
                                            serviceDuration:(NSString *)serviceDuration
                                             orderTotalPrice:(NSString *)orderTotalPrice
                                                  completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
