#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Complaint configuration and complaint submission requests.
@interface AJHajiMeComplaintService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-C01: GET /player/sysConfig/complaintShowList with no parameters.
- (nullable AJNetworkTask *)fetchComplaintShowListWithCompletion:(AJHajiMeServiceCompletion)completion;

/// LEG-C02: POST /player/userComplaint/add with required String/NSInteger values and optional trimmed String values.
- (nullable AJNetworkTask *)submitComplaintWithUserID:(NSString *)userID
                                        complaintType:(NSInteger)complaintType
                                              orderID:(nullable NSString *)orderID
                                       classification:(nullable NSString *)classification
                                             overview:(nullable NSString *)overview
                                            statement:(nullable NSString *)statement
                                           completion:(AJHajiMeServiceCompletion)completion;

/// LEG-C03: POST /player/userComplaint/cancel with two String values.
- (nullable AJNetworkTask *)cancelComplaintWithUserID:(NSString *)userID
                                               orderID:(NSString *)orderID
                                            completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
