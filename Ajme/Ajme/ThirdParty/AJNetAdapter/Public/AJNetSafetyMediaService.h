#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// Safety audio/video business requests. Media capture and BOS transfer remain outside the Adapter.
@interface AJNetSafetyMediaService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-S10: GET /player/tripAudioVideo/list with form query encoding.
- (nullable AJNetworkTask *)fetchTripAudioVideoListWithCompletion:(AJAPIServiceCompletion)completion;

/// JR-S11: GET /player/tripAudioVideo/detail with the documented query ID.
- (nullable AJNetworkTask *)fetchTripAudioVideoDetailWithID:(NSString *)identifier
                                                  completion:(AJAPIServiceCompletion)completion;

/// JR-S12: GET /player/tripAudioVideo/queryBosStsCredential with query parameters.
- (nullable AJNetworkTask *)fetchBOSCredentialWithRecordID:(NSString *)recordID
                                                partNumber:(NSInteger)partNumber
                                                completion:(AJAPIServiceCompletion)completion;

/// JR-S13: POST /player/tripAudioVideo/start with JSON parameters.
- (nullable AJNetworkTask *)startTripAudioVideoWithTripID:(NSString *)tripID
                                                 fileType:(NSInteger)fileType
                                                 latitude:(double)latitude
                                                longitude:(double)longitude
                                            locationInfo:(NSString *)locationInfo
                                              completion:(AJAPIServiceCompletion)completion;

/// JR-S14: POST /player/tripAudioVideo/presign with JSON STS parameters.
- (nullable AJNetworkTask *)presignTripAudioVideoWithRecordID:(NSString *)recordID
                                                    partNumber:(NSInteger)partNumber
                                                    accessKeyID:(NSString *)accessKeyID
                                               secretAccessKey:(NSString *)secretAccessKey
                                                  sessionToken:(NSString *)sessionToken
                                                    completion:(AJAPIServiceCompletion)completion;

/// JR-S15: POST /player/tripAudioVideo/finish with JSON multipart metadata.
- (nullable AJNetworkTask *)finishTripAudioVideoWithRecordID:(NSString *)recordID
                                                 partNumbers:(NSArray<NSNumber *> *)partNumbers
                                                     uploadID:(NSString *)uploadID
                                                     partETags:(NSArray<NSDictionary<NSString *, NSString *> *> *)partETags
                                                    completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
