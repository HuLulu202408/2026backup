#import <CoreLocation/CoreLocation.h>
#import <MapKit/MapKit.h>
#import <UIKit/UIKit.h>
#import <AJMapManager/AJMapModels.h>
#import <AJMapManager/AJMapProvider.h>
#import <AJMapManager/AJMapResourceProvider.h>

NS_ASSUME_NONNULL_BEGIN

/// 系统定位权限或精度授权发生变化时调用的观察者。
/// 通知在主线程发送，并持续到移除 token 为止。
typedef void (^AJMapAuthorizationChangeHandler)(AJMapAuthorizationStatus status,
                                                AJMapAccuracyAuthorization accuracy);
/// 服务区域资源加载完成回调。error 为 nil 表示成功。
typedef void (^AJMapAreaLoadCompletion)(NSError *_Nullable error);

/// 对应 HAJMapEngine、HAJBDMapProvider 和 HAJMapAdapter 的 SDK 无关门面。
///
/// 配置前注入具体的 `AJMapProvider`。管理器不会延迟创建 Provider，因此创建管理器或读取其
/// 属性不会启动地图 SDK。权限、地图视图和导航 API 必须在主线程调用；定位、搜索和区域
/// 判断完成回调也会在主线程发送。
@interface AJMapManager : NSObject <CLLocationManagerDelegate, AJMapProviderDelegate>
/// 返回进程级共享管理器。在调用 `configureSharedWithProvider:resourceProvider:logger:` 前，
/// 管理器不会持有 Provider。
+ (instancetype)sharedManager;
/// 创建独立配置的管理器，适合测试或多个地图场景。
- (instancetype)initWithProvider:(nullable id<AJMapProvider>)provider
                resourceProvider:(nullable id<AJMapResourceProvider>)resourceProvider
                          logger:(nullable id<AJMapLogger>)logger NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// 管理器持有的具体 SDK 适配器。共享管理器未配置时为 nil。
@property(nonatomic, strong, readonly, nullable) id<AJMapProvider> provider;
/// 管理器生命周期内持有的宿主资源对象。
@property(nonatomic, strong, readonly, nullable) id<AJMapResourceProvider> resourceProvider;
/// 管理器生命周期内持有的可选宿主日志接收对象。
@property(nonatomic, strong, readonly, nullable) id<AJMapLogger> logger;
/// 创建地图视图前转发给 Provider 的地图样式资源名称。
@property(nonatomic, copy, nullable) NSString *mapStyleName;
/// 启动及变更时转发给 Provider 的隐私同意状态。
@property(nonatomic, assign) BOOL privacyAgreed;
/// 仅当 Provider 启动成功后才为 YES。
@property(nonatomic, assign, readonly, getter=isConfigured) BOOL configured;
/// 最近一次统一格式的定位结果。首次成功更新前为 nil。
@property(nonatomic, strong, readonly, nullable) AJMapLocationResult *locationResult;
/// 最近一次定位坐标，初始值为 `kCLLocationCoordinate2DInvalid`。
@property(nonatomic, assign, readonly) CLLocationCoordinate2D location;
/// 最近一次逆地理编码得到的城市信息。
@property(nonatomic, copy, readonly) NSString *city;
/// 最近一次逆地理编码得到的区域信息。
@property(nonatomic, copy, readonly) NSString *district;
/// 最近一次逆地理编码得到的行政区划编码。
@property(nonatomic, copy, readonly) NSString *adcode;
/// 最近一次格式化地址；不可用时为空字符串。
@property(nonatomic, copy, readonly) NSString *locationAddress;
/// 当前系统定位授权状态。
@property(nonatomic, assign, readonly) AJMapAuthorizationStatus authorizationStatus;
/// 当前系统降低精度或精确定位状态。
@property(nonatomic, assign, readonly) AJMapAccuracyAuthorization accuracyAuthorization;
/// 表示是否已获得“使用期间”或“始终”定位授权的便捷标志。
@property(nonatomic, assign, readonly, getter=isLocationAuthorized) BOOL locationAuthorized;
/// 表示是否已获得精确定位授权的便捷标志。
@property(nonatomic, assign, readonly, getter=hasPreciseLocationAuthorization)
    BOOL preciseLocationAuthorized;
/// 可选的持续定位回调。管理器会持有此 block，因此调用方应弱引用控制器，避免循环引用。
@property(nonatomic, copy, nullable) void (^currentLocationHandler)(AJMapLocationResult *location);

/// 为进程级实例安装依赖。应在 App 启动时、`configureWithAPIKey:error:` 之前调用一次。
/// 配置完成后再次调用会触发断言。
+ (void)configureSharedWithProvider:(id<AJMapProvider>)provider
                   resourceProvider:(nullable id<AJMapResourceProvider>)resourceProvider
                             logger:(nullable id<AJMapLogger>)logger;

/// 使用 API Key 启动已注入的 Provider。启动是显式的，幂等性由 Provider 保证；失败时不会
/// 自动创建新的 Provider。
- (BOOL)configureWithAPIKey:(NSString *)apiKey error:(NSError *_Nullable *_Nullable)error;
/// 更新 Provider 的隐私同意状态。配置前调用也是安全的。
- (void)setPrivacyAgreed:(BOOL)agreed;
/// 当前状态未确定时请求前台定位权限。
- (void)requestWhenInUseAuthorization;
/// 当前状态允许升级时请求始终定位权限。
- (void)requestAlwaysAuthorization;
/// 请求将降低精度定位临时升级为精确定位。
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(NSString *)purposeKey
                                                     completion:(void (^)(NSError *_Nullable error))
                                                                    completion;
/// 注册权限观察者，并返回用于移除观察者的 token。
- (NSUUID *)addAuthorizationObserver:(AJMapAuthorizationChangeHandler)handler;
/// 停止观察者接收后续权限变化。
- (void)removeAuthorizationObserver:(NSUUID *)token;

/// 开始 Provider 持续定位更新。要求管理器已配置成功。
- (void)startLocation;
/// 停止 Provider 持续定位更新。
- (void)stopLocation;
/// 之前网络失败后，重试 Provider 授权检查。
- (void)retryLocationAuthorizationIfNeeded;
/// 请求一次定位。forceRefresh=YES 时必须忽略 Provider 缓存数据。
- (void)requestSingleLocationForceRefresh:(BOOL)forceRefresh
                               completion:(AJMapLocationCompletion)completion;
/// 创建由 Provider 持有的抽象地图视图。配置未成功时返回 nil 并通过 error 返回错误。
- (nullable UIView *)createMapViewWithFrame:(CGRect)frame
                                      error:(NSError *_Nullable *_Nullable)error;
/// 向 Provider 创建的地图视图添加统一格式标注。
- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate
                            title:(nullable NSString *)title
                         subtitle:(nullable NSString *)subtitle
                        toMapView:(UIView *)mapView;
/// 移动 Provider 创建的地图视图镜头。
- (void)moveMapView:(UIView *)mapView
       toCoordinate:(CLLocationCoordinate2D)coordinate
           animated:(BOOL)animated;
/// 对坐标执行逆地理编码，并更新 `city`、`district` 和 `adcode`。
- (void)cityForCoordinate:(CLLocationCoordinate2D)coordinate
               completion:(AJMapCityCompletion)completion;
/// 搜索坐标周边的 POI。
- (void)placesForCoordinate:(CLLocationCoordinate2D)coordinate
                 completion:(AJMapPlacesCompletion)completion;
/// 按关键词搜索坐标周边的 POI。
- (void)nearbyPlacesForCoordinate:(CLLocationCoordinate2D)coordinate
                          keyword:(NSString *)keyword
                       completion:(AJMapPlacesCompletion)completion;
/// 加载 `resourceProvider` 提供的服务区域 URL。
- (void)loadCoordinateAreaWithCompletion:(AJMapAreaLoadCompletion)completion;
/// 判断 GCJ-02 坐标是否位于已加载服务区域之外。
- (void)isCoordinateOutsideServiceArea:(CLLocationCoordinate2D)coordinate
                            completion:(void (^)(BOOL outside))completion;
/// 异步将 BD-09 坐标转换为 GCJ-02，并在主线程回调队列返回结果。
- (void)bd09ToGcj02:(CLLocationCoordinate2D)coordinate
         completion:(void (^)(CLLocationCoordinate2D coordinate))completion;

/// 展示可用的 Apple、高德、百度和腾讯地图导航选项。输入坐标按 BD-09 解释，
/// 与当前百度 Provider 的约定一致。
+ (void)presentNavigationChoicesFromViewController:(UIViewController *)viewController
                                          latitude:(double)latitude
                                         longitude:(double)longitude
                                       addressName:(NSString *)addressName;
@end

NS_ASSUME_NONNULL_END
