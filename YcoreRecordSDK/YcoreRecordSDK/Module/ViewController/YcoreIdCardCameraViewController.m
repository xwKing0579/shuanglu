//
//  YcoreIdCardCameraViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/29.
//

#import "YcoreIdCardCameraViewController.h"

#import "YCOCaptureManager.h"

// view
#import "YcoreButton.h"
#import "YcoreMessageAlert.h"
#import "YcoreVideoPreviewView.h"

@interface YcoreIdCardCameraViewController ()<YcoreCaptureManagerDelegate>

@property (nonatomic,strong) UIView *preView;
@property (nonatomic,strong) YcoreHollowAssistView *hollowView;
@property (nonatomic,strong) UIImageView *assistImgView;
@property (nonatomic,strong) YcoreButton *closeBtn;

@property (nonatomic,strong) YCOCaptureManager *captureManager;

@property (nonatomic,strong) YcoreIdCardCaemeraLogic *logic;

@end

@implementation YcoreIdCardCameraViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.hud.userInteractionEnabled = NO;
    [self setupView];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    
    Ycore_WeakSelf(self)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakself setupCapture];
    });
}

- (void)backBtnClicked {
    [self.captureManager stopCapture];
    [self.logic stopDetect];
    [super backBtnClicked];
}

-(BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskLandscapeRight;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return UIInterfaceOrientationLandscapeRight;
}
#pragma mark — 初始化页面
- (void)setupView
{
    CGFloat top = [YcoreDeviceUtil isPad] ? 150 : 50;
    CGFloat width = (MIN(Ycore_ScreenHeight, Ycore_ScreenWidth) - top * 2) * (1301/833.0);
    CGFloat left = (MAX(Ycore_ScreenHeight, Ycore_ScreenWidth) - width)/2.0;
    
    self.view.backgroundColor = [UIColor blackColor];
    
    [self.preView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    self.hollowView.hollowInsets = UIEdgeInsetsMake(top, left, top, left);
    [self.hollowView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    [self.assistImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.centerY.equalTo(self.view);
        make.top.mas_equalTo(top);
        make.width.mas_equalTo(width);
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.assistImgView);
        make.width.height.mas_equalTo(45);
        make.right.equalTo(self.assistImgView.mas_left).offset(-10);
    }];
}

- (void)setupCapture {
    Ycore_WeakSelf(self)
    _captureManager = [[YCOCaptureManager alloc] initWithPreviewView:self.preView];
    _captureManager.delegate = self;
    _captureManager.completion = ^(YCOBaseError * _Nullable error) {
        if (error) {
            [weakself showAlertWithError:error];
        }
        else {
            [weakself.captureManager startCaptureVideo];
            [weakself.logic startDetectWithIsFront:weakself.isFront success:^(NSString * _Nonnull imageBase64Str) {
                if (weakself.cutIdCardBlock) weakself.cutIdCardBlock(imageBase64Str);
                [weakself backBtnClicked];
            } failure:^(YCOBaseError * _Nonnull error) {
                [weakself.hud warningWithMessaege:error.localizedDescription];
            }];
        }
    };
    [_captureManager checkAuthorization];
}

- (void)showAlertWithError:(YCOBaseError *)error {
    [YcoreMessageAlert alert].title(@"错误提示").message(error.localizedDescription).confirmAction(@"退出", ^{
        
    }).showAction();
}

#pragma mark — CaptureDelegate

- (void)ycoreCaptureDidOutputVideoSampleBuffer:(CMSampleBufferRef)videoSampleBuffer {
    [self.logic detectIdCardWithPixelBuffer:CMSampleBufferGetImageBuffer(videoSampleBuffer)];
}

#pragma mark - 懒加载

- (UIView *)preView {
    if (!_preView) {
        _preView = [[UIView alloc] init];
        [self.view addSubview:_preView];
    }
    return _preView;
}

- (YcoreButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [[YcoreButton alloc] init];
        _closeBtn.imageSize = CGSizeMake(35, 35);
        [_closeBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_error"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_closeBtn];
    }
    return _closeBtn;
}

- (YcoreHollowAssistView *)hollowView {
    if (!_hollowView) {
        _hollowView = [[YcoreHollowAssistView alloc] init];
        _hollowView.type = YcorePreviewAssistViewType_Rectangle;
        [self.view addSubview:_hollowView];
    }
    return _hollowView;
}

- (UIImageView *)assistImgView {
    if (!_assistImgView) {
        _assistImgView = [[UIImageView alloc] init];
        _assistImgView.contentMode = UIViewContentModeScaleAspectFit;
        _assistImgView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:self.isFront ?  @"ycore_certificate__camera_id_card_face" : @"ycore_certificate_camera_id_card_emblem"];
        [self.view addSubview:_assistImgView];
    }
    return _assistImgView;
}

- (YcoreIdCardCaemeraLogic *)logic {
    if (!_logic) {
        _logic = [[YcoreIdCardCaemeraLogic alloc] init];
    }
    return _logic;
}

@end
