#import "AJNetMapMoudelService.h"

#import "AJHajiMeServiceSupport.h"

@interface AJNetMapMoudelService ()
@property (nonatomic, strong) AJHajiMeServiceSupport *support;
@end

@implementation AJNetMapMoudelService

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

- (AJNetworkTask *)convertCoordinateWithLongitudeX:(double)longitudeX
                                          latitudeY:(double)latitudeY
                                         completion:(AJAPIServiceCompletion)completion {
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
