//
//  AJMEmptyView
    

#import "AJMEmptyView.h"


@interface AJMEmptyView ()

@property (nonatomic,strong) UIImageView *imageView;
@property (nonatomic,strong) UILabel     *descriptionLabel;
@end

@implementation AJMEmptyView

+ (AJMEmptyView *)emptyViewWithImage:(UIImage *)image
                         Description:(NSString *)description{
    
    AJMEmptyView *view = [AJMEmptyView new];
    view.imageView.image = image;
    view.descriptionLabel.text = description;
    return  view;
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        _imageView = [UIImageView new];
        _imageView.backgroundColor = [UIColor clearColor];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:_imageView];
        
        _descriptionLabel = [UILabel new];
        _descriptionLabel.font = [UIFont pfangRegularFont:14.0];
        _descriptionLabel.textColor = [UIColor mainTextLightColor];
        [self addSubview:_descriptionLabel];
        
        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX);
            make.centerY.equalTo(self.mas_centerY).mas_offset(40.0);
            make.size.mas_equalTo(138.0);
        }];
        
        [_descriptionLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.imageView.mas_bottom).offset(12.0);
            make.centerX.equalTo(self.imageView);
        }];
    }
    return self;
}

@end
