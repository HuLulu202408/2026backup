#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 核心门面和所有 Provider 适配器使用的错误域。
FOUNDATION_EXPORT NSErrorDomain const AJMapErrorDomain;

/// 将配置、权限、资源和搜索失败统一后的错误枚举。
typedef NS_ERROR_ENUM(AJMapErrorDomain, AJMapErrorCode){
    /// Provider 尚未注入，或 `configureWithAPIKey:error:` 尚未成功。
    AJMapErrorCodeNotConfigured = 1,
    /// 传给 Provider 的 API Key 为空或无效。
    AJMapErrorCodeInvalidAPIKey,
    /// 具体地图 SDK 启动失败。
    AJMapErrorCodeProviderStartFailed,
    /// 开始定位更新前必须先请求定位权限。
    AJMapErrorCodeLocationAuthorizationRequired,
    /// Provider 或系统拒绝了定位授权。
    AJMapErrorCodeLocationAuthorizationFailed,
    /// 坐标包含 NaN、无穷值，或超出合法范围。
    AJMapErrorCodeInvalidCoordinate,
    /// Provider 同时只支持一个此类型的请求。
    AJMapErrorCodeSearchInProgress,
    /// 底层搜索操作失败。
    AJMapErrorCodeSearchFailed,
    /// 搜索完成，但没有返回可用结果。
    AJMapErrorCodeSearchResultNotFound,
    /// 无法解析已配置的资源 URL。
    AJMapErrorCodeResourceNotFound,
    /// 资源存在，但格式不符合预期。
    AJMapErrorCodeInvalidResource,
    /// 当前 Provider 未实现请求的操作。
    AJMapErrorCodeUnsupported,
};

/// 对外提供的系统定位权限状态，不直接暴露 CoreLocation 枚举值。
typedef NS_ENUM(NSInteger, AJMapAuthorizationStatus) {
  /// 用户尚未处理权限提示。
  AJMapAuthorizationStatusNotDetermined = 0,
  /// 系统或家长控制限制了访问。
  AJMapAuthorizationStatusRestricted,
  /// 用户拒绝访问，或关闭了系统定位服务。
  AJMapAuthorizationStatusDenied,
  /// App 在使用期间可以访问定位。
  AJMapAuthorizationStatusAuthorizedWhenInUse,
  /// 宿主 App 完成后台配置后，可以在后台访问定位。
  AJMapAuthorizationStatusAuthorizedAlways,
};

/// iOS 降低精度或精确定位状态。
typedef NS_ENUM(NSInteger, AJMapAccuracyAuthorization) {
  /// 系统提供大致位置。
  AJMapAccuracyAuthorizationReduced = 0,
  /// 系统提供用户的精确位置。
  AJMapAccuracyAuthorizationFull,
};

/// 定位回调传递的不可变风格值对象。
///
/// 坐标使用注入 Provider 选择的坐标系。
/// 百度 Provider 通常返回 BD-09 坐标。`timestamp` 在对象创建时生成，并在复制结果时保留。
@interface AJMapLocationResult : NSObject <NSCopying>
/// Provider 返回的定位坐标。
@property(nonatomic, assign) CLLocationCoordinate2D coordinate;
/// 逆地理编码成功时得到的格式化地址。
@property(nonatomic, copy, nullable) NSString *address;
/// 逆地理编码返回的城市信息。
@property(nonatomic, copy, nullable) NSString *city;
/// 逆地理编码返回的区域信息。
@property(nonatomic, copy, nullable) NSString *district;
/// 逆地理编码返回的行政区划编码。
@property(nonatomic, copy, nullable) NSString *adcode;
/// 结果对象的创建时间。
@property(nonatomic, strong, nullable) NSDate *timestamp;
/// 创建定位结果。逆地理编码不可用时，地址可以为 nil。
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate
                           address:(nullable NSString *)address NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
@end

/// 搜索操作返回的 SDK 无关兴趣点对象。
@interface AJMapPlace : NSObject <NSCopying>
/// Provider 原生坐标系中的坐标。
@property(nonatomic, assign) CLLocationCoordinate2D coordinate;
/// 展示名称。SDK 未提供名称时，适配器应使用空字符串。
@property(nonatomic, copy) NSString *name;
/// 面向用户展示的街道或格式化地址。
@property(nonatomic, copy, nullable) NSString *address;
/// 兴趣点所在城市。
@property(nonatomic, copy, nullable) NSString *city;
/// 兴趣点所在区域。
@property(nonatomic, copy, nullable) NSString *district;
/// Provider 特有的稳定标识，例如百度 UID。
@property(nonatomic, copy, nullable) NSString *uid;
/// 统一模型未覆盖字段的可选 Provider 原始数据。
@property(nonatomic, copy, nullable) NSDictionary<NSString *, id> *rawData;
@end

NS_ASSUME_NONNULL_END
