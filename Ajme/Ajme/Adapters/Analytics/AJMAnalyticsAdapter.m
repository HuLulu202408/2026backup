//
//  AJMUMengAdapter
    

#import "AJMAnalyticsAdapter.h"
#import "AJMAppConfig.h"
#import <UMCommon/UMCommon.h>
#import <UMCommonLog/UMCommonLogManager.h>
#import <AJMapManager/AJMapManager.h>




@implementation AJMAnalyticsAdapter

+ (void)setUpUMengWithAppkey:(NSString *)appkey{
   
#if DEBUG
    BOOL logEnable = NO;
#else
    BOOL logEnable = NO;
#endif
    [UMConfigure setLogEnabled:logEnable];
    [UMCommonLogManager setUpUMCommonLogManager];
    [UMConfigure initWithAppkey:appkey channel:@"App Store"];
}

+ (void)umLogWithPage:(NSString *)pageName Life:(PageLife)life{
    if (life == kPageAppear) {
        [MobClick beginLogPageView:pageName];
    }else{
        [MobClick endLogPageView:pageName];
    }
}

+ (void)umClickEvent:(NSString *)eventName Attributtes:(NSDictionary *)attributtes{
    
    if (attributtes == nil) {
        [MobClick event:eventName];
    }else{
        [MobClick event:eventName attributes:attributtes];
    }
    
}

@end
