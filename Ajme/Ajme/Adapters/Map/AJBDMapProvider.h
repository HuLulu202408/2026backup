//
//  AJBDMapProvider
    

#import <Foundation/Foundation.h>
#import <AJMapManager/AJMapProvider.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN



@interface AJBDMapProvider : NSObject <AJMapProvider>
/// 弱引用事件接收者。适配器不能通过此属性持有管理器。
@property(nonatomic, weak, nullable) id<AJMapProviderDelegate> delegate;
/// 可选的持续定位接收 block，适用于偏好 block 而非 Delegate 的适配器。
@property(nonatomic, copy, nullable) void (^locationHandler)(AJMapLocationResult *location);
/// 配置新建地图视图时使用的资源名称。
@property(nonatomic, copy) NSString *mapStyleName;

/// 当前百度 SDK 是否已经完成同步启动。
@property(nonatomic, assign, readonly, getter=isStarted) BOOL started;

@end

NS_ASSUME_NONNULL_END
