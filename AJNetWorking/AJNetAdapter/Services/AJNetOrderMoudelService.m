#import "AJNetOrderMoudelService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeOrderSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeOrderJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

static NSDictionary<NSString *, NSString *> *AJHajiMeOrderFormHeaders(void) {
    return @{ @"Content-Type": @"application/x-www-form-urlencoded" };
}

@interface AJNetOrderMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetOrderMoudelService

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

- (AJNetworkTask *)fetchOrderDetailForOrderID:(NSString *)orderID
                              orderDetailFlag:(NSInteger)orderDetailFlag
                                    completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/orderInfoDetail"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": @(orderID.longLongValue),
                                         @"orderDetailFlag": @(orderDetailFlag) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)adjustOrderWithIntegerOrderID:(NSInteger)orderID
                                        completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/adjust"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": @(orderID) }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)adjustOrderWithStringOrderID:(NSString *)orderID
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/adjust"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": orderID }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderRefundAmountWithIntegerOrderID:(NSInteger)orderID
                                                   completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/orderRefundMoney"
                               method:AJHTTPMethodGET
                           parameters:@{ @"orderId": @(orderID) }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderRefundAmountWithStringOrderID:(NSString *)orderID
                                                  completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/orderRefundMoney"
                               method:AJHTTPMethodGET
                           parameters:@{ @"orderId": orderID }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderPageWithParameters:(NSDictionary<NSString *,id> *)parameters
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/pageList"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderUserInfoForPlayerID:(NSString *)playerID
                                        playWithID:(NSString *)playWithID
                                        completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/orderUserInfo"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"playerId": @(playerID.longLongValue),
                                         @"playWithId": @(playWithID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)deleteOrderWithOrderID:(NSString *)orderID
                                  completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/del"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": orderID }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchRemindOrderListWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/remind/orderList"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchTripOrderInfoWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/getTripOrderInfo"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderDetailForChatWithPlayerID:(NSString *)playerID
                                         playWithUserID:(NSString *)playWithUserID
                                            completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/orderInfoDetailByImChatSessions"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"playerId": @(playerID.longLongValue),
                                         @"playWithUserId": @(playWithUserID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)submitArriveCredentialWithParameters:(NSDictionary<NSString *,id> *)parameters
                                                completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/arriveCredential"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)updateOrderSignInCredentialWithOrderID:(NSString *)orderID
                                            userAgreeFlag:(NSInteger)userAgreeFlag
                                                completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/orderSignInCredentialUpdate"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": @(orderID.longLongValue),
                                         @"userAgreeFlag": @(userAgreeFlag) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)checkOrderChattingForPlayerID:(NSString *)playerID
                                       playWithID:(NSString *)playWithID
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/isChatting"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"playerId": @(playerID.longLongValue),
                                         @"playWithId": @(playWithID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)cancelOrderWithOrderID:(NSString *)orderID
                             changeOrderID:(NSString *)changeOrderID
                                 completion:(AJAPIServiceCompletion)completion {
    NSMutableDictionary<NSString *, id> *parameters = [@{ @"orderId": @(orderID.longLongValue) } mutableCopy];
    if (changeOrderID.length > 0) {
        parameters[@"changeOrderId"] = @(changeOrderID.longLongValue);
    }
    return [self.support performPath:@"player/order/cancel"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)cancelOrderWithKitStringOrderID:(NSString *)orderID
                                      changeOrderID:(NSString *)changeOrderID
                                        completion:(AJAPIServiceCompletion)completion {
    NSMutableDictionary<NSString *, id> *parameters = [@{ @"orderId": @(orderID.longLongValue) } mutableCopy];
    NSString *trimmedChangeOrderID = [changeOrderID stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (trimmedChangeOrderID.length > 0) {
        parameters[@"changeOrderId"] = @(trimmedChangeOrderID.longLongValue);
    }
    return [self.support performPath:@"player/order/cancel"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)changeOrderWithParameters:(NSDictionary<NSString *,id> *)parameters
                                     completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/change"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)placeOrderAgainWithParameters:(NSDictionary<NSString *,id> *)parameters
                                        completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/againBuy"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)placeOrderAppointmentWithParameters:(NSDictionary<NSString *,id> *)parameters
                                               completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/appoint"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)placeOrderWithKitParameters:(NSDictionary<NSString *,id> *)parameters
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/buy"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)payOrderAgainWithKitStringPayType:(NSString *)payType
                                               userID:(NSString *)userID
                                              orderID:(NSString *)orderID
                                           completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/againPayOtherChannels"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"payType": @(payType.integerValue),
                                         @"userId": @(userID.longLongValue),
                                         @"orderId": @(orderID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)payOrderWithKitStringPayType:(NSString *)payType
                                          userID:(NSString *)userID
                                         orderID:(NSString *)orderID
                                      completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/pay"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"payType": @(payType.integerValue),
                                         @"userId": @(userID.longLongValue),
                                         @"orderId": @(orderID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)renewOrderWithIntegerRenewTime:(NSInteger)renewTime
                                           payType:(NSInteger)payType
                                           orderID:(NSString *)orderID
                                        completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/renew"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"payType": @(payType),
                                         @"orderId": @(orderID.longLongValue),
                                         @"renewTime": @(renewTime) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)renewOrderWithStringRenewTime:(NSString *)renewTime
                                           payType:(NSInteger)payType
                                            userID:(NSString *)userID
                                           orderID:(NSString *)orderID
                                        completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/renew"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"payType": @(payType),
                                         @"userId": @(userID.longLongValue),
                                         @"orderId": @(orderID.longLongValue),
                                         @"renewTime": @(renewTime.integerValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderPaymentFlagWithKitOrderID:(NSString *)orderID
                                                 userID:(NSString *)userID
                                             completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/getOrderPayFlag"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"userId": @(userID.longLongValue),
                                         @"orderId": @(orderID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchOrderRenewInfoWithKitOrderID:(NSString *)orderID
                                           completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/order/getOrderRenewInfo"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": @(orderID.longLongValue) }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeOrderFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)shareTripWithKitUserID:(NSString *)userID
                                shareType:(NSInteger)shareType
                             locationInfo:(NSString *)locationInfo
                                  orderID:(NSString *)orderID
                              receiveName:(NSString *)receiveName
                            receiverValue:(NSString *)receiverValue
                               completion:(AJAPIServiceCompletion)completion {
    NSMutableDictionary<NSString *, id> *parameters = [@{
        @"userId": @(userID.longLongValue),
        @"shareType": @(shareType),
        @"locationInfo": locationInfo
    } mutableCopy];
    NSString *(^trimmedNonEmpty)(NSString *) = ^NSString *(NSString *value) {
        NSString *trimmedValue = [value stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
        return trimmedValue.length > 0 ? trimmedValue : nil;
    };
    NSString *trimmedOrderID = trimmedNonEmpty(orderID);
    if (trimmedOrderID) parameters[@"orderId"] = @(trimmedOrderID.longLongValue);
    NSString *trimmedReceiveName = trimmedNonEmpty(receiveName);
    if (trimmedReceiveName) parameters[@"receiveName"] = trimmedReceiveName;
    NSString *trimmedReceiverValue = trimmedNonEmpty(receiverValue);
    if (trimmedReceiverValue) parameters[@"receiverValue"] = trimmedReceiverValue;
    return [self.support performPath:@"player/tripShare/add"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)refuseRenewOrderWithOrderID:(NSString *)orderID
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/refuseRenewOrder"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": @(orderID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)confirmRenewOrderWithOrderID:(NSString *)orderID
                                         payType:(NSInteger)payType
                                       renewTime:(NSInteger)renewTime
                                       completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/user/placeAnOrder/confirmRenewOrder"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"orderId": @(orderID.longLongValue),
                                         @"payType": @(payType),
                                         @"renewTime": @(renewTime) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeOrderJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeOrderSuccessCodes()
                           completion:completion];
}

@end
