#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// 提供由宿主 App 持有的资源。
///
/// 所有方法都是可选的，App 可以不实现未使用的能力。管理器调用前会检查
/// respondsToSelector:。
@protocol AJMapResourceProvider <NSObject>
@optional
/// 根据 Provider 专用资源名称返回自定义地图样式文件。
- (nullable NSURL *)mapStyleURLForName:(NSString *)name;
/// 返回用于服务区域判断的 JSON 多边形文件。
- (nullable NSURL *)coordinateAreaURL;
/// 返回宿主 App 的 URL Scheme，用于地图 URL 的来源或 Referer。
- (nullable NSString *)applicationScheme;
@end

/// 可选日志接收者。地图操作不依赖日志功能才能工作。
@protocol AJMapLogger <NSObject>
@optional
/// 接收适配器发出的非错误运行信息。
- (void)logMapMessage:(NSString *)message;
/// 接收统一后的错误以及简短的操作上下文。
- (void)logMapError:(NSError *)error context:(NSString *)context;
@end

NS_ASSUME_NONNULL_END
