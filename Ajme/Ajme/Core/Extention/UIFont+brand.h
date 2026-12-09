//
//  UIFont+brand
    

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIFont (brand)
+ (UIFont *)pfangRegularFont:(CGFloat)fontSize;
+ (UIFont *)pfangMediumFont:(CGFloat)fontSize;
+ (UIFont *)pfangSemBoldFont:(CGFloat)fontSize;
+ (UIFont *)interRegularFont:(CGFloat)fontSize;
+ (UIFont *)interMediumFont:(CGFloat)fontSize;
+ (UIFont *)interBoldFont:(CGFloat)fontSize;
+ (UIFont *)interBlackFont:(CGFloat)fontSize;


+ (UIFont *)navTitleFont;
@end

NS_ASSUME_NONNULL_END
