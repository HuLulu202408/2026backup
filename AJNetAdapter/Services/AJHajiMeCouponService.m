#import "AJHajiMeCouponService.h"

#import "AJHajiMeServiceSupport.h"

@interface AJHajiMeCouponService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeCouponService

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator {
    self = [super init];
    if (self) {
        _support = [[AJHajiMeServiceSupport alloc] initWithRequestPerformer:requestPerformer
                                                               requestFactory:requestFactory
                                                           responseValidator:responseValidator];
    }
    return self;
}

- (AJNetworkTask *)fetchCouponsWithCurrent:(NSInteger)current
                                       size:(NSInteger)size
                                     status:(NSString *)status
                                 completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userCoupon/list"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"current": @(current), @"size": @(size), @"status": status }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderCouponsWithOrderPrice:(NSString *)orderPrice
                                    serviceStartTime:(NSString *)serviceStartTime
                                    serviceDuration:(NSString *)serviceDuration
                                     orderTotalPrice:(NSString *)orderTotalPrice
                                          completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/userCoupon/queryOrderCouponList"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderPrice": orderPrice,
                                         @"serviceStartTime": serviceStartTime,
                                         @"serviceDuration": serviceDuration,
                                         @"orderTotalPrice": orderTotalPrice }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

@end
