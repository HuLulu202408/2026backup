//
//  AppDelegate
    

#import "AppDelegate.h"
#import "AJMAppConfig.h"
#import "AJMMapAdapter.h"
#import "AJNetCoreAdapter.h"
#import "SMDStatusVModel.h"


@interface AppDelegate ()

@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
   
    [SMDStatusVModel.defaultStatusModel netRechabilityMonitorStart];
 
    NSURL *baseURL = [NSURL URLWithString:AJMAppConfig.sharedConf.baseURL];
    
    BOOL success = [[AJNetCoreAdapter singleAdapter]
                    activeProviderWithBaseURL:baseURL
                    Failured:^(NSString * _Nonnull message) {
        NSLog(@"message:%@",message);
    }];
    
    if (success)
    {
        [[AJNetCoreAdapter singleAdapter].configAPISService fetchAppVersionWithCompletion:^(AJAPIBusinessResponse * _Nullable response, NSError * _Nullable error) {
            NSLog(@"message:%@",response.message);
            NSLog(@"error:%@ ======= response:%@", error, response.data);
        }];
    }

    //友盟
//    [AJMAnalyticsAdapter setUpUMengWithAppkey:AJMAppConfig.sharedConf.umAppKey];
    // 地图：先注入百度 Provider，再显式启动 AJMapManager。
    // 基础工程暂未接入隐私弹窗，业务接入隐私流程后应将该参数替换为用户真实同意状态。
//    NSError *mapError = nil;
//    BOOL mapConfigured = [[AJMMapAdapter sharedAdapter]
//        configureWithPrivacyAgreed:YES error:&mapError];
//    if (!mapConfigured) {
//        NSLog(@"[AJMap] 地图启动失败：%@", mapError);
//    }
    
    return YES;
}


#pragma mark - UISceneSession lifecycle


- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    // Called when a new scene session is being created.
    // Use this method to select a configuration to create the new scene with.
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}


- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions {
    // Called when the user discards a scene session.
    // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
    // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
}


@end
