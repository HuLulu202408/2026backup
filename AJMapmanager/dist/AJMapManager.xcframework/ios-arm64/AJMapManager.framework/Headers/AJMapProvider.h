#import <CoreLocation/CoreLocation.h>
#import <UIKit/UIKit.h>
#import <AJMapManager/AJMapModels.h>

NS_ASSUME_NONNULL_BEGIN

/// 接收具体地图 SDK 适配器生命周期和定位事件。
///
/// 实现方应在主线程调用这些方法。核心管理器也会在更新公开属性前，将定位和授权状态
/// 切换到主线程。
@protocol AJMapProviderDelegate <NSObject>
@optional
/// Provider 尝试启动 SDK 完成后调用。
- (void)mapProviderDidStart:(id)provider error:(nullable NSError *)error;
/// Provider 侧授权或精度状态变化时调用。
- (void)mapProvider:(id)provider
    didChangeAuthorization:(AJMapAuthorizationStatus)status
                  accuracy:(AJMapAccuracyAuthorization)accuracy;
/// 每次持续定位更新时调用。
- (void)mapProvider:(id)provider didUpdateLocation:(AJMapLocationResult *)location;
/// 持续定位或单次定位失败时调用。
- (void)mapProvider:(id)provider didFailLocationWithError:(NSError *)error;
@end

/// 单次定位请求完成回调。每个请求必须且只能回调一次，`AJMapManager` 会在主线程发送回调。
typedef void (^AJMapLocationCompletion)(AJMapLocationResult *_Nullable location,
                                        NSError *_Nullable error);
/// 坐标 POI 或附近 POI 搜索完成回调。发生错误时 `places` 为 nil。
typedef void (^AJMapPlacesCompletion)(NSArray<AJMapPlace *> *_Nullable places,
                                      NSError *_Nullable error);
/// 逆地理编码城市信息完成回调。字典包含 `city`、`district`、`adcode` 等统一键。
typedef void (^AJMapCityCompletion)(NSDictionary<NSString *, id> *_Nullable cityInfo,
                                    NSError *_Nullable error);

/// 具体地图或定位 SDK 的适配边界。
///
/// 静态库不会导入百度、高德或其他 SDK。宿主 App 应在集成 Target 中实现此协议，将 SDK
/// 对象和错误码转换为中立的 AJMap 模型。涉及 UIKit 或地图视图的 SDK 调用必须在主线程执行。
@protocol AJMapProvider <NSObject>
/// 弱引用事件接收者。适配器不能通过此属性持有管理器。
@property(nonatomic, weak, nullable) id<AJMapProviderDelegate> delegate;
/// 可选的持续定位接收 block，适用于偏好 block 而非 Delegate 的适配器。
@property(nonatomic, copy, nullable) void (^locationHandler)(AJMapLocationResult *location);
/// 配置新建地图视图时使用的资源名称。
@property(nonatomic, copy) NSString *mapStyleName;

/// 启动具体 SDK，并完成隐私同意和相关配置。
///
/// 此方法必须幂等。仅当 SDK 接受 Key 后返回 YES；同步启动失败时返回 NO 并填充 `error`。
/// 网络授权失败可以稍后通过 Delegate 上报。
- (BOOL)startWithAPIKey:(NSString *)apiKey
          privacyAgreed:(BOOL)privacyAgreed
                  error:(NSError *_Nullable *_Nullable)error;
/// 更新 SDK 隐私同意状态。可以在启动前或启动后调用。
- (void)setPrivacyAgreed:(BOOL)agreed;
/// 开始持续定位更新。启动或授权尚未完成时，适配器应忽略操作或上报授权错误。
- (void)startLocation;
/// 停止持续定位更新，并释放 SDK 定位活动。
- (void)stopLocation;
/// 上次网络失败后，重新执行 Provider 授权检查。
- (void)retryLocationAuthorizationIfNeeded;
/// 请求一次定位。`forceRefresh` 为 YES 时必须使缓存定位失效。
- (void)requestSingleLocationForceRefresh:(BOOL)forceRefresh
                               completion:(AJMapLocationCompletion)completion;

/// 创建由 Provider 管理的抽象地图视图。
///
/// 宿主可以在 Provider 集成 Target 中将返回视图转换为 SDK 视图类型，核心库只识别 UIView。
/// SDK 未配置时返回 nil，并返回 AJMapErrorDomain 错误。
- (nullable UIView *)mapViewWithFrame:(CGRect)frame error:(NSError *_Nullable *_Nullable)error;
/// 向此 Provider 创建的视图添加 SDK 特有标注。
- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate
                            title:(nullable NSString *)title
                         subtitle:(nullable NSString *)subtitle
                        toMapView:(UIView *)mapView;
/// 将地图镜头移动到指定坐标。坐标使用 Provider 原生坐标系。
- (void)moveMapView:(UIView *)mapView
       toCoordinate:(CLLocationCoordinate2D)coordinate
           animated:(BOOL)animated;

/// 对坐标执行逆地理编码，并返回城市、区域和行政区划编码信息。
- (void)cityForCoordinate:(CLLocationCoordinate2D)coordinate
               completion:(AJMapCityCompletion)completion;
/// 使用 Provider 默认搜索半径和分页大小返回坐标周边 POI。
- (void)placesForCoordinate:(CLLocationCoordinate2D)coordinate
                 completion:(AJMapPlacesCompletion)completion;
/// 搜索匹配 `keyword` 的附近 POI。
- (void)nearbyPlacesForCoordinate:(CLLocationCoordinate2D)coordinate
                          keyword:(NSString *)keyword
                       completion:(AJMapPlacesCompletion)completion;
@end

NS_ASSUME_NONNULL_END
