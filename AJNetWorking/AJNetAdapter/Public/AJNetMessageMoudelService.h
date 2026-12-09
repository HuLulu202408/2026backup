#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// IM-related HTTP requests. Long-lived IM/RTC SDK behavior remains outside the Adapter.
@interface AJNetMessageMoudelService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-M01: GET /message/chat/getImUser with form query encoding.
- (nullable AJNetworkTask *)fetchIMUserWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-M02: GET /message/chat/isChatting with a String conversation ID.
- (nullable AJNetworkTask *)checkChattingWithConversationID:(NSString *)conversationID
                                                   completion:(AJAPIServiceCompletion)completion;

/// JR-M03: POST /message/chat/archive/msg/chatting with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchChattingArchiveWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                      completion:(AJAPIServiceCompletion)completion;

/// JR-M04: POST /message/chat/archive/msg with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchArchiveMessagesWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                      completion:(AJAPIServiceCompletion)completion;

/// JR-M05: POST /message/chat/call/create with a String conversation ID.
- (nullable AJNetworkTask *)createChatCallWithConversationID:(NSString *)conversationID
                                                   completion:(AJAPIServiceCompletion)completion;

/// JR-M06: POST /message/chat/delete with a String conversation ID.
- (nullable AJNetworkTask *)deleteChatWithConversationID:(NSString *)conversationID
                                                completion:(AJAPIServiceCompletion)completion;

/// JR-M07: POST /message/chat/getImChatSessionPageList with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchChatSessionPageListWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                           completion:(AJAPIServiceCompletion)completion;

/// JR-M08: POST /message/msg/sendMapMsg with two String, four Double and two String fields.
- (nullable AJNetworkTask *)sendMapMessageFromAccount:(NSString *)fromAccount
                                             toAccount:(NSString *)toAccount
                                      baiduLatitudeY:(double)baiduLatitudeY
                                     baiduLongitudeX:(double)baiduLongitudeX
                                   tencentLatitudeY:(double)tencentLatitudeY
                                  tencentLongitudeX:(double)tencentLongitudeX
                                               title:(NSString *)title
                                             address:(NSString *)address
                                          completion:(AJAPIServiceCompletion)completion;

/// JR-M09: POST /message/red/envelope/click with a String message ID.
- (nullable AJNetworkTask *)clickRedEnvelopeWithMessageID:(NSString *)messageID
                                                completion:(AJAPIServiceCompletion)completion;

/// LEG-M01: GET /player/msgCenter/home with no parameters.
- (nullable AJNetworkTask *)fetchMessageCenterHomeWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-M02: POST /player/msgCenter/listPage with three NSInteger JSON values.
- (nullable AJNetworkTask *)fetchMessageCenterListPageWithCurrent:(NSInteger)current
                                                              size:(NSInteger)size
                                                              type:(NSInteger)type
                                                        completion:(AJAPIServiceCompletion)completion;

/// LEG-M03: GET /player/tencent/getImUser with no parameters.
- (nullable AJNetworkTask *)fetchTencentIMUserWithCompletion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
