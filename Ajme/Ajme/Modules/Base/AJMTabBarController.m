//
//  AJMTabBarController
    

#import "AJMTabBarController.h"
#import "AJMNavigationController.h"

#import "SMDHomeController.h"
#import "SMDLoginController.h"
#import "SMDMessageController.h"
#import "SMDOrderController.h"
#import "SMDProfileController.h"


@interface AJMTabBarController ()

@end

@implementation AJMTabBarController

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setUpDefaultAppearance];
    self.view.backgroundColor = [UIColor whiteColor];
    
    
    [self addChildViewController:[self childMoudelWithController:[SMDHomeController new]
                                                           Title:@"首页"
                                                       ItemImage:@"tab_home"]];
    [self addChildViewController:[self childMoudelWithController:[SMDMessageController new]
                                                           Title:@"消息"
                                                       ItemImage:@"tab_message"]];
    [self addChildViewController:[self childMoudelWithController:[SMDHomeController new]
                                                           Title:@"我的"
                                                       ItemImage:@"tab_profile"]];
 
}

- (AJMNavigationController *)childMoudelWithController:(UIViewController *)controller Title:(NSString *)title ItemImage:(NSString *)itemImage{
    
    if (controller == nil) {
        return [[AJMNavigationController alloc]initWithRootViewController:[UIViewController new]];
    }
    

    
    AJMNavigationController *nav = [[AJMNavigationController alloc]initWithRootViewController:controller];
    nav.tabBarItem.image = [[UIImage imageNamed:itemImage]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];

    nav.tabBarItem.selectedImage = [[UIImage imageNamed:[NSString stringWithFormat:@"%@_1",itemImage]]imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
    nav.title = title;
    return  nav;
}


- (void)setUpDefaultAppearance {
    UITabBarAppearance *appearance = [UITabBarAppearance new];
    appearance.backgroundEffect = nil;
    appearance.backgroundColor = UIColor.whiteColor;
    
    appearance.selectionIndicatorTintColor = UIColor.tabItemSelectColor;
    
    self.tabBar.barTintColor = UIColor.whiteColor;
    self.tabBar.unselectedItemTintColor= UIColor.tabItemNormalColor;
    self.tabBar.standardAppearance = appearance;
    self.tabBar.scrollEdgeAppearance = appearance;
    self.tabBar.backgroundColor = UIColor.whiteColor;
}

@end
