#import <CoreLocation/CoreLocation.h>

NS_ASSUME_NONNULL_BEGIN

/// 按 Core Location 合法范围校验有限的纬度和经度值。
FOUNDATION_EXPORT BOOL AJMapIsValidCoordinate(CLLocationCoordinate2D coordinate);
/// 将百度 BD-09 坐标转换为 Apple、高德、腾讯地图 URL 使用的 GCJ-02 坐标系。
/// 输入无效时返回 `kCLLocationCoordinate2DInvalid`。
FOUNDATION_EXPORT CLLocationCoordinate2D AJMapBD09ToGCJ02(CLLocationCoordinate2D coordinate);
/// 将 GCJ-02 坐标转换为百度 BD-09 坐标。输入无效时返回无效坐标。
FOUNDATION_EXPORT CLLocationCoordinate2D AJMapGCJ02ToBD09(CLLocationCoordinate2D coordinate);

NS_ASSUME_NONNULL_END
