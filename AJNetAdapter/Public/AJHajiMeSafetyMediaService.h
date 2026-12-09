#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Safety audio/video business requests. Media capture and BOS transfer remain outside the Adapter.
@interface AJHajiMeSafetyMediaService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-S10: GET /player/tripAudioVideo/list with form query encoding.
- (nullable AJNetworkTask *)fetchTripAudioVideoListWithCompletion:(AJHajiMeServiceCompletion)completion;

/// JR-S11: GET /player/tripAudioVideo/detail with the source-confirmed JSON encoding.
- (nullable AJNetworkTask *)fetchTripAudioVideoDetailWithID:(NSString *)identifier
                                                  completion:(AJHajiMeServiceCompletion)completion;

/// JR-S12: GET /player/tripAudioVideo/queryBosStsCredential with query parameters.
- (nullable AJNetworkTask *)fetchBOSCredentialWithRecordID:(NSString *)recordID
                                                partNumber:(NSInteger)partNumber
                                                completion:(AJHajiMeServiceCompletion)completion;

/// JR-S13: POST /player/tripAudioVideo/start with JSON parameters.
- (nullable AJNetworkTask *)startTripAudioVideoWithTripID:(NSString *)tripID
                                                 fileType:(NSInteger)fileType
                                                 latitude:(double)latitude
                                                longitude:(double)longitude
                                            locationInfo:(NSString *)locationInfo
                                              completion:(AJHajiMeServiceCompletion)completion;

/// JR-S14: POST /player/tripAudioVideo/presign with JSON STS parameters.
- (nullable AJNetworkTask *)presignTripAudioVideoWithRecordID:(NSString *)recordID
                                                    partNumber:(NSInteger)partNumber
                                                    accessKeyID:(NSString *)accessKeyID
                                               secretAccessKey:(NSString *)secretAccessKey
                                                  sessionToken:(NSString *)sessionToken
                                                    completion:(AJHajiMeServiceCompletion)completion;

/// JR-S15: POST /player/tripAudioVideo/finish with JSON multipart metadata.
- (nullable AJNetworkTask *)finishTripAudioVideoWithRecordID:(NSString *)recordID
                                                 partNumbers:(NSArray<NSNumber *> *)partNumbers
                                                     uploadID:(NSString *)uploadID
                                                     partETags:(NSArray<NSDictionary<NSString *, NSString *> *> *)partETags
                                                    completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
