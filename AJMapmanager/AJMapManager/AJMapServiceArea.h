#import <CoreLocation/CoreLocation.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 服务区域多边形加载完成回调。error 为 nil 表示多边形已准备完成。
typedef void (^AJMapAreaLoadCompletion)(NSError *_Nullable error);

/// 加载经纬度多边形，并判断坐标是否位于多边形内。
///
/// 文件解析和点判断在私有串行队列执行，完成回调在主线程发送。成功加载前，所有有效
/// 坐标都按位于服务区域外处理。
@interface AJMapServiceArea : NSObject
/// 加载格式为 `[[latitude, longitude], ...]` 的 JSON 数组。
- (void)loadFromURL:(NSURL *)url completion:(AJMapAreaLoadCompletion)completion;
/// 坐标位于已加载多边形外时，以 YES 调用完成回调。
- (void)isCoordinateOutside:(CLLocationCoordinate2D)coordinate
                 completion:(void (^)(BOOL outside))completion;
@end

NS_ASSUME_NONNULL_END
