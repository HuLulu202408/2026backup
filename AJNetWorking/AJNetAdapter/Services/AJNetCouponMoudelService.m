#import "AJNetCouponMoudelService.h"

#import "AJHajiMeServiceSupport.h"

@interface AJNetCouponMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetCouponMoudelService

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator {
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
                                 completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userCoupon/list"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"current": @(current),
                                         @"size": @(size),
                                         @"status": @(status.integerValue) }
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
                                          completion:(AJAPIServiceCompletion)completion {
    
    return [self.support performPath:@"player/userCoupon/queryOrderCouponList"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderPrice": @(orderPrice.doubleValue),
                                         @"serviceStartTime": serviceStartTime,
                                         @"serviceDuration": @(serviceDuration.integerValue),
                                         @"orderTotalPrice": @(orderTotalPrice.doubleValue) }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

@end
