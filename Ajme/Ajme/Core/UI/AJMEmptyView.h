//
//  AJMEmptyView
    

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@protocol AJMEmptyViewDelegate <NSObject>



@end

@interface AJMEmptyView : UIView


+ (AJMEmptyView *)emptyViewWithImage:(UIImage *)image
                         Description:(NSString *)description;

@end

NS_ASSUME_NONNULL_END
