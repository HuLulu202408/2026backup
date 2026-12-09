#import "AJHajiMeMapService.h"

#import "AJHajiMeServiceSupport.h"

@interface AJHajiMeMapService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJHajiMeMapService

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

- (AJNetworkTask *)convertCoordinateWithLongitudeX:(double)longitudeX
                                          latitudeY:(double)latitudeY
                                         completion:(AJHajiMeServiceCompletion)completion {
    return [self.support performPath:@"player/map/convertCoordinate"
                               method:AJHTTPMethodPOST
                           parameters:@{ @"longitudeX": @(longitudeX),
                                         @"latitudeY": @(latitudeY),
                                         @"mapCoordType": @"5" }
                             encoding:AJRequestEncodingJSON
                              headers:@{ @"Content-Type": @"application/json" }
                       multipartParts:nil
           authenticationRequirement:AJRequestAuthenticationRequirementRequired
                        successCodes:[NSSet setWithObject:@200]
                           completion:completion];
}

@end
