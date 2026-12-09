//
//  UIFont+brand
    

#import "UIFont+brand.h"

@implementation UIFont (brand)

+ (UIFont *)pfangRegularFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"PingFangSC-Regular" size:fontSize];
}
+ (UIFont *)pfangMediumFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"PingFangSC-Medium" size:fontSize];
}

+ (UIFont *)pfangSemBoldFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"PingFangSC-Semibold" size:fontSize];
}

+ (UIFont *)interRegularFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"Inter-Regular" size:fontSize];
}

+ (UIFont *)interMediumFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"Inter-Medium" size:fontSize];
}

+ (UIFont *)interBoldFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"Inter-Bold" size:fontSize];
}

+ (UIFont *)interBlackFont:(CGFloat)fontSize{
    return [UIFont fontWithName:@"Inter-Black" size:fontSize];
}

+ (UIFont *)navTitleFont{
    return [self pfangMediumFont:18.0];
}
@end
