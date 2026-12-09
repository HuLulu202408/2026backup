//
//  ViewController
    

#import "ViewController.h"
#import "AJMEmptyView.h"
#import "AJMTabBarController.h"
#import "SMDStatusVModel.h"



@interface ViewController ()
@property (nonatomic,strong) UIImageView * guideImageView;
@property (nonatomic,assign) PageStatus  pageStatus;
@property (nonatomic,strong) AJMEmptyView *emptyView;
@property (nonatomic,strong) AJMTabBarController *tabBarVc;
@property (nonatomic,strong) NSTimer *timer;
@property (nonatomic,assign) NSInteger totalCount;

@end

@implementation ViewController

- (instancetype)init{
    if (self = [super init]) {
        _pageStatus = kPageStatusLaunching;
        _totalCount = 0;
    }
    return self;
}

- (NSTimer *)timer{
    if (!_timer) {
        __weak typeof(self)weakSelf = self;
        _timer = [NSTimer timerWithTimeInterval:1 repeats:YES block:^(NSTimer * _Nonnull timer) {
            if (weakSelf.totalCount ==0) {
                [timer invalidate];
                weakSelf.timer = nil;
                return;
            }
            weakSelf.totalCount -= 1;
            
        }];
    }
    return _timer;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    [self setUpRootSubViews];
    __weak typeof(self)weakSelf = self;
    SMDStatusVModel.defaultStatusModel.didNetStatusUpdated = ^(BOOL netRechable)
    {
        if (netRechable){
            weakSelf.pageStatus = kPageStatusLaunched;
            return;
        }
        
        if (weakSelf.pageStatus != kPageStatusLaunching)
        {
            weakSelf.pageStatus = kPageStatusNoNet;
        }else{
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                weakSelf.pageStatus = kPageStatusNoNet;
            });
        }
    };

}

- (void)setUpRootSubViews{
    
    [self.view addSubview:self.guideImageView];
    [self.view insertSubview:self.emptyView
                belowSubview:self.guideImageView];
    
    [self.guideImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    [self.emptyView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    _tabBarVc = [AJMTabBarController new];
    [self addChildViewController:_tabBarVc];
    [self.view insertSubview:_tabBarVc.view atIndex:0];
    [_tabBarVc.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
}

- (void)setPageStatus:(PageStatus)pageStatus{
    
    _pageStatus = pageStatus;
    self.guideImageView.hidden = (pageStatus != kPageStatusLaunching);
    if (self.tabBarVc.view.superview){
        self.tabBarVc.view.hidden = (pageStatus != kPageStatusLaunched);
    }
    self.emptyView.hidden = (pageStatus != kPageStatusNoNet);
}

- (void)animationHideLaunchView{
    [UIView animateWithDuration:0.5 animations:^{
        self.guideImageView.alpha = 0;
    }completion:^(BOOL finished) {
        self.guideImageView.hidden = YES;
        self.guideImageView.alpha = 1;
    }];
}

- (UIImageView *)guideImageView{
    if (!_guideImageView) {
        _guideImageView = [[UIImageView alloc]initWithFrame:UIScreen.mainScreen.bounds];
        _guideImageView.image = [UIImage imageNamed:@"launch"];
        _guideImageView.contentMode = UIViewContentModeScaleAspectFit;
        _guideImageView.backgroundColor = UIColor.whiteColor;
    }
    return _guideImageView;
}

- (AJMEmptyView *)emptyView{
    if (!_emptyView) {
        _emptyView = [AJMEmptyView emptyViewWithImage:[UIImage imageNamed:@"net_unreachable"]
                                          Description:@"无网络"];
        _emptyView.hidden = YES;
        _emptyView.backgroundColor = UIColor.whiteColor;
    }
    return _emptyView;
}


@end
