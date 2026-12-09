#import "AJMapModels.h"

NSErrorDomain const AJMapErrorDomain = @"com.hajime.ajmapmanager";

@implementation AJMapLocationResult
// 结果是值对象：复制字符串并保留时间戳，使调用方可以安全持有回调结果，
// 而不必继续持有适配器。
- (instancetype)initWithCoordinate:(CLLocationCoordinate2D)coordinate address:(NSString *)address {
  self = [super init];
  if (self) {
    _coordinate = coordinate;
    _address = [address copy];
    _timestamp = [NSDate date];
  }
  return self;
}

- (id)copyWithZone:(NSZone *)zone {
  AJMapLocationResult *copy = [[[self class] allocWithZone:zone] initWithCoordinate:self.coordinate
                                                                            address:self.address];
  copy.city = self.city;
  copy.district = self.district;
  copy.adcode = self.adcode;
  copy.timestamp = self.timestamp;
  return copy;
}
@end

@implementation AJMapPlace
// 即使 Provider 没有返回标题，也保持非 nil 的展示名称，
// 让表格或列表展示代码无需加入 SDK 专用的 nil 判断。
- (instancetype)init {
  self = [super init];
  if (self) {
    _name = @"";
  }
  return self;
}

- (id)copyWithZone:(NSZone *)zone {
  AJMapPlace *copy = [[[self class] allocWithZone:zone] init];
  copy.coordinate = self.coordinate;
  copy.name = self.name;
  copy.address = self.address;
  copy.city = self.city;
  copy.district = self.district;
  copy.uid = self.uid;
  copy.rawData = self.rawData;
  return copy;
}
@end
