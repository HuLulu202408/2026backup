#import "AJHajiMeMessageService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeMessageSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeMessageJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

static NSDictionary<NSString *, NSString *> *AJHajiMeMessageFormHeaders(void) {
    return @{ @"Content-Type": @"application/x-www-form-urlencoded" };
}

@interface AJHajiMeMessageService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeMessageService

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

- (AJNetworkTask *)fetchIMUserWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/getImUser"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeMessageFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)checkChattingWithConversationID:(NSString *)conversationID
                                           completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/isChatting"
                               method:AJHTTPMethodGET
                           parameters:@{ @"conversationId": conversationID }
                             encoding:AJRequestEncodingQuery
                              headers:AJHajiMeMessageFormHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchChattingArchiveWithParameters:(NSDictionary<NSString *,id> *)parameters
                                              completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/archive/msg/chatting"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchArchiveMessagesWithParameters:(NSDictionary<NSString *,id> *)parameters
                                              completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/archive/msg"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)createChatCallWithConversationID:(NSString *)conversationID
                                           completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/call/create"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"conversationId": conversationID }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)deleteChatWithConversationID:(NSString *)conversationID
                                        completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/delete"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"conversationId": conversationID }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchChatSessionPageListWithParameters:(NSDictionary<NSString *,id> *)parameters
                                                 completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/chat/getImChatSessionPageList"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)sendMapMessageFromAccount:(NSString *)fromAccount
                                   toAccount:(NSString *)toAccount
                            baiduLatitudeY:(double)baiduLatitudeY
                           baiduLongitudeX:(double)baiduLongitudeX
                         tencentLatitudeY:(double)tencentLatitudeY
                        tencentLongitudeX:(double)tencentLongitudeX
                                     title:(NSString *)title
                                   address:(NSString *)address
                                completion:(AJHajiMeServiceCompletion)completion {
    NSDictionary *parameters = @{ @"fromAccount": fromAccount,
                                   @"toAccount": toAccount,
                                   @"baiduLatitudeY": @(baiduLatitudeY),
                                   @"baiduLongitudeX": @(baiduLongitudeX),
                                   @"tencentLatitudeY": @(tencentLatitudeY),
                                   @"tencentLongitudeX": @(tencentLongitudeX),
                                   @"title": title,
                                   @"address": address };
    return [self.support performPath:@"message/msg/sendMapMsg"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)clickRedEnvelopeWithMessageID:(NSString *)messageID
                                        completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"message/red/envelope/click"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"msgId": messageID }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchMessageCenterHomeWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/msgCenter/home"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchMessageCenterListPageWithCurrent:(NSInteger)current
                                                     size:(NSInteger)size
                                                     type:(NSInteger)type
                                               completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/msgCenter/listPage"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"current": @(current),
                                         @"size": @(size),
                                         @"type": @(type) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeMessageJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchTencentIMUserWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tencent/getImUser"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeMessageSuccessCodes()
                           completion:completion];
}

@end
