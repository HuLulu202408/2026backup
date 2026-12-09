#import "AJMapCoordinateConverter.h"
#import <math.h>

BOOL AJMapIsValidCoordinate(CLLocationCoordinate2D coordinate) {
  return isfinite(coordinate.latitude) && isfinite(coordinate.longitude) &&
         coordinate.latitude >= -90.0 && coordinate.latitude <= 90.0 &&
         coordinate.longitude >= -180.0 && coordinate.longitude <= 180.0;
}

CLLocationCoordinate2D AJMapBD09ToGCJ02(CLLocationCoordinate2D coordinate) {
  // BD-09 在 GCJ-02 基础上增加了轻微偏移。这里保持为纯函数，
  // 使导航 URL 构造器无需依赖 SDK 即可使用。
  if (!AJMapIsValidCoordinate(coordinate)) return kCLLocationCoordinate2DInvalid;
  double x = coordinate.longitude - 0.0065;
  double y = coordinate.latitude - 0.006;
  double z = sqrt(x * x + y * y) - 0.00002 * sin(y * M_PI);
  double theta = atan2(y, x) - 0.000003 * cos(x * M_PI);
  return CLLocationCoordinate2DMake(z * sin(theta), z * cos(theta));
}

CLLocationCoordinate2D AJMapGCJ02ToBD09(CLLocationCoordinate2D coordinate) {
  // 提供逆向转换，供需要将 Apple 或高德坐标传回百度搜索或地图视图的适配器使用。
  if (!AJMapIsValidCoordinate(coordinate)) return kCLLocationCoordinate2DInvalid;
  double x = coordinate.longitude;
  double y = coordinate.latitude;
  double z = sqrt(x * x + y * y) + 0.00002 * sin(y * M_PI);
  double theta = atan2(y, x) + 0.000003 * cos(x * M_PI);
  return CLLocationCoordinate2DMake(z * sin(theta) + 0.006, z * cos(theta) + 0.0065);
}
