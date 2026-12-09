#import <Foundation/Foundation.h>

#import "AJHajiMeService.h"

NS_ASSUME_NONNULL_BEGIN

/// Map-related HTTP requests. Map SDK coordinate rendering remains outside the Adapter.
@interface AJHajiMeMapService : NSObject

- (instancetype)initWithRequestPerformer:(id<AJHajiMeRequestPerforming>)requestPerformer
                           requestFactory:(AJHajiMeRequestFactory *)requestFactory
                       responseValidator:(AJHajiMeResponseValidator *)responseValidator NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// JR-M10: POST /player/map/convertCoordinate with JSON Double coordinates.
/// The source contract supplies mapCoordType as the String value "5".
- (nullable AJNetworkTask *)convertCoordinateWithLongitudeX:(double)longitudeX
                                                  latitudeY:(double)latitudeY
                                                 completion:(AJHajiMeServiceCompletion)completion;

@end

NS_ASSUME_NONNULL_END
