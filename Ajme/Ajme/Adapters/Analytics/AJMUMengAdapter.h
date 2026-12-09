//
//  AJMUMengAdapter
    

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef enum : NSUInteger {
    kPageAppear,
    kPageDisappear,
} PageLife;

@interface AJMAnalyticsAdapter : NSObject

+ (void)setUpUMengWithAppkey:(NSString *)appkey;

+ (void)umLogWithPage:(NSString *)pageName Life:(PageLife)life;

+ (void)umClickEvent:(NSString *)eventName
       Attributtes:(NSDictionary *)attributtes;

@end

NS_ASSUME_NONNULL_END
