#import "AJNetComplaintService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeComplaintSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

static NSDictionary<NSString *, NSString *> *AJHajiMeComplaintJSONHeaders(void) {
    return @{ @"Content-Type": @"application/json" };
}

static NSString *AJHajiMeTrimmedNonEmptyString(NSString *value) {
    NSString *trimmedValue = [value stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    return trimmedValue.length > 0 ? trimmedValue : nil;
}

@interface AJNetComplaintService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetComplaintService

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

- (AJNetworkTask *)fetchComplaintShowListWithCompletion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/sysConfig/complaintShowList"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:nil
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeComplaintSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)submitComplaintWithUserID:(NSString *)userID
                               complaintType:(NSInteger)complaintType
                                     orderID:(NSString *)orderID
                              classification:(NSString *)classification
                                    overview:(NSString *)overview
                                   statement:(NSString *)statement
                                  completion:(AJAPIServiceCompletion)completion {
    NSMutableDictionary<NSString *, id> *parameters = [@{
        @"userId": @(userID.longLongValue),
        @"complaintType": @(complaintType)
    } mutableCopy];
    NSString *trimmedOrderID = orderID ? AJHajiMeTrimmedNonEmptyString(orderID) : nil;
    NSString *trimmedClassification = classification ? AJHajiMeTrimmedNonEmptyString(classification) : nil;
    NSString *trimmedOverview = overview ? AJHajiMeTrimmedNonEmptyString(overview) : nil;
    NSString *trimmedStatement = statement ? AJHajiMeTrimmedNonEmptyString(statement) : nil;
    if (trimmedOrderID) parameters[@"orderId"] = @(trimmedOrderID.longLongValue);
    if (trimmedClassification) parameters[@"classification"] = trimmedClassification;
    if (trimmedOverview) parameters[@"overview"] = trimmedOverview;
    if (trimmedStatement) parameters[@"statement"] = trimmedStatement;

    return [self.support performPath:@"player/userComplaint/add"
                               method:AJHTTPMethodPOST
                           parameters:parameters
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeComplaintJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeComplaintSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)cancelComplaintWithUserID:(NSString *)userID
                                      orderID:(NSString *)orderID
                                   completion:(AJAPIServiceCompletion)completion {
    return [self.support performPath:@"player/userComplaint/cancel"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"userId": @(userID.longLongValue),
                                         @"orderId": @(orderID.longLongValue) }
                             encoding:AJRequestEncodingJSON
                              headers:AJHajiMeComplaintJSONHeaders()
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeComplaintSuccessCodes()
                           completion:completion];
}

@end
