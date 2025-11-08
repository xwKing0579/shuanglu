//
//  YcoreRecordSignQrCodeAlert.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreRecordSignQrCodeAlert.h"
#import "YcoreStringUtil.h"

@interface YcoreRecordSignQrCodeAlert ()

@property (nonatomic,strong) YcoreRecordSignQrCodeView *qrcodeView;

@property (nonatomic,strong) dispatch_source_t timer;

@end

@implementation YcoreRecordSignQrCodeAlert

- (void)setupView {
    
    self.qrcodeView.topLab.text = [YcoreStringUtil stringFromTimeInterval:self.expiredInterval];
    self.qrcodeView.bottomLab.attributedText = self.remark;
    self.qrcodeView.qrcodeImageView.backgroundColor = Ycore_MainColor;
    self.qrcodeView.qrcodeImageView.image = self.qrcodeImage;
    
    [self.qrcodeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.centerY.equalTo(self);
        make.left.mas_equalTo([YcoreDeviceUtil isPad] ? 85 : 30);
    }];
    [super setupView];
}

- (void)startTimer {
    Ycore_WeakSelf(self)
    _timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_global_queue(0, 0));
    dispatch_source_set_timer(_timer, DISPATCH_TIME_NOW, 1.0 * NSEC_PER_SEC, 0.0 * NSEC_PER_SEC);
    dispatch_source_set_event_handler(_timer, ^{
        [weakself updateExpiredInterval];
    });
    dispatch_resume(_timer);
}

- (void)stopTimer {
    if (_timer) {
        dispatch_source_cancel(_timer);
        _timer = nil;
    }
}

- (void)updateExpiredInterval {
    Ycore_WeakSelf(self)
    _expiredInterval--;
    if (self.expiredInterval <= 0) {
        [self stopTimer];
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself dismiss];
        });
    }
    else {
        dispatch_async(dispatch_get_main_queue(), ^{
            weakself.qrcodeView.topLab.text = [YcoreStringUtil stringFromTimeInterval:self.expiredInterval];
        });
    }
}

#pragma mark — OverRide
- (void)showWithDuration:(double)duration superView:(UIView *)superView {
    [super showWithDuration:duration superView:superView];
    [self startTimer];
}

- (void)dismiss {
    [self stopTimer];
    [super dismiss];
}

- (void)dealloc {
    [self stopTimer];
}

#pragma mark - 懒加载
- (YcoreRecordSignQrCodeView *)qrcodeView {
    if (!_qrcodeView) {
        _qrcodeView = [[YcoreRecordSignQrCodeView alloc] init];
        _qrcodeView.backgroundColor = [UIColor whiteColor];
        Ycore_WeakSelf(self)
        _qrcodeView.closeBlock = ^{
            [weakself dismiss];
        };
        [self addSubview:_qrcodeView];
    }
    return _qrcodeView;
}
@end


@implementation YcoreRecordSignQrCodeView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)closeBtnClicked {
    if (self.closeBlock) self.closeBlock();
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.topLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(15);
        make.centerX.equalTo(self);
        make.right.equalTo(self.closeBtn.mas_left);
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.right.equalTo(self);
        make.width.mas_equalTo(Ycore_Height(35));
    }];
    
    [self.qrcodeImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.topLab.mas_bottom).offset(15);
        make.centerX.equalTo(self);
        make.height.and.width.mas_equalTo([YcoreDeviceUtil isPad] ? 180 : 120);
        make.left.mas_greaterThanOrEqualTo(5);
    }];
    
    [self.bottomLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self);
        make.left.mas_equalTo(5);
        make.bottom.mas_equalTo(-15);
        make.top.equalTo(self.qrcodeImageView.mas_bottom).offset(15);
    }];
}

#pragma mark - 懒加载
- (UIImageView *)qrcodeImageView {
    if (!_qrcodeImageView) {
        _qrcodeImageView = [[UIImageView alloc] init];
        [self addSubview:_qrcodeImageView];
    }
    return _qrcodeImageView;
}

- (UILabel *)topLab {
    if (!_topLab) {
        _topLab = [[UILabel alloc] init];
        _topLab.textAlignment = NSTextAlignmentCenter;
        _topLab.font = [YcoreFont systemFontOfSize:14];
        _topLab.textColor = Ycore_TextColor_Title;
        [self addSubview:_topLab];
    }
    return _topLab;
}

- (UILabel *)bottomLab {
    if (!_bottomLab) {
        _bottomLab = [[UILabel alloc] init];
        _bottomLab.textAlignment = NSTextAlignmentCenter;
        _bottomLab.font = [YcoreFont systemFontOfSize:14];
        _bottomLab.textColor = Ycore_TextColor_Title;
        [self addSubview:_bottomLab];
    }
    return _bottomLab;
}

- (YcoreButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [[YcoreButton alloc] init];
        CGFloat height = [YcoreDeviceUtil isPad] ? 35 : 15;
        _closeBtn.imageSize = CGSizeMake(height, height);
        _closeBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_closeBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_detect_fail"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_closeBtn];
    }
    return _closeBtn;
}
@end
