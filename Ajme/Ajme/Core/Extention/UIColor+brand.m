//
//  UIColor+brand
    

#import "UIColor+brand.h"

@implementation UIColor (brand)

+ (UIColor *)navTitleColor{
    return [self titleDarkColor];
}
+ (UIColor *)colorWithHexString:(NSString *)hexString{
    NSString *hex = [hexString stringByReplacingOccurrencesOfString:@"#" withString:@""];

    if (hex.length != 6) {
        return [UIColor clearColor];
    }

    unsigned int value = 0;
    [[NSScanner scannerWithString:hex] scanHexInt:&value];

    return [UIColor colorWithRed:((value >> 16) & 0xFF) / 255.0
                           green:((value >> 8) & 0xFF) / 255.0
                            blue:(value & 0xFF) / 255.0
                           alpha:1.0];
}

+ (UIColor *)placeholderAreaBgColor{
    return [[UIColor colorWithHexString:@"FFEBEB"]colorWithAlphaComponent:0.22];
}

+ (UIColor *)mainTextLightColor{
    return [UIColor colorWithHexString:@"A5A1A1"];
}

+ (UIColor *)lightRedColor{
    return [UIColor colorWithHexString:@"FF726B"];
}

+ (UIColor *)titleLightColor{
    return [UIColor colorWithHexString:@"535353"];
}

+ (UIColor *)titleDarkColor{
    return [UIColor colorWithHexString:@"172535"];
}

+ (UIColor *)tabItemNormalColor{
    return [UIColor colorWithHexString:@"#535353"];
}

+ (UIColor *)tabItemSelectColor{
    return [UIColor colorWithHexString:@"#000000"];
}

+ (UIColor *)navItemLargeTitleColor{
    return [UIColor colorWithHexString:@"#000000"];
}
@end
