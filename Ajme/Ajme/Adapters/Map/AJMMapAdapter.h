//
//  AJMMapAdapter
    

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <AJMapManager/AJMapManagerKit.h>


NS_ASSUME_NONNULL_BEGIN

/// App 内业务使用的地图门面。业务层只依赖 AJMapManager 的统一模型，不直接依赖百度 SDK。
/// 地图、定位和 POI 坐标按百度 BD-09 经纬度处理；服务区域文件为 GCJ-02，判断前先转换坐标。
@interface AJMMapAdapter : NSObject

/// 进程级地图适配器。
+ (instancetype)sharedAdapter;

/// 由 App 启动阶段调用，完成 Provider 注入、隐私状态设置和百度 SDK 鉴权。
- (BOOL)configureWithPrivacyAgreed:(BOOL)privacyAgreed
                             error:(NSError *_Nullable *_Nullable)error;

/// 统一地图管理器，供需要监听权限或持续定位的业务使用。
@property(nonatomic, strong, readonly) AJMapManager *manager;

/// 请求定位权限。
- (void)requestWhenInUseAuthorization;
- (void)requestAlwaysAuthorization;
- (void)requestTemporaryFullAccuracyAuthorizationWithPurposeKey:(NSString *)purposeKey
                                                       completion:(void (^)(NSError *_Nullable error))completion;

/// 定位业务接口。
- (void)requestSingleLocationForceRefresh:(BOOL)forceRefresh
                               completion:(AJMapLocationCompletion)completion;
- (void)startLocationWithHandler:(void (^)(AJMapLocationResult *location))handler;
- (void)stopLocation;

/// 地图视图和标注业务接口。
- (nullable UIView *)mapViewWithFrame:(CGRect)frame
                                error:(NSError *_Nullable *_Nullable)error;
- (void)addAnnotationAtCoordinate:(CLLocationCoordinate2D)coordinate
                            title:(nullable NSString *)title
                         subtitle:(nullable NSString *)subtitle
                        toMapView:(UIView *)mapView;
- (void)moveMapView:(UIView *)mapView
       toCoordinate:(CLLocationCoordinate2D)coordinate
           animated:(BOOL)animated;

/// 逆地理编码和 POI 业务接口。
- (void)cityForCoordinate:(CLLocationCoordinate2D)coordinate
               completion:(AJMapCityCompletion)completion;
- (void)placesForCoordinate:(CLLocationCoordinate2D)coordinate
                 completion:(AJMapPlacesCompletion)completion;
- (void)nearbyPlacesForCoordinate:(CLLocationCoordinate2D)coordinate
                          keyword:(NSString *)keyword
                       completion:(AJMapPlacesCompletion)completion;

/// 服务区域接口。
- (void)loadCoordinateAreaWithCompletion:(AJMapAreaLoadCompletion)completion;
- (void)isCoordinateOutsideServiceArea:(CLLocationCoordinate2D)coordinate
                            completion:(void (^)(BOOL outside))completion;
- (void)bd09ToGcj02:(CLLocationCoordinate2D)coordinate
         completion:(void (^)(CLLocationCoordinate2D coordinate))completion;

/// 外部地图导航选择器。
+ (void)presentNavigationChoicesFromViewController:(UIViewController *)viewController
                                          latitude:(double)latitude
                                         longitude:(double)longitude
                                       addressName:(NSString *)addressName;

@end

NS_ASSUME_NONNULL_END
