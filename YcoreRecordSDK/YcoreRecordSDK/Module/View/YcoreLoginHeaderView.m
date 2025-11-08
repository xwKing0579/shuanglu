//
//  YcoreLoginHeaderView.m
//  AliyunOSSiOS
//
//  Created by glw on 2020/12/28.
//

#import "YcoreLoginHeaderView.h"
#import "YcoreButton.h"

@interface YcoreLoginHeaderView ()

@property (nonatomic,strong) UIImageView *bgImageView;
@property (nonatomic,strong) UIView *containerView;
@property (nonatomic,strong) YcoreButton *logoBtn;
@property (nonatomic,strong) UILabel *welcomeLab;

@end

@implementation YcoreLoginHeaderView

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.and.centerX.equalTo(self);
        make.left.mas_equalTo(15);
        make.height.equalTo(self.mas_height).multipliedBy(158/208.0);
    }];
    
    [self.welcomeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.mas_equalTo(-15);
        make.centerX.and.width.equalTo(self.containerView);
    }];
    
    [self.logoBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.and.top.width.equalTo(self.containerView);
        make.bottom.equalTo(self.welcomeLab.mas_top);
    }];
    [self.welcomeLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    [self.welcomeLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
}

#pragma mark - 懒加载
- (UIImageView *)bgImageView {
    if (!_bgImageView) {
        UIImage *image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_login_header"];
        _bgImageView = [[UIImageView alloc] initWithImage:image];
        _bgImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:_bgImageView];
    }
    return _bgImageView;
}

- (UIView *)containerView {
    if (!_containerView) {
        _containerView = [[UIView alloc] init];
        _containerView.layer.cornerRadius = 10;
        _containerView.layer.masksToBounds = YES;
        _containerView.backgroundColor = [UIColor whiteColor];
        [self addSubview:_containerView];
    }
    return _containerView;
}

- (YcoreButton *)logoBtn {
    if (!_logoBtn) {
        _logoBtn = [[YcoreButton alloc] init];
        _logoBtn.imageSize = CGSizeMake(45, 45);
        _logoBtn.glw_font = [YcoreFont systemFontOfSize:22];
        _logoBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _logoBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        UIImage *image = [UIImage imageNamed:@"app_icon"];
//        NSString *appName = [YcoreDeviceUtil getAppName];
        NSString *appName = @"东营视频双录";
        [_logoBtn setImage:image forState:UIControlStateNormal];
        [_logoBtn setTitle:appName forState:UIControlStateNormal];
        [_logoBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [self.containerView addSubview:_logoBtn];
    }
    return _logoBtn;
}

- (UILabel *)welcomeLab {
    if (!_welcomeLab) {
        _welcomeLab = [[UILabel alloc] init];
        _welcomeLab.font = [YcoreFont boldSystemFontOfSize:20];
        _welcomeLab.text = @"欢迎登录";
        _welcomeLab.textColor = Ycore_TextColor_SubTitle;
        _welcomeLab.textAlignment = NSTextAlignmentCenter;
        [self.containerView addSubview:_welcomeLab];
    }
    return _welcomeLab;
}

@end
