#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Emergency contact request descriptions. Contact models remain outside the Adapter.
@interface AJHajiMeSafetyContactService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-S01: POST /player/userEmergencyContact/list with no explicit parameters.
- (nullable AJNetworkTask *)fetchEmergencyContactsWithCompletion:(AJHajiMeServiceCompletion)completion;

/// LEG-S02: POST /player/userEmergencyContact/detail/{emergencyContactId}.
- (nullable AJNetworkTask *)fetchEmergencyContactDetailWithID:(NSString *)emergencyContactID
                                                    completion:(AJHajiMeServiceCompletion)completion;

/// LEG-S03: POST /player/userEmergencyContact/update with three String values.
- (nullable AJNetworkTask *)updateEmergencyContactWithID:(NSString *)emergencyContactID
                                                   phone:(NSString *)phone
                                                    name:(NSString *)name
                                              completion:(AJHajiMeServiceCompletion)completion;

/// LEG-S04: POST /player/userEmergencyContact/del with a String ID.
- (nullable AJNetworkTask *)deleteEmergencyContactWithID:(NSString *)emergencyContactID
                                               completion:(AJHajiMeServiceCompletion)completion;

/// LEG-S05: POST /player/userEmergencyContact/add with three String values.
- (nullable AJNetworkTask *)addEmergencyContactWithUserID:(NSString *)userID
                                                     phone:(NSString *)phone
                                                      name:(NSString *)name
                                                completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
