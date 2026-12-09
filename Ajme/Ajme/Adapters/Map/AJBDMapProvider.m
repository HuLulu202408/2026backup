//
//  AJBDMapProvider
//

#import "AJBDMapProvider.h"

#import <BaiduMapAPI_Base/BMKBaseComponent.h>
#import <BaiduMapAPI_Map/BMKMapComponent.h>
#import <BaiduMapAPI_Search/BMKSearchComponent.h>
#import <BMKLocationKit/BMKLocation.h>
#import <BMKLocationKit/BMKLocationAuth.h>
#import <BMKLocationKit/BMKLocationManager.h>
#import <objc/runtime.h>

typedef NS_ENUM(NSInteger, AJBDGeoRequestKind) {
    AJBDGeoRequestKindNone = 0,
    AJBDGeoRequestKindCity,
    AJBDGeoRequestKindPlaces,
};

static NSError *AJBDError(AJMapErrorCode code, NSString *message, NSError *underlying) {
    NSMutableDictionary *userInfo = [NSMutableDictionary dictionary];
    if (message.length > 0) userInfo[NSLocalizedDescriptionKey] = message;
    if (underlying != nil) userInfo[NSUnderlyingErrorKey] = underlying;
    return [NSError errorWithDomain:AJMapErrorDomain code:code userInfo:userInfo];
}

static void AJBDOnMain(void (^block)(void)) {
    if ([NSThread isMainThread]) block();
    else dispatch_async(dispatch_get_main_queue(), block);
}

static AJMapLocationResult *AJBDLocationResult(BMKLocation *location) {
    if (location.location == nil) return nil;
    BMKLocationReGeocode *reGeocode = location.rgcData;
    NSString *address = reGeocode.locationDescribe;
    if (address.length == 0) {
        NSMutableString *fallback = [NSMutableString string];
        if (reGeocode.city.length > 0) [fallback appendString:reGeocode.city];
        if (reGeocode.district.length > 0) [fallback appendString:reGeocode.district];
        if (reGeocode.street.length > 0) [fallback appendString:reGeocode.street];
        if (reGeocode.streetNumber.length > 0) [fallback appendString:reGeocode.streetNumber];
        address = fallback.length > 0 ? fallback : nil;
    }
    AJMapLocationResult *result = [[AJMapLocationResult alloc]
        initWithCoordinate:location.location.coordinate address:address];
    result.city = reGeocode.city;
    result.district = reGeocode.district;
    result.adcode = reGeocode.adCode;
    return result;
}

static AJMapPlace *AJBDPlace(BMKPoiInfo *info) {
    if (info == nil) return nil;
    AJMapPlace *place = [AJMapPlace new];
    place.coordinate = info.pt;
    place.name = info.name ?: @"";
    place.address = info.address;
    place.city = info.city;
    place.district = info.area;
    place.uid = info.UID;
    NSMutableDictionary *rawData = [NSMutableDictionary dictionary];
    if (info.phone.length > 0) rawData[@"phone"] = info.phone;
    if (info.tag.length > 0) rawData[@"tag"] = info.tag;
    if (info.province.length > 0) rawData[@"province"] = info.province;
    if (info.adcode.length > 0) rawData[@"adcode"] = info.adcode;
    rawData[@"hasDetailInfo"] = @(info.hasDetailInfo);
    rawData[@"distance"] = @(info.distance);
    place.rawData = rawData;
    return place;
}

@interface AJBDMapProvider () <AJMapProvider,
                                BMKGeneralDelegate,
                                BMKLocationAuthDelegate,
                                BMKLocationManagerDelegate,
                                BMKGeoCodeSearchDelegate,
                                BMKPoiSearchDelegate>
@property(nonatomic, strong) BMKMapManager *mapManager;
@property(nonatomic, strong) BMKLocationManager *locationManager;
@property(nonatomic, strong) BMKGeoCodeSearch *activeGeoSearch;
@property(nonatomic, strong) BMKPoiSearch *activePoiSearch;
@property(nonatomic, copy) AJMapLocationCompletion pendingLocationCompletion;
@property(nonatomic, copy) NSString *apiKey;
@property(nonatomic, assign) NSInteger activeGeoRequestKind;
@property(nonatomic, assign, readwrite, getter=isStarted) BOOL started;
@property(nonatomic, assign) BOOL locationRequestInProgress;
@property(nonatomic, assign) BOOL continuousLocationRunning;
@end

@implementation AJBDMapProvider

@synthesize delegate = _delegate;
@synthesize locationHandler = _locationHandler;

- (instancetype)init {
    self = [super init];
    if (self) {
        _mapStyleName = @"";
    }
    return self;
}

- (BMKLocationManager *)locationManager {
    if (_locationManager == nil) {
        _locationManager = [BMKLocationManager new];
        _locationManager.delegate = self;
        _locationManager.coordinateType = BMKLocationCoordinateTypeBMK09LL;
        _locationManager.distanceFilter = 10.0;
        _locationManager.desiredAccuracy = kCLLocationAccuracyBest;
        _locationManager.activityType = CLActivityTypeAutomotiveNavigation;
        _locationManager.pausesLocationUpdatesAutomatically = NO;
        _locationManager.allowsBackgroundLocationUpdates = NO;
        _locationManager.locatingWithReGeocode = YES;
        _locationManager.isNeedNewVersionReGeocode = YES;
    }
    return _locationManager;
}

- (BOOL)startWithAPIKey:(NSString *)apiKey
          privacyAgreed:(BOOL)privacyAgreed
                  error:(NSError *_Nullable *_Nullable)error {
    NSString *trimmedKey = [apiKey stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmedKey.length == 0) {
        if (error != NULL) *error = AJBDError(AJMapErrorCodeInvalidAPIKey, @"百度地图 API Key 为空", nil);
        return NO;
    }
    [BMKMapManager setAgreePrivacy:privacyAgreed];
    [[BMKLocationAuth sharedInstance] setAgreePrivacy:privacyAgreed];
    [BMKMapManager setCoordinateTypeUsedInBaiduMapSDK:BMK_COORDTYPE_BD09LL];
    if (self.started && [self.apiKey isEqualToString:trimmedKey]) return YES;

    self.mapManager = [BMKMapManager sharedInstance];
    BOOL accepted = [self.mapManager start:trimmedKey generalDelegate:self];
    if (!accepted) {
        self.started = NO;
        if (error != NULL) *error = AJBDError(AJMapErrorCodeProviderStartFailed, @"百度地图 SDK 启动失败", nil);
        return NO;
    }
    self.apiKey = trimmedKey;
    self.started = YES;
    [[BMKLocationAuth sharedInstance] checkPermisionWithKey:trimmedKey authDelegate:self];
    AJBDOnMain(^{ [self.delegate mapProviderDidStart:self error:nil]; });
    return YES;
}

- (void)setPrivacyAgreed:(BOOL)agreed {
    [BMKMapManager setAgreePrivacy:agreed];
    [[BMKLocationAuth sharedInstance] setAgreePrivacy:agreed];
}

- (void)startLocation {
    if (!self.started) {
        [self notifyLocationFailure:AJBDError(AJMapErrorCodeNotConfigured, @"百度地图 SDK 尚未启动", nil)];
        return;
    }
    CLAuthorizationStatus status = [self.locationManager authorizationStatus];
    if (status != kCLAuthorizationStatusAuthorizedWhenInUse &&
        status != kCLAuthorizationStatusAuthorizedAlways) {
        [self notifyLocationFailure:AJBDError(AJMapErrorCodeLocationAuthorizationRequired, @"请先获取定位权限", nil)];
        return;
    }
    [self.locationManager startUpdatingLocation];
    self.continuousLocationRunning = YES;
}

- (void)stopLocation {
    [self.locationManager stopUpdatingLocation];
    self.continuousLocationRunning = NO;
    if (self.pendingLocationCompletion != nil) {
        AJMapLocationCompletion completion = self.pendingLocationCompletion;
        self.pendingLocationCompletion = nil;
        self.locationRequestInProgress = NO;
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchFailed, @"定位请求已取消", nil)); });
    }
}

- (void)retryLocationAuthorizationIfNeeded {
    if (self.apiKey.length > 0) {
        [[BMKLocationAuth sharedInstance] checkPermisionWithKey:self.apiKey authDelegate:self];
    }
}

- (void)requestSingleLocationForceRefresh:(BOOL)forceRefresh
                               completion:(AJMapLocationCompletion)completion {
    if (completion == nil) return;
    if (!self.started) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeNotConfigured, @"百度地图 SDK 尚未启动", nil)); });
        return;
    }
    CLAuthorizationStatus status = [self.locationManager authorizationStatus];
    if (status == kCLAuthorizationStatusDenied || status == kCLAuthorizationStatusRestricted) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeLocationAuthorizationFailed, @"定位权限被拒绝或受限", nil)); });
        return;
    }
    if (status == kCLAuthorizationStatusNotDetermined) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeLocationAuthorizationRequired, @"请先获取定位权限", nil)); });
        return;
    }
    if (self.locationRequestInProgress) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchInProgress, @"定位请求正在进行中", nil)); });
        return;
    }
    if (self.continuousLocationRunning) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchInProgress, @"持续定位正在进行中", nil)); });
        return;
    }
    if (forceRefresh) {
        // BMKLocationKit 没有公开的缓存失效接口，停止一次定位活动后再发起单次请求，
        // 让 SDK 重新获取最新位置。
        [self.locationManager stopUpdatingLocation];
    }
    self.locationRequestInProgress = YES;
    self.pendingLocationCompletion = [completion copy];
    self.locationManager.locationTimeout = forceRefresh ? 10 : 5;
    BOOL accepted = [self.locationManager requestLocationWithReGeocode:YES
                                                       withNetworkState:YES
                                                        completionBlock:^(BMKLocation * _Nullable location,
                                                                          BMKLocationNetworkState state,
                                                                          NSError * _Nullable locationError) {
        AJMapLocationCompletion resultCompletion = self.pendingLocationCompletion;
        self.pendingLocationCompletion = nil;
        self.locationRequestInProgress = NO;
        if (resultCompletion == nil) return;
        if (locationError != nil || location == nil) {
            AJBDOnMain(^{ resultCompletion(nil, [self normalizedLocationError:locationError]); });
            return;
        }
        AJMapLocationResult *result = AJBDLocationResult(location);
        if (result == nil) {
            AJBDOnMain(^{ resultCompletion(nil, AJBDError(AJMapErrorCodeSearchFailed, @"百度定位未返回坐标", nil)); });
            return;
        }
        [self notifyLocation:result];
        AJBDOnMain(^{ resultCompletion(result, nil); });
    }];
    if (!accepted) {
        self.pendingLocationCompletion = nil;
        self.locationRequestInProgress = NO;
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchInProgress, @"百度定位当前不可用", nil)); });
    }
}

- (nullable UIView *)mapViewWithFrame:(CGRect)frame error:(NSError *_Nullable *_Nullable)error {
    if (!self.started) {
        if (error != NULL) *error = AJBDError(AJMapErrorCodeNotConfigured, @"百度地图 SDK 尚未启动", nil);
        return nil;
    }
    BMKMapView *mapView = [[BMKMapView alloc] initWithFrame:frame];
    if (mapView == nil) {
        if (error != NULL) *error = AJBDError(AJMapErrorCodeProviderStartFailed, @"百度地图视图创建失败", nil);
        return nil;
    }
    mapView.mapType = BMKMapTypeStandard;
    mapView.zoomLevel = 16.0f;
    mapView.zoomEnabled = YES;
    mapView.scrollEnabled = YES;
    mapView.rotateEnabled = NO;
    mapView.overlookEnabled = NO;
    mapView.showMapScaleBar = YES;
    mapView.logoPosition = BMKLogoPositionLeftBottom;
    if (self.mapStyleName.length > 0) {
        NSString *stylePath = self.mapStyleName;
        if (![stylePath isAbsolutePath]) {
            stylePath = [[NSBundle mainBundle] pathForResource:self.mapStyleName ofType:nil];
        }
        if (stylePath.length > 0) {
            [mapView setCustomMapStylePath:stylePath];
            [mapView setCustomMapStyleEnable:YES];
        }
    }
    return mapView;
}

- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate
                            title:(NSString *)title
                         subtitle:(NSString *)subtitle
                        toMapView:(UIView *)mapView {
    if (![mapView isKindOfClass:BMKMapView.class] || !CLLocationCoordinate2DIsValid(coordinate)) return;
    BMKPointAnnotation *annotation = [BMKPointAnnotation new];
    annotation.coordinate = coordinate;
    annotation.title = title;
    annotation.subtitle = subtitle;
    [(BMKMapView *)mapView addAnnotation:annotation];
}

- (void)moveMapView:(UIView *)mapView
       toCoordinate:(CLLocationCoordinate2D)coordinate
           animated:(BOOL)animated {
    if (![mapView isKindOfClass:BMKMapView.class] || !CLLocationCoordinate2DIsValid(coordinate)) return;
    [(BMKMapView *)mapView setCenterCoordinate:coordinate animated:animated];
}

- (void)cityForCoordinate:(CLLocationCoordinate2D)coordinate completion:(AJMapCityCompletion)completion {
    if (completion == nil) return;
    if (!CLLocationCoordinate2DIsValid(coordinate)) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeInvalidCoordinate, @"坐标无效", nil)); });
        return;
    }
    if (!self.started) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeNotConfigured, @"百度地图 SDK 尚未启动", nil)); });
        return;
    }
    if (self.activeGeoSearch != nil || self.activePoiSearch != nil) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchInProgress, @"地图搜索正在进行中", nil)); });
        return;
    }
    BMKGeoCodeSearch *search = [BMKGeoCodeSearch new];
    search.delegate = self;
    self.activeGeoSearch = search;
    self.activeGeoRequestKind = AJBDGeoRequestKindCity;
    BMKReverseGeoCodeSearchOption *option = [BMKReverseGeoCodeSearchOption new];
    option.location = coordinate;
    option.isLatestAdmin = YES;
    option.radius = 1000;
    option.pageSize = 1;
    objc_setAssociatedObject(search, @selector(cityForCoordinate:completion:), [completion copy], OBJC_ASSOCIATION_COPY_NONATOMIC);
    BOOL accepted = [search reverseGeoCode:option];
    if (!accepted) {
        self.activeGeoSearch = nil;
        self.activeGeoRequestKind = AJBDGeoRequestKindNone;
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchFailed, @"百度逆地理编码请求失败", nil)); });
        return;
    }
}

- (void)placesForCoordinate:(CLLocationCoordinate2D)coordinate completion:(AJMapPlacesCompletion)completion {
    if (completion == nil) return;
    if (!CLLocationCoordinate2DIsValid(coordinate)) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeInvalidCoordinate, @"坐标无效", nil)); });
        return;
    }
    if (!self.started) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeNotConfigured, @"百度地图 SDK 尚未启动", nil)); });
        return;
    }
    if (self.activeGeoSearch != nil || self.activePoiSearch != nil) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchInProgress, @"地图搜索正在进行中", nil)); });
        return;
    }
    BMKGeoCodeSearch *search = [BMKGeoCodeSearch new];
    search.delegate = self;
    self.activeGeoSearch = search;
    self.activeGeoRequestKind = AJBDGeoRequestKindPlaces;
    BMKReverseGeoCodeSearchOption *option = [BMKReverseGeoCodeSearchOption new];
    option.location = coordinate;
    option.isLatestAdmin = YES;
    option.radius = 1000;
    option.pageSize = 20;
    objc_setAssociatedObject(search, @selector(placesForCoordinate:completion:), [completion copy], OBJC_ASSOCIATION_COPY_NONATOMIC);
    BOOL accepted = [search reverseGeoCode:option];
    if (!accepted) {
        self.activeGeoSearch = nil;
        self.activeGeoRequestKind = AJBDGeoRequestKindNone;
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchFailed, @"百度周边 POI 请求失败", nil)); });
        return;
    }
}

- (void)nearbyPlacesForCoordinate:(CLLocationCoordinate2D)coordinate
                          keyword:(NSString *)keyword
                       completion:(AJMapPlacesCompletion)completion {
    if (completion == nil) return;
    NSString *trimmedKeyword = [keyword stringByTrimmingCharactersInSet:
        [NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (!CLLocationCoordinate2DIsValid(coordinate)) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeInvalidCoordinate, @"坐标无效", nil)); });
        return;
    }
    if (trimmedKeyword.length == 0) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchFailed, @"附近 POI 关键词为空", nil)); });
        return;
    }
    if (!self.started) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeNotConfigured, @"百度地图 SDK 尚未启动", nil)); });
        return;
    }
    if (self.activeGeoSearch != nil || self.activePoiSearch != nil) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchInProgress, @"地图搜索正在进行中", nil)); });
        return;
    }
    BMKPoiSearch *search = [BMKPoiSearch new];
    search.delegate = self;
    self.activePoiSearch = search;
    BMKPOINearbySearchOption *option = [BMKPOINearbySearchOption new];
    option.keywords = @[trimmedKeyword];
    option.location = coordinate;
    option.radius = 1000;
    option.isRadiusLimit = YES;
    option.pageIndex = 0;
    option.pageSize = 20;
    option.extensionsAdcode = YES;
    objc_setAssociatedObject(search, @selector(nearbyPlacesForCoordinate:keyword:completion:), [completion copy], OBJC_ASSOCIATION_COPY_NONATOMIC);
    BOOL accepted = [search poiSearchNearBy:option];
    if (!accepted) {
        self.activePoiSearch = nil;
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchFailed, @"百度附近 POI 请求失败", nil)); });
        return;
    }
}

#pragma mark - SDK delegates

- (void)onGetPermissionState:(int)iError {
    if (iError == E_PERMISSIONCHECK_OK) return;
    self.started = NO;
    NSError *underlying = [NSError errorWithDomain:@"com.baidu.map" code:iError userInfo:nil];
    NSError *error = AJBDError(AJMapErrorCodeProviderStartFailed, @"百度地图 API Key 鉴权失败", underlying);
    AJBDOnMain(^{ [self.delegate mapProviderDidStart:self error:error]; });
}

- (void)onGetNetworkState:(int)iError {
    if (iError != 0) {
        NSError *error = [NSError errorWithDomain:@"com.baidu.map" code:iError userInfo:nil];
        AJBDOnMain(^{ [self.delegate mapProvider:self didFailLocationWithError:error]; });
    }
}

- (void)onCheckPermissionState:(BMKLocationAuthErrorCode)iError {
    if (iError == BMKLocationAuthErrorSuccess) return;
    NSError *underlying = [NSError errorWithDomain:@"com.baidu.location" code:iError userInfo:nil];
    AJMapErrorCode code = iError == BMKLocationAuthErrorFailed
        ? AJMapErrorCodeInvalidAPIKey : AJMapErrorCodeLocationAuthorizationFailed;
    [self notifyLocationFailure:AJBDError(code, @"百度定位 SDK 鉴权失败", underlying)];
}

- (void)BMKLocationManager:(BMKLocationManager *)manager
      didUpdateLocation:(BMKLocation *)location
                  orError:(NSError *)error {
    if (error != nil) {
        [self notifyLocationFailure:[self normalizedLocationError:error]];
        return;
    }
    AJMapLocationResult *result = AJBDLocationResult(location);
    if (result != nil) [self notifyLocation:result];
}

- (void)BMKLocationManager:(BMKLocationManager *)manager didFailWithError:(NSError *)error {
    [self notifyLocationFailure:[self normalizedLocationError:error]];
}

- (void)BMKLocationManagerDidChangeAuthorization:(BMKLocationManager *)manager {
    AJMapAuthorizationStatus status = [self authorizationStatusForManager:manager];
    AJMapAccuracyAuthorization accuracy = [self accuracyAuthorizationForManager:manager];
    AJBDOnMain(^{ [self.delegate mapProvider:self didChangeAuthorization:status accuracy:accuracy]; });
}

- (void)BMKLocationManager:(BMKLocationManager *)manager
doRequestAlwaysAuthorization:(CLLocationManager *)locationManager {
    if ([locationManager respondsToSelector:@selector(requestAlwaysAuthorization)]) {
        [locationManager requestAlwaysAuthorization];
    }
}

- (void)onGetReverseGeoCodeResult:(BMKGeoCodeSearch *)searcher
                            result:(BMKReverseGeoCodeSearchResult *)result
                         errorCode:(BMKSearchErrorCode)errorCode {
    if (searcher != self.activeGeoSearch) return;
    NSInteger kind = self.activeGeoRequestKind;
    self.activeGeoSearch = nil;
    self.activeGeoRequestKind = AJBDGeoRequestKindNone;
    NSError *error = [self normalizedSearchError:errorCode underlying:nil];
    if (kind == AJBDGeoRequestKindCity) {
        AJMapCityCompletion completion = objc_getAssociatedObject(searcher, @selector(cityForCoordinate:completion:));
        if (completion == nil) return;
        if (error != nil || result == nil) {
            AJBDOnMain(^{ completion(nil, error ?: AJBDError(AJMapErrorCodeSearchResultNotFound, @"未找到城市信息", nil)); });
            return;
        }
        NSMutableDictionary *cityInfo = [NSMutableDictionary dictionary];
        if (result.addressDetail.city.length > 0) cityInfo[@"city"] = result.addressDetail.city;
        if (result.addressDetail.district.length > 0) cityInfo[@"district"] = result.addressDetail.district;
        if (result.addressDetail.adCode.length > 0) cityInfo[@"adcode"] = result.addressDetail.adCode;
        if (result.address.length > 0) cityInfo[@"address"] = result.address;
        AJBDOnMain(^{ completion(cityInfo, nil); });
        return;
    }
    AJMapPlacesCompletion completion = objc_getAssociatedObject(searcher, @selector(placesForCoordinate:completion:));
    if (completion == nil) return;
    if (error != nil || result == nil) {
        AJBDOnMain(^{ completion(nil, error ?: AJBDError(AJMapErrorCodeSearchResultNotFound, @"附近没有可用 POI", nil)); });
        return;
    }
    NSMutableArray *places = [NSMutableArray array];
    for (BMKPoiInfo *info in result.poiList) {
        AJMapPlace *place = AJBDPlace(info);
        if (place != nil) [places addObject:place];
    }
    if (places.count == 0) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchResultNotFound, @"附近没有可用 POI", nil)); });
    } else {
        AJBDOnMain(^{ completion(places, nil); });
    }
}

- (void)onGetPoiResult:(BMKPoiSearch *)searcher
                result:(BMKPOISearchResult *)poiResult
             errorCode:(BMKSearchErrorCode)errorCode {
    if (searcher != self.activePoiSearch) return;
    self.activePoiSearch = nil;
    AJMapPlacesCompletion completion = objc_getAssociatedObject(searcher, @selector(nearbyPlacesForCoordinate:keyword:completion:));
    if (completion == nil) return;
    NSError *error = [self normalizedSearchError:errorCode underlying:nil];
    if (error != nil || poiResult == nil) {
        AJBDOnMain(^{ completion(nil, error ?: AJBDError(AJMapErrorCodeSearchResultNotFound, @"未找到附近 POI", nil)); });
        return;
    }
    NSMutableArray *places = [NSMutableArray array];
    for (BMKPoiInfo *info in poiResult.poiInfoList) {
        AJMapPlace *place = AJBDPlace(info);
        if (place != nil) [places addObject:place];
    }
    if (places.count == 0) {
        AJBDOnMain(^{ completion(nil, AJBDError(AJMapErrorCodeSearchResultNotFound, @"未找到附近 POI", nil)); });
    } else {
        AJBDOnMain(^{ completion(places, nil); });
    }
}

#pragma mark - Internal helpers

- (AJMapAuthorizationStatus)authorizationStatusForManager:(BMKLocationManager *)manager {
    switch ([manager authorizationStatus]) {
        case kCLAuthorizationStatusRestricted: return AJMapAuthorizationStatusRestricted;
        case kCLAuthorizationStatusDenied: return AJMapAuthorizationStatusDenied;
        case kCLAuthorizationStatusAuthorizedAlways: return AJMapAuthorizationStatusAuthorizedAlways;
        case kCLAuthorizationStatusAuthorizedWhenInUse: return AJMapAuthorizationStatusAuthorizedWhenInUse;
        case kCLAuthorizationStatusNotDetermined:
        default: return AJMapAuthorizationStatusNotDetermined;
    }
}

- (AJMapAccuracyAuthorization)accuracyAuthorizationForManager:(BMKLocationManager *)manager {
    if (@available(iOS 14.0, *)) {
        return manager.accuracyAuthorization == BMKLAccuracyAuthorizationFullAccuracy
            ? AJMapAccuracyAuthorizationFull : AJMapAccuracyAuthorizationReduced;
    }
    return AJMapAccuracyAuthorizationFull;
}

- (NSError *)normalizedLocationError:(NSError *)error {
    if (error == nil) return AJBDError(AJMapErrorCodeSearchFailed, @"百度定位失败", nil);
    AJMapErrorCode code = error.code == BMKLocationErrorDenied
        ? AJMapErrorCodeLocationAuthorizationFailed : AJMapErrorCodeSearchFailed;
    return AJBDError(code, @"百度定位失败", error);
}

- (NSError *)normalizedSearchError:(BMKSearchErrorCode)errorCode underlying:(NSError *)underlying {
    if (errorCode == BMK_SEARCH_NO_ERROR) return nil;
    AJMapErrorCode code = errorCode == BMK_SEARCH_RESULT_NOT_FOUND
        ? AJMapErrorCodeSearchResultNotFound
        : (errorCode == BMK_SEARCH_KEY_ERROR || errorCode == BMK_SEARCH_SERVER_NO_PERMISSIONS
           ? AJMapErrorCodeInvalidAPIKey : AJMapErrorCodeSearchFailed);
    NSError *source = underlying ?: [NSError errorWithDomain:@"com.baidu.search" code:errorCode userInfo:nil];
    return AJBDError(code, @"百度地图搜索失败", source);
}

- (void)notifyLocation:(AJMapLocationResult *)location {
    AJBDOnMain(^{
        if (self.locationHandler != nil) self.locationHandler(location);
        [self.delegate mapProvider:self didUpdateLocation:location];
    });
}

- (void)notifyLocationFailure:(NSError *)error {
    AJBDOnMain(^{ [self.delegate mapProvider:self didFailLocationWithError:error]; });
}

@end
