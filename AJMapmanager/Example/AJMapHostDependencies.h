#import <AJMapManager/AJMapManagerKit.h>
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface AJMapHostDependencies : NSObject <AJMapResourceProvider, AJMapLogger>
/// 宿主 App 注册的 Scheme，用于外部导航 URL。
@property(nonatomic, copy) NSString *applicationScheme;
/// JSON 多边形文件 URL。不使用服务区域判断时可设为 nil。
@property(nonatomic, strong, nullable) NSURL *coordinateAreaURL;
/// 可选的 Provider 样式文件 URL。具体适配器决定如何应用该文件。
@property(nonatomic, strong, nullable) NSURL *mapStyleURL;
@end

NS_ASSUME_NONNULL_END
