#import <Foundation/Foundation.h>

#import "AJAPIService.h"

NS_ASSUME_NONNULL_BEGIN

/// Emergency contact request descriptions. Contact models remain outside the Adapter.
@interface AJNetSafetyContactService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJAPIRequestPerforming>)requestPerformer
                           requestFactory:(AJAPIRequestFactory *)requestFactory
                       responseValidator:(AJAPIResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// LEG-S01: POST /player/userEmergencyContact/list with no explicit parameters.
- (nullable AJNetworkTask *)fetchEmergencyContactsWithCompletion:(AJAPIServiceCompletion)completion;

/// LEG-S02: POST /player/userEmergencyContact/detail/{emergencyContactId}.
- (nullable AJNetworkTask *)fetchEmergencyContactDetailWithID:(NSString *)emergencyContactID
                                                    completion:(AJAPIServiceCompletion)completion;

/// LEG-S03: POST /player/userEmergencyContact/update with three String values.
- (nullable AJNetworkTask *)updateEmergencyContactWithID:(NSString *)emergencyContactID
                                                   phone:(NSString *)phone
                                                    name:(NSString *)name
                                              completion:(AJAPIServiceCompletion)completion;

/// LEG-S04: POST /player/userEmergencyContact/del with a String ID.
- (nullable AJNetworkTask *)deleteEmergencyContactWithID:(NSString *)emergencyContactID
                                               completion:(AJAPIServiceCompletion)completion;

/// LEG-S05: POST /player/userEmergencyContact/add with three String values.
- (nullable AJNetworkTask *)addEmergencyContactWithUserID:(NSString *)userID
                                                     phone:(NSString *)phone
                                                      name:(NSString *)name
                                                completion:(AJAPIServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
