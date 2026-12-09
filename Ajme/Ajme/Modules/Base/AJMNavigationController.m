//
//  AJMNavigationController
    

#import "AJMNavigationController.h"

@interface AJMNavigationController ()

@end

@implementation AJMNavigationController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
}


- (void)setUpDefaultAppearance{
    UINavigationBarAppearance *appearance = [UINavigationBarAppearance new];
    appearance.backgroundEffect = nil;
    appearance.titleTextAttributes = @{
        NSFontAttributeName:UIFont.navTitleFont,
        NSForegroundColorAttributeName:UIColor.navTitleColor,
    };
    appearance.backgroundColor = UIColor.clearColor;

    self.navigationBar.standardAppearance = appearance;
    self.navigationBar.scrollEdgeAppearance = appearance;
}
@end
