//
//  YcoreRecordPreviewViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreRecordPreviewViewController.h"

///view
#import "YcoreTextNoticeView.h"
#import "YcoreVideoPreviewView.h"

@interface YcoreRecordPreviewViewController ()

@property (nonatomic,strong) UIView *mainView;

/** 录制注意事项 */
@property (nonatomic,strong) YcoreTextNoticeView *noticeView;

@end

@implementation YcoreRecordPreviewViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self setupView];
    
    [self setupVideoPreview];
}

- (void)setNotice:(NSAttributedString *)notice {
    
    if ([self shouldHiddenNotice]) {
        return;
    }
    
    _notice = notice;
    if ([notice isKindOfClass:[NSAttributedString class]] && notice.length > 0) {
        self.noticeView.hidden = NO;
        self.noticeView.notice = notice;
    }
    else {
        self.noticeView.hidden = YES;
    }
}

- (void)setDurationString:(NSString *)durationString {
    [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.preview.duration = durationString;
    }];
}

- (void)setFaceNumberLabHidden:(BOOL)isHidden {
    [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.preview.hiddenFaceNumberLab = isHidden;
    }];
}


- (void)showRecognizeAssistViewWithRoleType:(YcoreRTCIdentityType)roleType type:(YcorePreviewAssistViewType)type {
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserContainRoleType:roleType];
    [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (user == obj) {
            obj.preview.recognizeAssistViewType = type;
            obj.preview.hiddenRecognizeAssistView = NO;
        }
        else {
            obj.preview.hiddenRecognizeAssistView = YES;
        }
    }];
}

- (void)hiddenRecognizeAssistView {
    [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        obj.preview.hiddenRecognizeAssistView = YES;
    }];
}

/** 是否隐藏录制注意事项 */
- (BOOL)shouldHiddenNotice {
    return NO;//[YcoreConfiguration sharedInstance].externalType == YcoreUseSDKExternalType_App;
}

- (void)setRemoteNetworkQuality:(NSArray<YcoreNetworkQualityModel *> *)remoteNetworkQuality {
    [remoteNetworkQuality enumerateObjectsUsingBlock:^(YcoreNetworkQualityModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserById:obj.userId];
        user.preview.networkState = obj.state;
    }];
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self.mainView mas_makeConstraints:^(MASConstraintMaker *make) {
        if (!self.isRTC) {
            make.top.and.left.and.right.equalTo(self.view);
            make.height.equalTo(self.view.mas_height).multipliedBy(0.5).offset(-2.5);
        }
        else {
            make.edges.equalTo(self.view);
        }
    }];
    
    [self.noticeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mainView.mas_bottom).offset(5);
        make.left.and.right.and.bottom.equalTo(self.view);
    }];
    
    Ycore_WeakSelf(self)
    [YcoreRTCUserManager sharedInstance].shouldReloadPreViewBlock = ^{
        [weakself setupVideoPreview];
    };
}

- (void)setupVideoPreview {
    [self.mainView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    Ycore_WeakSelf(self)
    NSArray *arr = [YcoreRTCUserManager sharedInstance].userList;
    [[YcoreRTCUserManager sharedInstance].userList enumerateObjectsUsingBlock:^(YcoreRTCUserModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.available && obj.preview) {
            [weakself.mainView addSubview:obj.preview];
        }
    }];
    
    if (!self.isRTC) {
        [weakself.mainView.subviews mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.mainView);
        }];
    }
    else {
        NSArray *previews = self.mainView.subviews;
        if (Ycore_ValidArray(previews)) {
            if (previews.count == 1) {
                [previews.firstObject mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.edges.equalTo(self.mainView);
                }];
            }
            else {
                [previews mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.and.right.equalTo(self.mainView);
                }];
                
                [previews mas_distributeViewsAlongAxis:MASAxisTypeVertical withFixedSpacing:5 leadSpacing:0 tailSpacing:0];
            }
        }
    }
}

#pragma mark - 懒加载

- (UIView *)mainView {
    if (!_mainView) {
        _mainView = [[UIView alloc] init];
        [self.view addSubview:_mainView];
    }
    return _mainView;
}

- (YcoreTextNoticeView *)noticeView {
    if (!_noticeView) {
        _noticeView = [[YcoreTextNoticeView alloc] init];
        _noticeView.layer.cornerRadius = 5;
        _noticeView.layer.masksToBounds = YES;
        _noticeView.backgroundColor = Ycore_BGColor;
        _noticeView.hidden = [self shouldHiddenNotice];
        _noticeView.title = @"录制注意事项";
        [self.view addSubview:_noticeView];
    }
    return _noticeView;
}
@end
