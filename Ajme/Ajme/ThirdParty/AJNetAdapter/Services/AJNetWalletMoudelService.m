#import "AJNetWalletMoudelService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeWalletSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

@interface AJNetWalletMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetWalletMoudelService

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

- (AJNetworkTask *)fetchWalletSummaryWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/walletAccount/detailSummary"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeWalletSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchWalletBillsWithMonth:(NSString *)month
                                         type:(NSNumber *)type
                                   completion:(AJAPIServiceCompletion)completion {
    NSMutableDictionary<NSString *, id> *parameters = [@{ @"month": month } mutableCopy];
    if (type && type.integerValue > 0) {
        parameters[@"type"] = type;
    }
    return [self.support performPath:@"player/walletAccount/bills"
                               method:AJHTTPMethodGET
                           parameters:parameters
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeWalletSuccessCodes()
                           completion:completion];
}

@end
