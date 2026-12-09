#import "AJMapManager.h"
#import <Network/Network.h>
#import "AJMapCoordinateConverter.h"
#import "AJMapServiceArea.h"

static NSString *const AJMapDefaultStyleName = @"haji_baidu_map_style";
static NSString *const AJMapPrecisePurposeKey = @"AJMapManagerPreciseLocation";

@interface AJMapManager ()
// 管理器负责业务编排。SDK 对象和 SDK 专用错误都封装在 AJMapProvider 后面，
// 这里的属性只保存统一后的状态。
- (void)presentNavigationChoicesFromViewController:(UIViewController *)viewController
                                          latitude:(double)latitude
                                         longitude:(double)longitude
                                       addressName:(NSString *)addressName;
@property(nonatomic, strong, readwrite, nullable) id<AJMapProvider> provider;
@property(nonatomic, strong, readwrite, nullable) id<AJMapResourceProvider> resourceProvider;
@property(nonatomic, strong, readwrite, nullable) id<AJMapLogger> logger;
@property(nonatomic, strong) CLLocationManager *authorizationManager;
@property(nonatomic, strong) AJMapServiceArea *serviceArea;
@property(nonatomic, strong, readwrite, nullable) AJMapLocationResult *locationResult;
@property(nonatomic, assign, readwrite) CLLocationCoordinate2D location;
@property(nonatomic, copy, readwrite) NSString *city;
@property(nonatomic, copy, readwrite) NSString *district;
@property(nonatomic, copy, readwrite) NSString *adcode;
@property(nonatomic, copy, readwrite) NSString *locationAddress;
@property(nonatomic, assign, readwrite) AJMapAuthorizationStatus authorizationStatus;
@property(nonatomic, assign, readwrite) AJMapAccuracyAuthorization accuracyAuthorization;
@property(nonatomic, assign, readwrite, getter=isConfigured) BOOL configured;
@property(nonatomic, strong)
    NSMutableDictionary<NSUUID *, AJMapAuthorizationChangeHandler> *authorizationObservers;
@property(nonatomic, strong) nw_path_monitor_t networkMonitor;
@property(nonatomic, strong) dispatch_queue_t networkMonitorQueue;
@end

@implementation AJMapManager
// 共享实例会刻意在没有 Provider 的情况下创建。依赖注入是独立的显式步骤，
// 因此创建对象或读取属性不会启动地图 SDK。
+ (instancetype)sharedManager {
  static AJMapManager *manager;
  static dispatch_once_t onceToken;
  dispatch_once(&onceToken, ^{
    manager = [[AJMapManager alloc] initWithProvider:nil resourceProvider:nil logger:nil];
  });
  return manager;
}
+ (void)configureSharedWithProvider:(id<AJMapProvider>)provider
                   resourceProvider:(id<AJMapResourceProvider>)resourceProvider
                             logger:(id<AJMapLogger>)logger {
  AJMapManager *manager = [self sharedManager];
  // 同步一次性依赖安装，避免并发启动流程在配置开始后替换适配器。
  @synchronized(manager) {
    NSAssert(!manager.configured, @"共享地图管理器必须在 configure 前注入依赖");
    manager.provider = provider;
    manager.resourceProvider = resourceProvider;
    manager.logger = logger;
    provider.delegate = manager;
    provider.mapStyleName = manager.mapStyleName;
  }
}

- (instancetype)initWithProvider:(id<AJMapProvider>)provider
                resourceProvider:(id<AJMapResourceProvider>)resourceProvider
                          logger:(id<AJMapLogger>)logger {
  self = [super init];
  if (self) {
    _provider = provider;
    _resourceProvider = resourceProvider;
    _logger = logger;
    // CLLocationManager 必须在主线程创建和使用。它的 Delegate 回调由
    // publishAuthorizationStatus: 统一处理。
    _authorizationManager = [[CLLocationManager alloc] init];
    _authorizationManager.delegate = self;
    _serviceArea = [[AJMapServiceArea alloc] init];
    _authorizationObservers = [NSMutableDictionary dictionary];
    _networkMonitor = nw_path_monitor_create();
    _networkMonitorQueue =
        dispatch_queue_create("com.hajime.ajmapmanager.network", DISPATCH_QUEUE_SERIAL);
    _privacyAgreed = YES;
    _mapStyleName = [AJMapDefaultStyleName copy];
    _city = @"";
    _district = @"";
    _adcode = @"";
    _locationAddress = @"";
    _location = kCLLocationCoordinate2DInvalid;
    _authorizationStatus = [self mapAuthorizationStatus:_authorizationManager.authorizationStatus];
    _accuracyAuthorization =
        [self mapAccuracyAuthorization:_authorizationManager.accuracyAuthorization];
    if (provider) {
      provider.delegate = self;
      provider.mapStyleName = _mapStyleName;
    }
  }
  return self;
}

- (void)setMapStyleName:(NSString *)mapStyleName {
  NSString *value = [mapStyleName
      stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  if (!value.length) return;
  _mapStyleName = [value copy];
  self.provider.mapStyleName = value;
}
- (void)setPrivacyAgreed:(BOOL)agreed {
  _privacyAgreed = agreed;
  [self.provider setPrivacyAgreed:agreed];
}
- (BOOL)configureWithAPIKey:(NSString *)apiKey error:(NSError **)error {
  NSString *key =
      [apiKey stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
  if (!key.length) {
    if (error)
      *error = [self errorWithCode:AJMapErrorCodeInvalidAPIKey
                       description:@"地图 API Key 不能为空"];
    return NO;
  }
  if (!self.provider) {
    if (error)
      *error = [self errorWithCode:AJMapErrorCodeNotConfigured description:@"未注入地图 Provider"];
    return NO;
  }
  // 在启动前转发地图样式，使 Provider 创建第一个 SDK 地图视图时即可应用样式。
  self.provider.mapStyleName = self.mapStyleName;
  NSError *providerError = nil;
  BOOL started = [self.provider startWithAPIKey:key
                                  privacyAgreed:self.privacyAgreed
                                          error:&providerError];
  self.configured = started;
  // 部分 SDK 会单独执行在线授权检查。地图 SDK 的启动结果与该检查保持独立，
  // 仅在网络恢复后重试授权检查。
  if (started) [self startNetworkRecoveryMonitoring];
  if (!started && error)
    *error = providerError
                 ?: [self errorWithCode:AJMapErrorCodeProviderStartFailed
                            description:@"地图 Provider 启动失败"];
  return started;
}
- (void)requestWhenInUseAuthorization {
  if (self.authorizationManager.authorizationStatus == kCLAuthorizationStatusNotDetermined)
    [self.authorizationManager requestWhenInUseAuthorization];
}
- (void)requestAlwaysAuthorization {
  CLAuthorizationStatus status = self.authorizationManager.authorizationStatus;
  if (status == kCLAuthorizationStatusNotDetermined ||
      status == kCLAuthorizationStatusAuthorizedWhenInUse)
    [self.authorizationManager requestAlwaysAuthorization];
}
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(NSString *)purposeKey
                                                     completion:
                                                         (void (^)(NSError *_Nullable))completion {
  if (self.authorizationManager.accuracyAuthorization != CLAccuracyAuthorizationReducedAccuracy) {
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(nil);
    });
    return;
  }
  [self.authorizationManager
      requestTemporaryFullAccuracyAuthorizationWithPurposeKey:purposeKey.length
                                                                  ? purposeKey
                                                                  : AJMapPrecisePurposeKey
                                                   completion:^(NSError *_Nullable error) {
                                                     dispatch_async(dispatch_get_main_queue(), ^{
                                                       completion(error);
                                                     });
                                                   }];
}
- (NSUUID *)addAuthorizationObserver:(AJMapAuthorizationChangeHandler)handler {
  NSUUID *token = [NSUUID UUID];
  if (handler) self.authorizationObservers[token] = [handler copy];
  return token;
}
- (void)removeAuthorizationObserver:(NSUUID *)token {
  if (token) [self.authorizationObservers removeObjectForKey:token];
}
- (void)startLocation {
  if (!self.configured) {
    [self logError:[self errorWithCode:AJMapErrorCodeNotConfigured description:@"地图引擎尚未配置"]
           context:@"startLocation"];
    return;
  }
  [self.provider startLocation];
}
- (void)stopLocation {
  [self.provider stopLocation];
}
- (void)retryLocationAuthorizationIfNeeded {
  [self.provider retryLocationAuthorizationIfNeeded];
}
- (void)startNetworkRecoveryMonitoring {
  if (!self.networkMonitor) return;
  // 通过 Network.framework 的 C API 使用网络监测，因为 NWPathMonitor 是 Swift 封装。
  // 监测器只触发 Provider 重试，不会自行开始定位更新。
  __weak typeof(self) weakSelf = self;
  nw_path_monitor_set_update_handler(self.networkMonitor, ^(nw_path_t path) {
    if (nw_path_get_status(path) != nw_path_status_satisfied) return;
    dispatch_async(dispatch_get_main_queue(), ^{
      [weakSelf retryLocationAuthorizationIfNeeded];
    });
  });
  nw_path_monitor_set_queue(self.networkMonitor, self.networkMonitorQueue);
  nw_path_monitor_start(self.networkMonitor);
}
- (void)requestSingleLocationForceRefresh:(BOOL)forceRefresh
                               completion:(AJMapLocationCompletion)completion {
  if (!self.configured) {
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(nil, [self errorWithCode:AJMapErrorCodeNotConfigured
                              description:@"地图引擎尚未配置"]);
    });
    return;
  }
  // Provider 回调可能来自 SDK 队列。updateLocation: 和完成回调包装会将公开回调契约
  // 恢复为在主线程执行。
  [self.provider requestSingleLocationForceRefresh:forceRefresh
                                        completion:^(AJMapLocationResult *_Nullable location,
                                                     NSError *_Nullable error) {
                                          if (location) [self updateLocation:location];
                                          dispatch_async(dispatch_get_main_queue(), ^{
                                            completion(location, error);
                                          });
                                        }];
}
- (UIView *)createMapViewWithFrame:(CGRect)frame error:(NSError **)error {
  if (!self.configured) {
    if (error)
      *error = [self errorWithCode:AJMapErrorCodeNotConfigured description:@"地图引擎尚未配置"];
    return nil;
  }
  return [self.provider mapViewWithFrame:frame error:error];
}
- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate
                            title:(NSString *)title
                         subtitle:(NSString *)subtitle
                        toMapView:(UIView *)mapView {
  if (self.configured && mapView && AJMapIsValidCoordinate(coordinate))
    [self.provider addAnnotationAtCoordinate:coordinate
                                       title:title
                                    subtitle:subtitle
                                   toMapView:mapView];
}
- (void)moveMapView:(UIView *)mapView
       toCoordinate:(CLLocationCoordinate2D)coordinate
           animated:(BOOL)animated {
  if (self.configured && mapView && AJMapIsValidCoordinate(coordinate))
    [self.provider moveMapView:mapView toCoordinate:coordinate animated:animated];
}
- (void)cityForCoordinate:(CLLocationCoordinate2D)coordinate
               completion:(AJMapCityCompletion)completion {
  if (!self.configured || !self.provider) {
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(nil, [self errorWithCode:AJMapErrorCodeNotConfigured
                              description:@"地图引擎尚未配置"]);
    });
    return;
  }
  [self.provider cityForCoordinate:coordinate
                        completion:^(NSDictionary *_Nullable info, NSError *_Nullable error) {
                          dispatch_async(dispatch_get_main_queue(), ^{
                            if (info) {
                              self.city = info[@"city"] ?: @"";
                              self.district = info[@"district"] ?: @"";
                              self.adcode = info[@"adcode"] ?: @"";
                            }
                            completion(info, error);
                          });
                        }];
}
- (void)placesForCoordinate:(CLLocationCoordinate2D)coordinate
                 completion:(AJMapPlacesCompletion)completion {
  if (!self.configured || !self.provider) {
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(nil, [self errorWithCode:AJMapErrorCodeNotConfigured
                              description:@"地图引擎尚未配置"]);
    });
    return;
  }
  [self.provider
      placesForCoordinate:coordinate
               completion:^(NSArray<AJMapPlace *> *_Nullable places, NSError *_Nullable error) {
                 dispatch_async(dispatch_get_main_queue(), ^{
                   completion(places, error);
                 });
               }];
}
- (void)nearbyPlacesForCoordinate:(CLLocationCoordinate2D)coordinate
                          keyword:(NSString *)keyword
                       completion:(AJMapPlacesCompletion)completion {
  if (!self.configured || !self.provider) {
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(nil, [self errorWithCode:AJMapErrorCodeNotConfigured
                              description:@"地图引擎尚未配置"]);
    });
    return;
  }
  [self.provider nearbyPlacesForCoordinate:coordinate
                                   keyword:keyword
                                completion:^(NSArray<AJMapPlace *> *_Nullable places,
                                             NSError *_Nullable error) {
                                  dispatch_async(dispatch_get_main_queue(), ^{
                                    completion(places, error);
                                  });
                                }];
}
- (void)loadCoordinateAreaWithCompletion:(AJMapAreaLoadCompletion)completion {
  NSURL *url = nil;
  if ([self.resourceProvider respondsToSelector:@selector(coordinateAreaURL)])
    url = [self.resourceProvider coordinateAreaURL];
  if (!url) {
    dispatch_async(dispatch_get_main_queue(), ^{
      completion([self errorWithCode:AJMapErrorCodeResourceNotFound
                         description:@"未提供服务区域文件"]);
    });
    return;
  }
  // 服务区域对象负责自己的串行队列，并始终在主线程发送回调。
  [self.serviceArea loadFromURL:url completion:completion];
}
- (void)isCoordinateOutsideServiceArea:(CLLocationCoordinate2D)coordinate
                            completion:(void (^)(BOOL))completion {
  [self.serviceArea isCoordinateOutside:coordinate completion:completion];
}
- (void)bd09ToGcj02:(CLLocationCoordinate2D)coordinate
         completion:(void (^)(CLLocationCoordinate2D))completion {
  CLLocationCoordinate2D result = AJMapBD09ToGCJ02(coordinate);
  dispatch_async(dispatch_get_main_queue(), ^{
    completion(result);
  });
}

- (void)mapProvider:(id)provider didUpdateLocation:(AJMapLocationResult *)location {
  [self updateLocation:location];
}
- (void)mapProvider:(id)provider
    didChangeAuthorization:(AJMapAuthorizationStatus)status
                  accuracy:(AJMapAccuracyAuthorization)accuracy {
  [self publishAuthorizationStatus:status accuracy:accuracy];
}
- (void)mapProviderDidStart:(id)provider error:(NSError *)error {
  if (error) [self logError:error context:@"provider.start"];
}
- (void)mapProvider:(id)provider didFailLocationWithError:(NSError *)error {
  [self logError:error context:@"location"];
}
- (void)updateLocation:(AJMapLocationResult *)location {
  if (![NSThread isMainThread]) {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
      [weakSelf updateLocation:location];
    });
    return;
  }
  // 所有公开状态和观察者回调都在主线程处理，避免 UI 读取到尚未更新完成的城市或地址字段。
  self.locationResult = [location copy];
  self.location = location.coordinate;
  self.locationAddress = location.address ?: @"";
  if (self.currentLocationHandler) self.currentLocationHandler([location copy]);
}
- (void)locationManagerDidChangeAuthorization:(CLLocationManager *)manager {
  [self publishAuthorizationStatus:[self mapAuthorizationStatus:manager.authorizationStatus]
                          accuracy:[self mapAccuracyAuthorization:manager.accuracyAuthorization]];
}
- (void)publishAuthorizationStatus:(AJMapAuthorizationStatus)status
                          accuracy:(AJMapAccuracyAuthorization)accuracy {
  if (![NSThread isMainThread]) {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
      [weakSelf publishAuthorizationStatus:status accuracy:accuracy];
    });
    return;
  }
  // 调用 block 前通过 allValues 复制观察者列表；观察者可以在回调中移除自己。
  self.authorizationStatus = status;
  self.accuracyAuthorization = accuracy;
  for (AJMapAuthorizationChangeHandler handler in self.authorizationObservers.allValues)
    handler(status, accuracy);
}
- (AJMapAuthorizationStatus)mapAuthorizationStatus:(CLAuthorizationStatus)status {
  switch (status) {
    case kCLAuthorizationStatusRestricted:
      return AJMapAuthorizationStatusRestricted;
    case kCLAuthorizationStatusDenied:
      return AJMapAuthorizationStatusDenied;
    case kCLAuthorizationStatusAuthorizedWhenInUse:
      return AJMapAuthorizationStatusAuthorizedWhenInUse;
    case kCLAuthorizationStatusAuthorizedAlways:
      return AJMapAuthorizationStatusAuthorizedAlways;
    default:
      return AJMapAuthorizationStatusNotDetermined;
  }
}
- (AJMapAccuracyAuthorization)mapAccuracyAuthorization:(CLAccuracyAuthorization)accuracy {
  return accuracy == CLAccuracyAuthorizationFullAccuracy ? AJMapAccuracyAuthorizationFull
                                                         : AJMapAccuracyAuthorizationReduced;
}
- (NSError *)errorWithCode:(AJMapErrorCode)code description:(NSString *)description {
  return [NSError errorWithDomain:AJMapErrorDomain
                             code:code
                         userInfo:@{NSLocalizedDescriptionKey : description}];
}
- (void)logError:(NSError *)error context:(NSString *)context {
  if ([self.logger respondsToSelector:@selector(logMapError:context:)])
    [self.logger logMapError:error context:context];
}

+ (void)presentNavigationChoicesFromViewController:(UIViewController *)viewController
                                          latitude:(double)latitude
                                         longitude:(double)longitude
                                       addressName:(NSString *)addressName {
  [[self sharedManager] presentNavigationChoicesFromViewController:viewController
                                                          latitude:latitude
                                                         longitude:longitude
                                                       addressName:addressName];
}

- (void)presentNavigationChoicesFromViewController:(UIViewController *)viewController
                                          latitude:(double)latitude
                                         longitude:(double)longitude
                                       addressName:(NSString *)addressName {
  if (!viewController) return;
  UIAlertController *alert =
      [UIAlertController alertControllerWithTitle:@"选择导航"
                                          message:nil
                                   preferredStyle:UIAlertControllerStyleActionSheet];
  CLLocationCoordinate2D bd09 = CLLocationCoordinate2DMake(latitude, longitude);
  // 构造 Apple、高德、腾讯目的地 URL 前先转换百度坐标；百度 URL 保留原始 BD-09 值。
  CLLocationCoordinate2D gcj02 = AJMapBD09ToGCJ02(bd09);
  NSString *source = ([self.resourceProvider respondsToSelector:@selector(applicationScheme)]
                          ? [self.resourceProvider applicationScheme]
                          : nil)
                         ?: @"AJMapManager";
  [alert addAction:[UIAlertAction actionWithTitle:@"Apple 地图"
                                            style:UIAlertActionStyleDefault
                                          handler:^(__unused UIAlertAction *action) {
                                            MKMapItem *item = [[MKMapItem alloc]
                                                initWithPlacemark:[[MKPlacemark alloc]
                                                                      initWithCoordinate:gcj02]];
                                            item.name = addressName;
                                            [item openInMapsWithLaunchOptions:@{
                                              MKLaunchOptionsDirectionsModeKey :
                                                  MKLaunchOptionsDirectionsModeDriving
                                            }];
                                          }]];
  NSArray<NSDictionary *> *schemes = @[
    @{
      @"title" : @"高德地图",
      @"scheme" : @"iosamap://",
      @"url" : [NSString
          stringWithFormat:
              @"iosamap://path?sourceApplication=%@&dlat=%.8f&dlon=%.8f&dname=%@&dev=0&t=0",
              [source stringByAddingPercentEncodingWithAllowedCharacters:
                          NSCharacterSet.URLQueryAllowedCharacterSet],
              gcj02.latitude, gcj02.longitude,
              [addressName stringByAddingPercentEncodingWithAllowedCharacters:
                               NSCharacterSet.URLQueryAllowedCharacterSet]]
    },
    @{
      @"title" : @"百度地图",
      @"scheme" : @"baidumap://",
      @"url" : [NSString
          stringWithFormat:@"baidumap://map/"
                           @"direction?destination=name:%@|latlng:%.8f,%.8f&mode=driving&coord_"
                           @"type=bd09ll&src=%@",
                           [addressName stringByAddingPercentEncodingWithAllowedCharacters:
                                            NSCharacterSet.URLQueryAllowedCharacterSet],
                           latitude, longitude,
                           [source stringByAddingPercentEncodingWithAllowedCharacters:
                                       NSCharacterSet.URLQueryAllowedCharacterSet]]
    },
    @{
      @"title" : @"腾讯地图",
      @"scheme" : @"qqmap://",
      @"url" : [NSString
          stringWithFormat:
              @"qqmap://map/"
              @"routeplan?type=drive&from=我的位置&to=%@&tolat=%.8f&tolng=%.8f&referer=%@",
              [addressName stringByAddingPercentEncodingWithAllowedCharacters:
                               NSCharacterSet.URLQueryAllowedCharacterSet],
              gcj02.latitude, gcj02.longitude,
              [source stringByAddingPercentEncodingWithAllowedCharacters:
                          NSCharacterSet.URLQueryAllowedCharacterSet]]
    }
  ];
  for (NSDictionary *item in schemes) {
    NSURL *probe = [NSURL URLWithString:item[@"scheme"]];
    NSURL *destination = [NSURL URLWithString:item[@"url"]];
    if (!probe || !destination || ![[UIApplication sharedApplication] canOpenURL:probe]) continue;
    [alert addAction:[UIAlertAction actionWithTitle:item[@"title"]
                                              style:UIAlertActionStyleDefault
                                            handler:^(__unused UIAlertAction *action) {
                                              [[UIApplication sharedApplication] openURL:destination
                                                                                 options:@{}
                                                                       completionHandler:nil];
                                            }]];
  }
  [alert addAction:[UIAlertAction actionWithTitle:@"取消"
                                            style:UIAlertActionStyleCancel
                                          handler:nil]];
  if (alert.popoverPresentationController) {
    alert.popoverPresentationController.sourceView = viewController.view;
    alert.popoverPresentationController.sourceRect = CGRectMake(
        CGRectGetMidX(viewController.view.bounds), CGRectGetMidY(viewController.view.bounds), 1, 1);
  }
  [viewController presentViewController:alert animated:YES completion:nil];
}
@end
