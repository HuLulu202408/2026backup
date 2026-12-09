#import <AJMapManager/AJMapManagerKit.h>
#import <CoreLocation/CoreLocation.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// 此文件仅用于展示协议约定。Provider 实现 Target 可以导入 BaiduMapAPI_* 和
/// BMKLocationKit，但静态核心库不能导入这些 SDK。
@protocol AJMapBaiduProviderAdapter <AJMapProvider>
@end

/// 百度适配器的映射规则：
///
/// 1. `startWithAPIKey:` 调用 BMKMapManager.start 和 BMKLocationAuth 隐私配置，
///    再将结果映射为 AJMapErrorCodeProviderStartFailed。
/// 2. BMKLocationManager 回调转换为 AJMapLocationResult，所有回调 block 都在主队列执行。
/// 3. `mapViewWithFrame:` 将 BMKMapView 以 UIView 返回；标注和镜头移动都封装在此适配器内。
/// 4. BMKGeoCodeSearch/BMKPoiSearch 回调映射为 AJMapPlace 和 AJMapErrorCode，
///    SDK 错误枚举不能跨越公共边界。
/// 5. 适配器必须串行管理 SDK 状态，拒绝重叠请求，并在回调前取消或使超时请求 ID 失效。

NS_ASSUME_NONNULL_END
