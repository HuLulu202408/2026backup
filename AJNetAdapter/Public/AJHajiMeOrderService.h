#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Order query and operation endpoints backed by the source-confirmed JR/legacy wire contracts.
@interface AJHajiMeOrderService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-O01 / LEG-O01 / KIT-O11: POST /player/order/orderInfoDetail with JSON String/NSInteger values.
- (nullable AJNetworkTask *)fetchOrderDetailForOrderID:(NSString *)orderID
                                      orderDetailFlag:(NSInteger)orderDetailFlag
                                            completion:(AJHajiMeServiceCompletion)completion;

/// JR-O02: POST /player/order/adjust with Query and an NSInteger order ID.
- (nullable AJNetworkTask *)adjustOrderWithIntegerOrderID:(NSInteger)orderID
                                                completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O09: POST /player/order/adjust with JSON and an NSString order ID.
- (nullable AJNetworkTask *)adjustOrderWithStringOrderID:(NSString *)orderID
                                               completion:(AJHajiMeServiceCompletion)completion;

/// JR-O03: GET /player/order/orderRefundMoney with Query and an NSInteger order ID.
- (nullable AJNetworkTask *)fetchOrderRefundAmountWithIntegerOrderID:(NSInteger)orderID
                                                             completion:(AJHajiMeServiceCompletion)completion;

/// LEG-O03 / KIT-O07: GET /player/order/orderRefundMoney with Query and an NSString order ID.
- (nullable AJNetworkTask *)fetchOrderRefundAmountWithStringOrderID:(NSString *)orderID
                                                            completion:(AJHajiMeServiceCompletion)completion;

/// JR-O04: POST /player/order/pageList with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchOrderPageWithParameters:(NSDictionary<NSString *, id> *)parameters
                                               completion:(AJHajiMeServiceCompletion)completion;

/// JR-O05: POST /player/order/orderUserInfo with two JSON String values.
- (nullable AJNetworkTask *)fetchOrderUserInfoForPlayerID:(NSString *)playerID
                                                playWithID:(NSString *)playWithID
                                                completion:(AJHajiMeServiceCompletion)completion;

/// JR-O06: POST /player/order/del with a form String order ID.
- (nullable AJNetworkTask *)deleteOrderWithOrderID:(NSString *)orderID
                                          completion:(AJHajiMeServiceCompletion)completion;

/// JR-O07: GET /player/order/remind/orderList with Query encoding.
- (nullable AJNetworkTask *)fetchRemindOrderListWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-O08: GET /player/order/getTripOrderInfo; preserves the source JSON Content-Type header.
- (nullable AJNetworkTask *)fetchTripOrderInfoWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-O09: POST /player/order/orderInfoDetailByImChatSessions with JSON String values.
- (nullable AJNetworkTask *)fetchOrderDetailForChatWithPlayerID:(NSString *)playerID
                                                  playWithUserID:(NSString *)playWithUserID
                                                    completion:(AJHajiMeServiceCompletion)completion;

/// JR-O10: POST /player/order/arriveCredential with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)submitArriveCredentialWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                        completion:(AJHajiMeServiceCompletion)completion;

/// JR-O11: POST /player/order/orderSignInCredentialUpdate with JSON String/NSInteger values.
- (nullable AJNetworkTask *)updateOrderSignInCredentialWithOrderID:(NSString *)orderID
                                                      userAgreeFlag:(NSInteger)userAgreeFlag
                                                          completion:(AJHajiMeServiceCompletion)completion;

/// JR-O12: POST /player/order/isChatting with two JSON String values.
- (nullable AJNetworkTask *)checkOrderChattingForPlayerID:(NSString *)playerID
                                               playWithID:(NSString *)playWithID
                                               completion:(AJHajiMeServiceCompletion)completion;

/// LEG-O02 canonical contract: POST /player/order/cancel with Query String values.
- (nullable AJNetworkTask *)cancelOrderWithOrderID:(NSString *)orderID
                                      changeOrderID:(NSString *)changeOrderID
                                          completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O08: POST /player/order/cancel with JSON; String order ID is sent as a JSON number and the Bool data is preserved.
- (nullable AJNetworkTask *)cancelOrderWithKitStringOrderID:(NSString *)orderID
                                               changeOrderID:(NSString *)changeOrderID
                                                 completion:(AJHajiMeServiceCompletion)completion;

/// JR-P01: POST /player/user/placeAnOrder/change with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)changeOrderWithParameters:(NSDictionary<NSString *, id> *)parameters
                                             completion:(AJHajiMeServiceCompletion)completion;

/// JR-P02: POST /player/user/placeAnOrder/againBuy with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)placeOrderAgainWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                completion:(AJHajiMeServiceCompletion)completion;

/// JR-P03: POST /player/user/placeAnOrder/appoint with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)placeOrderAppointmentWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                       completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O01: POST /player/user/placeAnOrder/buy with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)placeOrderWithKitParameters:(NSDictionary<NSString *, id> *)parameters
                                               completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O02: POST /player/user/placeAnOrder/againPayOtherChannels with JSON String values.
- (nullable AJNetworkTask *)payOrderAgainWithKitStringPayType:(NSString *)payType
                                                        userID:(NSString *)userID
                                                       orderID:(NSString *)orderID
                                                    completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O03: POST /player/user/placeAnOrder/pay with JSON String values.
- (nullable AJNetworkTask *)payOrderWithKitStringPayType:(NSString *)payType
                                                   userID:(NSString *)userID
                                                  orderID:(NSString *)orderID
                                               completion:(AJHajiMeServiceCompletion)completion;

/// JR-P04: POST /player/user/placeAnOrder/renew with JSON payType NSInteger, orderID NSString and renewTime NSInteger.
- (nullable AJNetworkTask *)renewOrderWithIntegerRenewTime:(NSInteger)renewTime
                                                   payType:(NSInteger)payType
                                                   orderID:(NSString *)orderID
                                                completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O04: POST /player/user/placeAnOrder/renew with JSON payType NSInteger, userID/orderID NSString and renewTime NSString.
- (nullable AJNetworkTask *)renewOrderWithStringRenewTime:(NSString *)renewTime
                                                   payType:(NSInteger)payType
                                                    userID:(NSString *)userID
                                                   orderID:(NSString *)orderID
                                                completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O05: POST /player/user/placeAnOrder/getOrderPayFlag with JSON String order/user IDs.
- (nullable AJNetworkTask *)fetchOrderPaymentFlagWithKitOrderID:(NSString *)orderID
                                                           userID:(NSString *)userID
                                                       completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O06: POST /player/order/getOrderRenewInfo with a JSON String order ID.
- (nullable AJNetworkTask *)fetchOrderRenewInfoWithKitOrderID:(NSString *)orderID
                                                     completion:(AJHajiMeServiceCompletion)completion;

/// KIT-O10: POST /player/tripShare/add with JSON user/location values and optional trimmed String fields.
- (nullable AJNetworkTask *)shareTripWithKitUserID:(NSString *)userID
                                         shareType:(NSInteger)shareType
                                      locationInfo:(NSString *)locationInfo
                                           orderID:(nullable NSString *)orderID
                                       receiveName:(nullable NSString *)receiveName
                                     receiverValue:(nullable NSString *)receiverValue
                                        completion:(AJHajiMeServiceCompletion)completion;

/// JR-P05: POST /player/user/placeAnOrder/refuseRenewOrder with a JSON String order ID.
- (nullable AJNetworkTask *)refuseRenewOrderWithOrderID:(NSString *)orderID
                                               completion:(AJHajiMeServiceCompletion)completion;

/// JR-P06: POST /player/user/placeAnOrder/confirmRenewOrder with JSON String/NSInteger values.
- (nullable AJNetworkTask *)confirmRenewOrderWithOrderID:(NSString *)orderID
                                                 payType:(NSInteger)payType
                                               renewTime:(NSInteger)renewTime
                                               completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
