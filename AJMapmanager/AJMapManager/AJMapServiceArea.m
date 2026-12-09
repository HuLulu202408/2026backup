#import "AJMapServiceArea.h"
#import "AJMapCoordinateConverter.h"
#import "AJMapModels.h"

@interface AJMapServiceArea ()
// 文件解析和点在多边形内判断都使用此队列。串行访问可以避免新加载的多边形与并发区域
// 查询发生竞争。
@property(nonatomic, strong) dispatch_queue_t queue;
@property(nonatomic, copy, nullable) NSArray<NSArray<NSNumber *> *> *points;
@end

@implementation AJMapServiceArea
- (instancetype)init {
  self = [super init];
  if (self) _queue = dispatch_queue_create("com.simeda.ajmapmanager.area", DISPATCH_QUEUE_SERIAL);
  return self;
}

- (void)loadFromURL:(NSURL *)url completion:(AJMapAreaLoadCompletion)completion {
  dispatch_async(self.queue, ^{
    // 在发布多边形前解析并校验每个点。部分有效的文件会被拒绝，避免格式错误的资源
    // 在不知情的情况下缩小服务区域。
    NSError *error = nil;
    NSData *data = [NSData dataWithContentsOfURL:url options:0 error:&error];
    id object =
        data.length ? [NSJSONSerialization JSONObjectWithData:data options:0 error:&error] : nil;
    NSArray *raw = [object isKindOfClass:[NSArray class]] ? object : nil;
    NSMutableArray *validated = [NSMutableArray array];
    for (id item in raw ?: @[]) {
      if (![item isKindOfClass:[NSArray class]] || [item count] < 2) {
        error = [NSError errorWithDomain:AJMapErrorDomain
                                    code:AJMapErrorCodeInvalidResource
                                userInfo:nil];
        break;
      }
      NSNumber *lat = [item[0] isKindOfClass:[NSNumber class]] ? item[0] : nil;
      NSNumber *lon = [item[1] isKindOfClass:[NSNumber class]] ? item[1] : nil;
      CLLocationCoordinate2D c = CLLocationCoordinate2DMake(lat.doubleValue, lon.doubleValue);
      if (!lat || !lon || !AJMapIsValidCoordinate(c)) {
        error = [NSError errorWithDomain:AJMapErrorDomain
                                    code:AJMapErrorCodeInvalidResource
                                userInfo:nil];
        break;
      }
      [validated addObject:@[ lat, lon ]];
    }
    if (validated.count < 3 && !error)
      error = [NSError errorWithDomain:AJMapErrorDomain
                                  code:AJMapErrorCodeInvalidResource
                              userInfo:nil];
    if (!error) self.points = [validated copy];
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(error);
    });
  });
}

- (void)isCoordinateOutside:(CLLocationCoordinate2D)coordinate
                 completion:(void (^)(BOOL))completion {
  dispatch_async(self.queue, ^{
    // 射线法足以处理 App 使用的简单服务区域多边形。边界点按位于区域内处理，
    // 与原 Swift 实现保持一致。
    NSArray *polygon = self.points;
    BOOL outside = !AJMapIsValidCoordinate(coordinate) || polygon.count < 3;
    if (!outside) {
      BOOL inside = NO;
      for (NSUInteger i = 0; i < polygon.count; i++) {
        NSArray *current = polygon[i];
        NSArray *next = polygon[(i + 1) % polygon.count];
        double currentY = [current[0] doubleValue], currentX = [current[1] doubleValue];
        double nextY = [next[0] doubleValue], nextX = [next[1] doubleValue];
        if ((nextY < coordinate.latitude && currentY >= coordinate.latitude) ||
            (nextY >= coordinate.latitude && currentY < coordinate.latitude)) {
          double intersectionX =
              nextX + (coordinate.latitude - nextY) * (currentX - nextX) / (currentY - nextY);
          if (intersectionX == coordinate.longitude) {
            inside = YES;
            break;
          }
          if (intersectionX > coordinate.longitude) inside = !inside;
        }
      }
      outside = !inside;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
      completion(outside);
    });
  });
}
@end
