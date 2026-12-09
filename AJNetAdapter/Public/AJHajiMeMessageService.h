#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// IM-related HTTP requests. Long-lived IM/RTC SDK behavior remains outside the Adapter.
@interface AJHajiMeMessageService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-M01: GET /message/chat/getImUser with form query encoding.
- (nullable AJNetworkTask *)fetchIMUserWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-M02: GET /message/chat/isChatting with a String conversation ID.
- (nullable AJNetworkTask *)checkChattingWithConversationID:(NSString *)conversationID
                                                   completion:(AJHajiMeServiceCompletion)completion;

/// JR-M03: POST /message/chat/archive/msg/chatting with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchChattingArchiveWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                      completion:(AJHajiMeServiceCompletion)completion;

/// JR-M04: POST /message/chat/archive/msg with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchArchiveMessagesWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                      completion:(AJHajiMeServiceCompletion)completion;

/// JR-M05: POST /message/chat/call/create with a String conversation ID.
- (nullable AJNetworkTask *)createChatCallWithConversationID:(NSString *)conversationID
                                                   completion:(AJHajiMeServiceCompletion)completion;

/// JR-M06: POST /message/chat/delete with a String conversation ID.
- (nullable AJNetworkTask *)deleteChatWithConversationID:(NSString *)conversationID
                                                completion:(AJHajiMeServiceCompletion)completion;

/// JR-M07: POST /message/chat/getImChatSessionPageList with a JSON Foundation dictionary.
- (nullable AJNetworkTask *)fetchChatSessionPageListWithParameters:(NSDictionary<NSString *, id> *)parameters
                                                           completion:(AJHajiMeServiceCompletion)completion;

/// JR-M08: POST /message/msg/sendMapMsg with two String, four Double and two String fields.
- (nullable AJNetworkTask *)sendMapMessageFromAccount:(NSString *)fromAccount
                                             toAccount:(NSString *)toAccount
                                      baiduLatitudeY:(double)baiduLatitudeY
                                     baiduLongitudeX:(double)baiduLongitudeX
                                   tencentLatitudeY:(double)tencentLatitudeY
                                  tencentLongitudeX:(double)tencentLongitudeX
                                               title:(NSString *)title
                                             address:(NSString *)address
                                          completion:(AJHajiMeServiceCompletion)completion;

/// JR-M09: POST /message/red/envelope/click with a String message ID.
- (nullable AJNetworkTask *)clickRedEnvelopeWithMessageID:(NSString *)messageID
                                                completion:(AJHajiMeServiceCompletion)completion;

/// LEG-M01: GET /player/msgCenter/home with no parameters.
- (nullable AJNetworkTask *)fetchMessageCenterHomeWithCompletion:(AJHajiMeServiceCompletion)completion;

/// LEG-M02: POST /player/msgCenter/listPage with three NSInteger JSON values.
- (nullable AJNetworkTask *)fetchMessageCenterListPageWithCurrent:(NSInteger)current
                                                              size:(NSInteger)size
                                                              type:(NSInteger)type
                                                        completion:(AJHajiMeServiceCompletion)completion;

/// LEG-M03: GET /player/tencent/getImUser with no parameters.
- (nullable AJNetworkTask *)fetchTencentIMUserWithCompletion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
