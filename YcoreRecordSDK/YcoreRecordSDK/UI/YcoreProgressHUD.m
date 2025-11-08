//
//  YcoreProgressHUD.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/24.
//

#import "YcoreProgressHUD.h"
#import <Masonry/Masonry.h>
#import "YcoreRecordSDKDef.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreResourcesBundleUtil.h"

#import "YcoreGifImageView.h"

@interface YcoreProgressHUD ()

@property (nonatomic,copy) YcoreProgressHUDBlock dismissBlock;

@end

@implementation YcoreProgressHUD

#pragma mark — Public
+ (void)loadingWithMessage:(NSString *)message {
    [self loadingWithMessage:message dismissBlock:nil];
}

+ (void)warningWithMessaege:(NSString *)message {
    [self warningWithMessaege:message dismissBlock:nil];
}

+ (void)successWithMessage:(NSString *)message {
    [self successWithMessage:message dismissBlock:nil];
}

+ (void)loadingWithMessage:(NSString *)message dismissBlock:(YcoreProgressHUDBlock)dismissBlock {
    [[[self alloc] init] loadingWithMessage:message dismissBlock:dismissBlock];
}

+ (void)warningWithMessaege:(NSString *)message dismissBlock:(YcoreProgressHUDBlock)dismissBlock {
    [[[self alloc] init] warningWithMessaege:message dismissBlock:dismissBlock];
}

+ (void)successWithMessage:(NSString *)message dismissBlock:(YcoreProgressHUDBlock)dismissBlock {
    [[[self alloc] init] successWithMessage:message dismissBlock:dismissBlock];
}

+ (void)gifName:(NSString *)gifName message:(NSString *)message {
    [[[self alloc] init] gifName:gifName message:message];
}

- (void)loadingWithMessage:(NSString *)message {
    [self loadingWithMessage:message dismissBlock:nil];
}

- (void)warningWithMessaege:(NSString *)message {
    [self warningWithMessaege:message dismissBlock:nil];
}

- (void)successWithMessage:(NSString *)message {
    [self successWithMessage:message dismissBlock:nil];
}

- (void)loadingWithMessage:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock {
    self.dismissBlock = dismissBlock;
    self.mode = YcoreProgressHUDMode_loading;
    self.containerView.textLab.text = message;
    [self showWithDuration:0];
}

- (void)warningWithMessaege:(NSString *)message dismissBlock:(YcoreProgressHUDBlock)dismissBlock {
    self.dismissBlock = dismissBlock;
    self.mode = YcoreProgressHUDMode_Warning;
    self.containerView.textLab.text = message;
    [self showWithDuration:2];
}

- (void)successWithMessage:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock {
    self.dismissBlock = dismissBlock;
    self.mode = YcoreProgressHUDMode_Success;
    self.containerView.textLab.text = message;
    [self showWithDuration:2];
}

- (void)gifName:(NSString *)gifName message:(NSString *)message {
    self.duration = 0;
    self.mode = YcoreProgressHUDMode_Gif;
    self.containerView.gifName = gifName;
    self.containerView.textLab.text = message;
    [self show];
}

#pragma mark — overRide
- (void)layoutSubviews {
    [self.containerView layoutIfNeeded];
    if (self.containerView.frame.size.height == self.frame.size.height) {
        CGFloat messageLab_height = self.containerView.textLab.frame.size.height;
        CGFloat height = [self.containerView.textLab sizeThatFits:self.containerView.textLab.frame.size].height;
        self.containerView.textLab.scrollEnabled = height > messageLab_height;
    }
    else
        self.containerView.textLab.scrollEnabled = NO;
}

- (void)setupView
{
    switch (self.mode) {
        case YcoreProgressHUDMode_Text:
        case YcoreProgressHUDMode_loading:
        case YcoreProgressHUDMode_Warning:
            self.backgroundView.backgroundColor = [UIColor clearColor];
            break;
            
        default:
            
            break;
    }
    
    self.containerView.mode = self.mode;
    [self.containerView setupView];
    
    [super setupView];
}

- (void)clickedCloseBtn {
    [self dismiss];
}

- (void)dismiss {
    
    if (self.dismissBlock) {
        self.dismissBlock();
        self.dismissBlock = nil;
    }
    
    [super dismiss];
}

#pragma mark - 懒加载
- (YcoreProgressBaseContainerView *)containerView {
    if (!_containerView) {
        _containerView = [[YcoreProgressBaseContainerView alloc] init];
        _containerView.backgroundColor = [UIColor whiteColor];
        [_containerView.closeBtn addTarget:self action:@selector(clickedCloseBtn) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_containerView];
        
        [_containerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.and.centerY.equalTo(self);
            make.top.mas_greaterThanOrEqualTo(0);
            make.left.mas_greaterThanOrEqualTo(20);
            if (_containerView.maxWidth > 0) make.width.mas_lessThanOrEqualTo(_containerView.maxWidth);
        }];
    }
    return _containerView;
}

@end

@interface YcoreProgressBaseContainerView ()
@property (nonatomic,strong) UIView *bgView;
@property (nonatomic,strong) UITextView *textLab;
@property (nonatomic,strong) YcoreButton *closeBtn;

@end

@implementation YcoreProgressBaseContainerView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _margin = 15;
        _maxWidth = 0;
        CGFloat vertailMargin = [YcoreDeviceUtil isPad] ? 25 : 15;
        _insets = UIEdgeInsetsMake(vertailMargin, 30, vertailMargin, 30);
        _mode = YcoreProgressHUDMode_Text;
        self.layer.cornerRadius = 5;
        self.layer.masksToBounds = YES;
    }
    return self;
}

-(void)setCustomView:(UIView *)customView {
    if (_customView) {
        [_customView removeFromSuperview];
    }
    _customView = customView;
}

#pragma mark — 刷新布局
- (void)setupView
{
    
    switch (self.mode) {
        case YcoreProgressHUDMode_loading:
            self.bgView.backgroundColor = ycore_ColorHex(@"#000000");
            self.bgView.alpha = 0.8;
            self.customView = [self indicatorView];
            self.textLab.textColor = [UIColor whiteColor];

            break;
            
        case YcoreProgressHUDMode_Success:
            self.bgView.backgroundColor = [UIColor whiteColor];
            self.bgView.alpha = 1.0;
            self.closeBtn.hidden = NO;
            self.customView = [self imageView];
            self.textLab.textColor = [UIColor blackColor];
            break;
        case YcoreProgressHUDMode_Warning:
        case YcoreProgressHUDMode_Gif:
            self.bgView.backgroundColor = ycore_ColorHex(@"#000000");
            self.bgView.alpha = 0.8;
            self.customView = [self imageView];
            self.textLab.textColor = [UIColor whiteColor];
            break;
            
        case YcoreProgressHUDMode_Text:
            self.customView = nil;
            break;
            
        default:
            break;
    }
    
    if (self.customView) {
        [self addSubview:self.customView];
        [self.textLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-self.insets.right);
            make.top.mas_equalTo(self.insets.top);
            make.bottom.mas_equalTo(-self.insets.bottom);
            make.left.equalTo(self.customView.mas_right).offset(self.margin);
        }];
        
        [self.customView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self);
            make.left.mas_equalTo(self.insets.left);
            make.top.mas_greaterThanOrEqualTo(self.insets.top);
//            make.bottom.mas_lessThanOrEqualTo(-self.insets.bottom).priority(750);
            make.height.mas_equalTo(self.customView.frame.size.height);
            make.width.mas_equalTo(self.customView.frame.size.width);
        }];
        
        [self.customView setContentHuggingPriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
    }
    else {
        [self.textLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.mas_equalTo(self.insets);
        }];
    }
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.and.top.equalTo(self);
        make.width.and.height.mas_equalTo(30);
    }];
    
    [self.textLab setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisHorizontal];
    [self.textLab setContentCompressionResistancePriority:UILayoutPriorityDefaultHigh forAxis:UILayoutConstraintAxisVertical];
}

- (UIActivityIndicatorView *)indicatorView {
    UIActivityIndicatorView *indicatorView = [[UIActivityIndicatorView alloc]initWithActivityIndicatorStyle:(UIActivityIndicatorViewStyleWhiteLarge)];
    indicatorView.color = [UIColor whiteColor];
    indicatorView.frame = CGRectMake(0, 0, 35, 35);
    indicatorView.hidesWhenStopped = NO;
    [indicatorView startAnimating];
    return indicatorView;
}

- (UIImageView *)imageView {
    YcoreGifImageView *imageView = [[YcoreGifImageView alloc] initWithFrame:CGRectMake(0, 0, 30, 30)];
    imageView.contentMode = UIViewContentModeScaleAspectFit;
    switch (self.mode) {
        case YcoreProgressHUDMode_Warning:
            imageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_hud_warning"];
            break;
        case YcoreProgressHUDMode_Success:
            imageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_hud_success"];
            break;
        case YcoreProgressHUDMode_Gif:
        {
            NSURL *url = [[YcoreResourcesBundleUtil sharedInstance] urlForResource:self.gifName withExtension:@"gif"];
            [imageView loadGifWithUrl:url];
            [imageView startAnimating];
        }
            break;
            
        default:
            break;
    }
    return imageView;
}


#pragma mark - 懒加载
- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        [self addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    [self sendSubviewToBack:_bgView];
    return _bgView;
}

-(UITextView *)textLab {
    if (!_textLab) {
        _textLab = [[UITextView alloc] init];
        _textLab.scrollEnabled = NO;
        _textLab.editable = NO;
        _textLab.selectable = NO;
        _textLab.showsVerticalScrollIndicator = NO;
        _textLab.backgroundColor = [UIColor clearColor];
        _textLab.textAlignment = NSTextAlignmentCenter;
        _textLab.font = [YcoreFont systemFontOfSize:15];
        [self addSubview:_textLab];
    }
    return _textLab;
}

- (YcoreButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [[YcoreButton alloc] init];
        _closeBtn.hidden = YES;
        _closeBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _closeBtn.imageSize = CGSizeMake(15, 15);
        [_closeBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_hud_close"] forState:UIControlStateNormal];
        [self addSubview:_closeBtn];
    }
    return _closeBtn;
}

@end
