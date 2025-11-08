//
//  YcoreRecordBottomFunctionView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreRecordBottomFunctionView.h"
#import "YcoreButton.h"
#import "YcoreVolumeView.h"

@interface YcoreRecordBottomFunctionView ()

@property (nonatomic,strong) UIView *contentView;

/** 网络状态 */
@property (nonatomic,strong) YcoreNetworkStateView *networkView;
/** 前后摄像头开关 */
@property (nonatomic,strong) YcoreButton *cameraBtn;
/** 语音播报开关 */
@property (nonatomic,strong) YcoreButton *voiceBtn;
/** 采集声音大小 */
@property (nonatomic,strong) YcoreVolumeView *volumeView;
/** 日期 */
@property (nonatomic,strong) UILabel *dateLab;
/** 上一个 */
@property (nonatomic,strong) YcoreButton *backBtn;
/** 下一个 */
@property (nonatomic,strong) YcoreButton *nextBtn;
/** 保存视频 */
@property (nonatomic,strong) UIButton *saveBtn;
/** 退出 */
@property (nonatomic,strong) YcoreButton *exitBtn;
/** 开始录制 */
@property (nonatomic,strong) YcoreButton *startBtn;

@end

@implementation YcoreRecordBottomFunctionView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setVoiceState:(BOOL)voiceState {
    _voiceState = voiceState;
    self.voiceBtn.selected = voiceState;
}

- (void)setShouldShowSaveBtn:(BOOL)shouldShowSaveBtn {
    _shouldShowSaveBtn = shouldShowSaveBtn;
    self.nextBtn.hidden = shouldShowSaveBtn;
    self.saveBtn.hidden = !shouldShowSaveBtn;
}

- (void)updateVolume:(CGFloat)volume {
    self.volumeView.volumeValue = volume;
}

- (void)updateDate:(NSString *)date {
    self.dateLab.text = date;
}

- (void)hiddenActionBtns:(BOOL)hidden {
    if (hidden) {
        self.nextBtn.hidden = YES;
        self.backBtn.hidden = YES;
        self.saveBtn.hidden = YES;
    }
    else {
        self.backBtn.hidden = NO;
        self.nextBtn.hidden = self.shouldShowSaveBtn;
        self.saveBtn.hidden = !self.shouldShowSaveBtn;
    }
}

- (void)setNeworkState:(YcoreNetPingState)networkState {
    self.networkView.networkState = networkState;
}

#pragma mark — 响应事件
- (void)cameraBtnClicked {
    if (self.cameraBlock) self.cameraBlock();
}

- (void)voiceBtnClicked {
    self.voiceBtn.selected = !self.voiceBtn.isSelected;
    if (self.voiceBlock) self.voiceBlock();
}

- (void)backBtnClicked {
    if (self.backBlock) self.backBlock();
}

- (void)nextBtnClicked {
    if (self.nextBlock) self.nextBlock();
}

- (void)saveBtnClicked {
    if (self.saveBlock) self.saveBlock();
}

- (void)exitBtnClicked {
    self.exitBtn.hidden = YES;
    self.startBtn.hidden = YES;
    self.backBtn.hidden = NO;
    self.nextBtn.hidden = NO;
    if (self.exitBlock) self.exitBlock();
}

- (void)startBtnClicked {
    if (self.startBlock) {
        BOOL res = self.startBlock();
        if (res) {
            self.exitBtn.hidden = YES;
            self.startBtn.hidden = YES;
            self.backBtn.hidden = NO;
            self.nextBtn.hidden = NO;
        }
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    CGFloat height = [YcoreDeviceUtil isPad] ? 60 : 40;
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(3);
        make.left.mas_equalTo(3);
        make.bottom.mas_equalTo(-3);
        make.centerX.equalTo(self);
        make.height.mas_equalTo(height);
    }];
    
    [self.networkView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(15);
        make.centerY.equalTo(self.cameraBtn);
        make.height.width.mas_equalTo(self.cameraBtn.imageSize.height);
    }];
    
    [self.cameraBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.networkView.mas_right).offset(5);
        make.width.mas_equalTo(height);
        make.centerY.and.height.equalTo(self.contentView);
    }];
    
    [self.voiceBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(self.cameraBtn.mas_right).offset(7);
//        make.centerY.and.height.equalTo(self.contentView);
        make.left.equalTo(self.cameraBtn.mas_right).offset(15);
        make.width.and.height.mas_equalTo(15);
        make.centerY.equalTo(self.contentView);
    }];
    
    [self.volumeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.voiceBtn.mas_right).offset(5);
        make.centerY.equalTo(self.contentView);
        make.width.mas_equalTo(Ycore_Width(70));
        make.height.mas_equalTo(5);
    }];
    
    [self.dateLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.height.equalTo(self.contentView);
        make.left.equalTo(self.volumeView.mas_right);
        make.right.equalTo(self.backBtn.mas_left);
    }];
    
    [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.equalTo(self.contentView.mas_width).multipliedBy(160/634.0);
        make.centerY.and.height.and.right.equalTo(self.contentView);
    }];
    
    [self.backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.nextBtn.mas_left);
        make.width.and.height.and.centerY.equalTo(self.nextBtn);
    }];
    
    [self.saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.centerY.and.width.and.height.equalTo(self.nextBtn);
    }];
    
    [self.exitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.backBtn);
    }];
    
    [self.startBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.nextBtn);
    }];
    
    self.backBtn.hidden = YES;
    self.nextBtn.hidden = YES;
}

#pragma mark - 懒加载
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.layer.cornerRadius = 5;
        _contentView.layer.masksToBounds = YES;
        _contentView.backgroundColor = ycore_ColorHex(@"#D8D8D8");
        [self addSubview:_contentView];
    }
    return _contentView;
}

- (YcoreNetworkStateView *)networkView {
    if (!_networkView) {
        _networkView = [[YcoreNetworkStateView alloc] init];
        [self addSubview:_networkView];
    }
    return _networkView;
}

-(YcoreButton *)cameraBtn {
    if (!_cameraBtn) {
        _cameraBtn = [[YcoreButton alloc] init];
        CGFloat height = [YcoreDeviceUtil isPad] ? 32 : 17;
        _cameraBtn.imageSize = CGSizeMake(height, height);
        _cameraBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_cameraBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_camera"] forState:UIControlStateNormal];
        [_cameraBtn addTarget:self action:@selector(cameraBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_cameraBtn];
    }
    return _cameraBtn;
}

- (YcoreButton *)voiceBtn {
    if (!_voiceBtn) {
        _voiceBtn = [[YcoreButton alloc] init];
        _voiceBtn.userInteractionEnabled = NO;
        _voiceBtn.margin = 8;
        _voiceBtn.glw_font = [YcoreFont systemFontOfSize:14];
        _voiceBtn.imageSize = CGSizeMake(15, 15);
//        [_voiceBtn setTitle:@"已开启" forState:UIControlStateNormal];
//        [_voiceBtn setTitle:@"已关闭" forState:UIControlStateSelected];
        [_voiceBtn setTitleColor:Ycore_TextColor_SubTitle forState:UIControlStateNormal];
        [_voiceBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_sound_open"] forState:UIControlStateNormal];
        [_voiceBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_sound_close"] forState:UIControlStateSelected];
        [_voiceBtn addTarget:self action:@selector(voiceBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_voiceBtn];
    }
    return _voiceBtn;
}

- (YcoreVolumeView *)volumeView {
    if (!_volumeView) {
        _volumeView = [[YcoreVolumeView alloc] init];
        _volumeView.layer.cornerRadius = 2.5;
        _volumeView.layer.masksToBounds = YES;
        _volumeView.backgroundColor = ycore_ColorHex(@"#B0B0B0");
        [self.contentView addSubview:_volumeView];
    }
    return _volumeView;
}

- (UILabel *)dateLab {
    if (!_dateLab) {
        _dateLab = [[UILabel alloc] init];
        _dateLab.textAlignment = NSTextAlignmentCenter;
        _dateLab.textColor = [UIColor blackColor];
        _dateLab.font = [UIFont systemFontOfSize:12];
        [self.contentView addSubview:_dateLab];
    }
    return _dateLab;
}

- (YcoreButton *)backBtn {
    if (!_backBtn) {
        _backBtn = [[YcoreButton alloc] init];
        _backBtn.margin = 8;
        _backBtn.glw_font = [YcoreFont systemFontOfSize:16];
        _backBtn.imageSize = CGSizeMake(15, 15);
        _backBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _backBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _backBtn.backgroundColor = ycore_ColorHex(@"#797979");
        [_backBtn setTitle:@"上一步" forState:UIControlStateNormal];
        [_backBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_backBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_back"] forState:UIControlStateNormal];
        [_backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_backBtn];
    }
    return _backBtn;
}

- (YcoreButton *)nextBtn {
    if (!_nextBtn) {
        _nextBtn = [[YcoreButton alloc] init];
        _nextBtn.margin = 8;
        _nextBtn.glw_font = [YcoreFont systemFontOfSize:16];
        _nextBtn.imageSize = CGSizeMake(15, 15);
        _nextBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _nextBtn.layoutType = YcoreButtonContentLayoutTypeRightImage;
        _nextBtn.backgroundColor = Ycore_MainColor;
        [_nextBtn setTitle:@"下一步" forState:UIControlStateNormal];
        [_nextBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_nextBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_next"] forState:UIControlStateNormal];
        [_nextBtn addTarget:self action:@selector(nextBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_nextBtn];
    }
    return _nextBtn;
}

- (UIButton *)saveBtn {
    if (!_saveBtn) {
        _saveBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _saveBtn.backgroundColor = Ycore_MainColor;
        _saveBtn.hidden = YES;
        [_saveBtn setTitle:@"保存视频" forState:UIControlStateNormal];
        [_saveBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_saveBtn addTarget:self action:@selector(saveBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_saveBtn];
    }
    return _saveBtn;
}

- (YcoreButton *)exitBtn {
    if (!_exitBtn) {
        _exitBtn = [[YcoreButton alloc] init];
        _exitBtn.margin = 8;
        _exitBtn.glw_font = [YcoreFont systemFontOfSize:16];
        _exitBtn.imageSize = CGSizeMake(15, 15);
        _exitBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _exitBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        _exitBtn.backgroundColor = ycore_ColorHex(@"#797979");
        [_exitBtn setTitle:@"退出" forState:UIControlStateNormal];
        [_exitBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_exitBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_back"] forState:UIControlStateNormal];
        [_exitBtn addTarget:self action:@selector(exitBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_exitBtn];
    }
    return _exitBtn;
}

- (YcoreButton *)startBtn {
    if (!_startBtn) {
        _startBtn = [[YcoreButton alloc] init];
        _startBtn.margin = 8;
        _startBtn.glw_font = [YcoreFont systemFontOfSize:16];
        _startBtn.imageSize = CGSizeMake(15, 15);
        _startBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _startBtn.layoutType = YcoreButtonContentLayoutTypeRightImage;
        _startBtn.backgroundColor = Ycore_MainColor;
        [_startBtn setTitle:@"开始录制" forState:UIControlStateNormal];
        [_startBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_startBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_next"] forState:UIControlStateNormal];
        [_startBtn addTarget:self action:@selector(startBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_startBtn];
    }
    return _startBtn;
}
@end
