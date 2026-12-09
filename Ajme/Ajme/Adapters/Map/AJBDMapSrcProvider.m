//
//  AJBDMapSrcProvider
    

#import "AJBDMapSrcProvider.h"
#import "AJMAppConfig.h"

@implementation AJBDMapSrcProvider
/// 根据 Provider 专用资源名称返回自定义地图样式文件。
- (nullable NSURL *)mapStyleURLForName:(NSString *)name{
    if (name.length == 0) return nil;
    NSString *path = [[NSBundle mainBundle] pathForResource:name ofType:nil];
    return path.length > 0 ? [NSURL fileURLWithPath:path] : nil;
}
/// 返回用于服务区域判断的 JSON 多边形文件。
- (nullable NSURL *)coordinateAreaURL{
    NSString *path = [[NSBundle mainBundle] pathForResource:@"GCJ02.json" ofType:nil];
    return path.length > 0 ? [NSURL fileURLWithPath:path] : nil;
}
/// 返回宿主 App 的 URL Scheme，用于地图 URL 的来源或 Referer。
- (nullable NSString *)applicationScheme{
    return AJMAppConfig.sharedConf.iMappScheme;
}

- (void)logMapMessage:(NSString *)message {
    NSLog(@"[AJMap] %@", message);
}

- (void)logMapError:(NSError *)error context:(NSString *)context {
    NSLog(@"[AJMap] %@: %@", context, error);
}
@end
