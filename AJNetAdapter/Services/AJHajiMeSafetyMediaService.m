#import "AJHajiMeSafetyMediaService.h"

#import "AJHajiMeServiceSupport.h"

static NSSet<NSNumber *> *AJHajiMeSafetyMediaSuccessCodes(void) {
    return [NSSet setWithObject:@200];
}

@interface AJHajiMeSafetyMediaService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeSafetyMediaService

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

- (AJNetworkTask *)fetchTripAudioVideoListWithCompletion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tripAudioVideo/list"
                               method:AJHTTPMethodGET
                           parameters:nil
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyMediaSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchTripAudioVideoDetailWithID:(NSString *)identifier
                                          completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tripAudioVideo/detail"
                               method:AJHTTPMethodGET
                           parameters:@{ @"id": identifier }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyMediaSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)fetchBOSCredentialWithRecordID:(NSString *)recordID
                                        partNumber:(NSInteger)partNumber
                                        completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tripAudioVideo/queryBosStsCredential"
                               method:AJHTTPMethodGET
                           parameters:@{ @"recordId": recordID, @"partNumber": @(partNumber) }
                             encoding:AJRequestEncodingQuery
                              headers:@{ @"Content-Type": @"application/x-www-form-urlencoded" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyMediaSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)startTripAudioVideoWithTripID:(NSString *)tripID
                                         fileType:(NSInteger)fileType
                                         latitude:(double)latitude
                                        longitude:(double)longitude
                                    locationInfo:(NSString *)locationInfo
                                      completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tripAudioVideo/start"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"tripId": tripID,
                                         @"fileType": @(fileType),
                                         @"latitude": @(latitude),
                                         @"longitude": @(longitude),
                                         @"locationInfo": locationInfo }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyMediaSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)presignTripAudioVideoWithRecordID:(NSString *)recordID
                                            partNumber:(NSInteger)partNumber
                                            accessKeyID:(NSString *)accessKeyID
                                       secretAccessKey:(NSString *)secretAccessKey
                                          sessionToken:(NSString *)sessionToken
                                            completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tripAudioVideo/presign"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"recordId": recordID,
                                         @"partNumber": @(partNumber),
                                         @"accessKeyId": accessKeyID,
                                         @"secretAccessKey": secretAccessKey,
                                         @"sessionToken": sessionToken }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyMediaSuccessCodes()
                           completion:completion];
}

- (AJNetworkTask *)finishTripAudioVideoWithRecordID:(NSString *)recordID
                                         partNumbers:(NSArray<NSNumber *> *)partNumbers
                                             uploadID:(NSString *)uploadID
                                             partETags:(NSArray<NSDictionary<NSString *,NSString *> *> *)partETags
                                            completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/tripAudioVideo/finish"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"recordId": recordID,
                                         @"partNumbers": partNumbers,
                                         @"uploadId": uploadID,
                                         @"partETags": partETags }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:AJHajiMeSafetyMediaSuccessCodes()
                           completion:completion];
}

@end
