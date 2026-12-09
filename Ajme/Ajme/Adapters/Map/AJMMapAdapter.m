//
//  AJMMapAdapter
//

#import "AJMMapAdapter.h"
#import "AJBDMapProvider.h"
#import "AJBDMapSrcProvider.h"
#import "AJMAppConfig.h"

@interface AJMMapAdapter ()
@property(nonatomic, strong, readwrite) AJMapManager *manager;
@property(nonatomic, strong) AJBDMapProvider *provider;
@property(nonatomic, strong) AJBDMapSrcProvider *resourceProvider;
@end

@implementation AJMMapAdapter

+ (instancetype)sharedAdapter {
    static AJMMapAdapter *adapter;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        adapter = [[self alloc] init];
    });
    return adapter;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _provider = [AJBDMapProvider new];
        _resourceProvider = [AJBDMapSrcProvider new];
        AJMapManager *sharedManager = [AJMapManager sharedManager];
        if (sharedManager.provider == nil) {
            [AJMapManager configureSharedWithProvider:_provider
                                     resourceProvider:_resourceProvider
                                               logger:_resourceProvider];
        }
        _manager = sharedManager;
    }
    return self;
}

- (BOOL)configureWithPrivacyAgreed:(BOOL)privacyAgreed
                             error:(NSError *_Nullable *_Nullable)error {
    [self.manager setPrivacyAgreed:privacyAgreed];
    return [self.manager configureWithAPIKey:AJMAppConfig.sharedConf.baiduMapAppKey error:error];
}

- (void)requestWhenInUseAuthorization {
    [self.manager requestWhenInUseAuthorization];
}

- (void)requestAlwaysAuthorization {
    [self.manager requestAlwaysAuthorization];
}

- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(NSString *)purposeKey
                                                       completion:(void (^)(NSError *_Nullable error))completion {
    [self.manager requestTemporaryFullAccuracyAuthorizationWithPurposeKey:purposeKey completion:completion];
}

- (void)requestSingleLocationForceRefresh:(BOOL)forceRefresh
                               completion:(AJMapLocationCompletion)completion {
    [self.manager requestSingleLocationForceRefresh:forceRefresh completion:completion];
}

- (void)startLocationWithHandler:(void (^)(AJMapLocationResult *location))handler {
    self.manager.currentLocationHandler = handler;
    [self.manager startLocation];
}

- (void)stopLocation {
    [self.manager stopLocation];
    self.manager.currentLocationHandler = nil;
}

- (nullable UIView *)mapViewWithFrame:(CGRect)frame
                                error:(NSError *_Nullable *_Nullable)error {
    return [self.manager createMapViewWithFrame:frame error:error];
}

- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate
                            title:(NSString *)title
                         subtitle:(NSString *)subtitle
                        toMapView:(UIView *)mapView {
    [self.manager addAnnotationAtCoordinate:coordinate
                                      title:title
                                   subtitle:subtitle
                                  toMapView:mapView];
}

- (void)moveMapView:(UIView *)mapView
       toCoordinate:(CLLocationCoordinate2D)coordinate
           animated:(BOOL)animated {
    [self.manager moveMapView:mapView toCoordinate:coordinate animated:animated];
}

- (void)cityForCoordinate:(CLLocationCoordinate2D)coordinate
               completion:(AJMapCityCompletion)completion {
    [self.manager cityForCoordinate:coordinate completion:completion];
}

- (void)placesForCoordinate:(CLLocationCoordinate2D)coordinate
                 completion:(AJMapPlacesCompletion)completion {
    [self.manager placesForCoordinate:coordinate completion:completion];
}

- (void)nearbyPlacesForCoordinate:(CLLocationCoordinate2D)coordinate
                          keyword:(NSString *)keyword
                       completion:(AJMapPlacesCompletion)completion {
    [self.manager nearbyPlacesForCoordinate:coordinate keyword:keyword completion:completion];
}

- (void)loadCoordinateAreaWithCompletion:(AJMapAreaLoadCompletion)completion {
    [self.manager loadCoordinateAreaWithCompletion:completion];
}

- (void)isCoordinateOutsideServiceArea:(CLLocationCoordinate2D)coordinate
                            completion:(void (^)(BOOL outside))completion {
    [self.manager isCoordinateOutsideServiceArea:coordinate completion:completion];
}

- (void)bd09ToGcj02:(CLLocationCoordinate2D)coordinate
         completion:(void (^)(CLLocationCoordinate2D coordinate))completion {
    [self.manager bd09ToGcj02:coordinate completion:completion];
}

+ (void)presentNavigationChoicesFromViewController:(UIViewController *)viewController
                                          latitude:(double)latitude
                                         longitude:(double)longitude
                                       addressName:(NSString *)addressName {
    [AJMapManager presentNavigationChoicesFromViewController:viewController
                                                     latitude:latitude
                                                    longitude:longitude
                                                  addressName:addressName];
}

@end
