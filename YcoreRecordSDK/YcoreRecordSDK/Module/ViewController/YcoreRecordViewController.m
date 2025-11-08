//
//  YcoreRecordViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/23.
//

#import "YcoreRecordViewController.h"

#import <YYModel.h>
#import "YCORecordSDK.h"
#import "YcoreNotificationConfig.h"

///manager
#import "YCOHttpManager.h"
#import "YCoreUserManager.h"
#import "YcoreNetDateManager.h"
#import "YcoreRTCUserManager.h"

///db
#import "YcoreTipDAO.h"
#import "YcoreFileDAO.h"
#import "YcoreTransactionDAO.h"

///logic
#import "YcoreRecordLogic.h"

///view
#import "UIImage+YcoreAdd.h"
#import "YcoreProgressHUD.h"
#import "YcoreMessageAlert.h"
#import "YcoreRecordIpadHeaderView.h"
#import "YcoreRecordBottomFunctionView.h"

///vc
#import "YcoreDrawingSignViewController.h"
#import "YcoreRecordTipsViewController.h"
#import "YcoreRecordPreviewViewController.h"

///debug
#import <Photos/Photos.h>
#import <MoonLight.h>
#import "YcLogTool.h"
#import "NSArray+YcoreAdd.h"

@interface YcoreRecordViewController ()<MoonLightDelegate>

@property (nonatomic,strong) YcoreRecordIpadHeaderView *headerView;
@property (nonatomic,strong) YcoreRecordBottomFunctionView *bottomView;
@property (nonatomic,strong) YcoreRecordPreviewViewController *previewVC;
@property (nonatomic,strong) YcoreRecordTipsViewController *tipsVC;
@property (nonatomic,strong) YcoreProgressHUD *faceLocationHud;
@property (nonatomic,strong) YcoreMessageAlert *alert;

@property (nonatomic,strong) YCORecordSDK *sdk;
@property (nonatomic,strong) YcoreRecordLogic *logic;
@property (nonatomic,assign) BOOL isViewDidAppear;///是否页面已出现。录屏要在view出现之后再开启，才能保证录制出的视频内容正常。
@property (nonatomic,assign) BOOL isGetNetDate;///是否已经获取到网络时间
@property (nonatomic,assign) BOOL isGetLocation;///是否已经获取到定位
@property (nonatomic,assign) BOOL isConfigIM;///是否已经初始化IM
@property (nonatomic,assign) BOOL isShowPreView;
@property (nonatomic,assign) BOOL isPrepareRecord;///是否正在或者以经准备好了录制

@property (nonatomic,strong) YcoreFileBean *file;
@property (nonatomic,strong) YcoreNetDateManager *netDateManager;

@property (nonatomic,assign) BOOL isSureExit;///只针对录制发生异常时，需要在保存成功后， 才可退出。一般此值默认值为YES。
@property (nonatomic,assign) BOOL isVideoSaved;///视频是否已经保存
@property (nonatomic,assign) BOOL isNormalFinishedRecord;///是否正常结束的录制，YES：点击保存视频结束的录制，NO异常保存结束视频的录制。

@property (nonatomic,strong) MoonLight *moonLight;

@property (nonatomic,strong) UILabel *cpuLab;

@end

@implementation YcoreRecordViewController
{
    dispatch_source_t timer;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self saveInsuranceNo];
}
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
//    if (DEBUG) {
//        NSString *path = [[NSBundle mainBundle] pathForResource:@"tips" ofType:@"json"];
//        NSData *jdata = [[NSData alloc]initWithContentsOfFile:path];
//        id obj = [NSJSONSerialization JSONObjectWithData:jdata options:NSJSONReadingAllowFragments error:nil];
//        self.tipJsonString = [obj yy_modelToJSONString];
//    }
    
    self.view.backgroundColor = [UIColor whiteColor];
    
    self.hiddenNaviBar = YES;
    [self configSDK];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:YES];
    if (_isViewDidAppear) {
        return;
    }
    _isViewDidAppear = YES;
    Ycore_WeakSelf(self)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakself setupView];
        [weakself prepareRecord];
        YcLogInfo(@"%@ screen bounds == %@, orientation == %ld, statusBarOrientation == %ld", NSStringFromClass([self class]), NSStringFromCGRect(Ycore_Screen_Bounds), [UIDevice currentDevice].orientation, [UIApplication sharedApplication].statusBarOrientation);
    });
    
    _moonLight = [[MoonLight alloc]initWithDelegate:self timeInterval:10];
    
    [_moonLight startTimer];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [[UIApplication sharedApplication] setIdleTimerDisabled:NO];
    [[NSUserDefaults standardUserDefaults] removeObjectForKey:YcoreInsuranceNoKey];
}

- (void)dealloc {
    NSLog(@"%@ dealloc", NSStringFromClass([self class]));
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
}

- (void)back {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [_moonLight stopTimer];
    [self stopCurrentAction];
    if (self.needNetDate) [self.netDateManager stopUpdateNetDate];
    
    if (self.backBlock) self.backBlock();
    
    ///删除缓存文件
    [self.logic deleteCache];
    
    if (self.isVideoSaved)
        [[NSNotificationCenter defaultCenter] postNotificationName:YcoreRecordDidFinishNotification object:nil];
    else
        [self.sdk cancelRcord];
    
    if (self.presentingViewController) {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
    else if (self.navigationController) {
        [self.navigationController popViewControllerAnimated:YES];
    }
    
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

- (BOOL)prefersHomeIndicatorAutoHidden {
    return YES;
}

#pragma mark — 响应事件
- (void)cameraBtnClicked {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    [self.sdk switchCamera];
}
//获取insuranceNo:开始双录后，所有请求的消息头添加业务单号x-vcs-insuranceNo
- (void)saveInsuranceNo {
    YcoreTransactionBean *bean = [YcoreTransactionDAO getTransactionById:self.transactionId];
      NSArray *transactionMetas = [NSArray yc_arrayWithJsonString:bean.transactionMeta];
      NSString *insuranceNo = @"";
      for(NSDictionary *dic in transactionMetas) {
          if ([[dic valueForKey:@"key"] isEqualToString:@"insuranceNo"]) {
              insuranceNo = [dic valueForKey:@"value"];
          }
      }
    [[NSUserDefaults standardUserDefaults] setValue:insuranceNo forKey:YcoreInsuranceNoKey];
}

/** 上一步 */
- (void)backBtnClicked {
    
    if (self.isShowPreView) {
        self.isShowPreView = NO;
        [self.tipsVC hiddenPreCheckView];
        [self reloadCurrentNode];
    }
    else if ([self.logic willCancelRecordIfToDoBackAction]) {
        [self.logic ttsPlayOrPause:YES];
        [self.logic backAction];
    }
    else {
        [self stopCurrentAction];
        [self.logic backAction];
    }
}

/** 下一步 */
- (void)nextBtnClicked {
    ///首先判断当前话术子环节内容是够全部勾选
    if (![self.logic isCompletedOfCurrentSubTipModel]) {
        if ([self.logic canSkip]) {
            self.alert.showAction();
        }
        else {
            [self.hud warningWithMessaege:@"请先完成当前页面所有操作"];
        }
    }
    else {
        [self stopCurrentAction];
        [self.logic nextAction];
    }
}

/** 保存视频 */
- (void)saveBtnClicked {
    if (![self.logic.tipManager isCompletedOfCurrentSubTipModel]) {
        [self.hud warningWithMessaege:@"请先完成当前页面所有操作"];
        return;
    }
    
    self.isNormalFinishedRecord = YES;
    [self.hud loadingWithMessage:@"保存视频中..."];
    [self.logic saveVideoHandler];
    [self finishRecord];
}

#pragma mark — Http (网络请求)
/** 获取签名二维码 */
- (void)downloadSignQrcode {
    [self.hud loadingWithMessage:@"获取签名二维码中..."];
    Ycore_WeakSelf(self)
    [self.logic getSignQrcodeWithCompletion:^(NSAttributedString * _Nullable remark, NSTimeInterval expiredInterval, UIImage * _Nullable qrcodeImage, YCOBaseError * _Nullable error) {
        if (error == nil) {
            [weakself.hud dismiss];
            ///展示二维码
            [weakself.tipsVC showQrcodeWithImage:qrcodeImage remark:remark expiredInterval:expiredInterval];
        }
        else {
            [weakself.hud warningWithMessaege:error.localizedDescription];
        }
    }];
}

/** 获取签名图片 */
- (void)downloadSignImage {
    [self.hud loadingWithMessage:@"获取签名图片中..."];
    Ycore_WeakSelf(self)
    [self.logic getSignImageWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error == nil) {
            [weakself.hud dismiss];
        }
        else {
            [weakself.hud warningWithMessaege:error.localizedDescription];
        }
    }];
}

- (void)uploadSignImage {
    [self.hud loadingWithMessage:@"上传签名图片中..."];
    Ycore_WeakSelf(self)
    [self.logic uploadSignImageWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error == nil) {
            [weakself.hud dismiss];
        }
        else {
            [weakself.hud warningWithMessaege:error.localizedDescription];
        }
    }];
}

/** 下载pdf文件 */
- (void)downloadPDFFile {
    [self.hud loadingWithMessage:@"生成PDF中..."];
    Ycore_WeakSelf(self)
    [self.logic getPDFFileWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error == nil) {
            [weakself.hud dismiss];
            ///展示pdf文件
            [weakself reloadPopView];
        }
        else {
            [weakself.hud warningWithMessaege:@"合成PDF失败"];
        }
    }];
}

/** 下载业务员执业证 */
- (void)downloadAgentLicense {
    [self.hud loadingWithMessage:@"获取执业证中..."];
    Ycore_WeakSelf(self)
    [self.logic getAgentLicenseWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error == nil) {
            [weakself.hud dismiss];
            ///展示执业证
            [weakself reloadPopView];
        }
        else {
            [weakself.hud warningWithMessaege:error.localizedDescription];
        }
    }];
}

- (void)downloadImageWithFileName:(NSString  *)fileName {
    [self.hud loadingWithMessage:[NSString stringWithFormat:@"下载%@中...", fileName]];
    Ycore_WeakSelf(self)
    [self.logic getImageFileWithCompletion:^(YCOBaseError * _Nullable error) {
        if (error == nil) {
            [weakself.hud dismiss];
            ///展示执业证
            [weakself reloadPopView];
        }
        else {
            [weakself.hud warningWithMessaege:error.localizedDescription];
        }
    }];
    
}

/** 身份证识别 */
- (void)detectIdCardWithImage:(UIImage *)image subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.logic detectIdCardOfSubTipModel:subTipModel image:image completion:^(YCOBaseError * _Nullable error) {
        [weakself reloadListView];
        if (error)
            [weakself.hud warningWithMessaege:error.localizedDescription];
        else
            // 识别成功，隐藏识别辅助框
            [weakself.previewVC hiddenRecognizeAssistView];
    }];
}

/** 印章识别 */
- (void)detectSealWithImage:(UIImage *)image subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.logic detectSealOfSubTipModel:subTipModel image:image completion:^(YCOBaseError * _Nullable error) {
        [weakself.previewVC hiddenRecognizeAssistView];
        [weakself reloadListView];
    }];
}

/** 文字识别 */
- (void)detectTextWithImage:(UIImage *)image subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.logic detectTextOfSubTipModel:subTipModel image:image completion:^(YCOBaseError * _Nullable error) {
        [weakself.previewVC hiddenRecognizeAssistView];
        [weakself reloadListView];
    }];
}

/** 人脸核验 */
- (void)checkFaceWithImage:(UIImage *)image subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.hud loadingWithMessage:@"认证中..."];
    [self.logic checkFaceOfSubTipModel:subTipModel image:image completion:^(YCOBaseError * _Nullable error) {
        [weakself.hud dismiss];
        if (![weakself.logic isCurrentSubTipModel:subTipModel]) {
            return;
        }
        YcoreRecognitionState state = !error ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
        [weakself.logic faceCehckFinishedWithResult:state errorMsg:error.localizedDescription];
        // 识别成功，隐藏识别辅助框
        if (!error) [weakself.previewVC hiddenRecognizeAssistView];
        [weakself reloadListView];
    }];
}

#pragma mark — Other
- (void)stopCurrentAction {
    
    if ([self isASR]) {
        [self stopASR];
    }
    
    [self stopTTS];
    [self stopFaceLocation];
    [self hiddenRecognizeAssistView];
}

- (void)stopTTS {
    if ([self isTTS]) {
        [self.sdk stopTTS];
        [self.logic ttsFinishedHandler:NO];
    }
}

- (void)stopASR {
    if ([self isASR]) {
        [self.sdk stopASR];
    }
}

- (void)stopOCR {
    if ([self isOCR]) {
        [self.sdk stopOCR];
    }
}

- (void)hiddenRecognizeAssistView {
    [self.previewVC hiddenRecognizeAssistView];
}

- (void)stopFaceLocation {
    [self.logic stopFaceLocation];
}

- (void)recognizeIdCardWithRoleType:(YcoreRTCIdentityType)roleType name:(NSString *)name cardNum:(NSString *)num subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.sdk snapshotWithRoleType:roleType completion:^(UIImage * _Nonnull image) {
        [weakself detectIdCardWithImage:image subTipModel:subTipModel];
    }];
}

- (void)recognizeSealWithRoleType:(YcoreRTCIdentityType)roleType sealContent:(NSString *)sealContent subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.previewVC showRecognizeAssistViewWithRoleType:roleType type:YcorePreviewAssistViewType_Rectangle];
    [self.sdk snapshotWithRoleType:roleType completion:^(UIImage * _Nonnull image) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself detectSealWithImage:image subTipModel:subTipModel];
        });
    }];
}

- (void)recognizeTextWithRoleType:(YcoreRTCIdentityType)roleType textContent:(NSString *)textContent subTipModel:(YcoreSubTipModel *)subTipModel {
    Ycore_WeakSelf(self)
    [self.previewVC showRecognizeAssistViewWithRoleType:roleType type:YcorePreviewAssistViewType_Rectangle];
    [self.sdk snapshotWithRoleType:roleType completion:^(UIImage * _Nonnull image) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself detectTextWithImage:image subTipModel:subTipModel];
        });
    }];
}

- (void)faceCheckWithWithRoleType:(YcoreRTCIdentityType)roleType name:(NSString *)cardName cardNum:(NSString *)cardNumber subTipModel:subTipModel {
    
    Ycore_WeakSelf(self)
    [self.sdk snapshotWithRoleType:roleType completion:^(UIImage * _Nonnull image) {
        if (![weakself.logic isCurrentSubTipModel:subTipModel]) {
            return;
        }
        [weakself checkFaceWithImage:image subTipModel:subTipModel];
        [weakself reloadListView];
    }];
}

- (void)recognizeQRCodeWithIsRecognizeLocal:(BOOL)isRecognizeLocal {
}

/** 重录 */
- (void)rerecordAtTipIndex:(NSInteger)tipIndex subTipIndex:(NSInteger)subTipIndex {
    if (!self.logic.isStartRecord) {
        [self.hud warningWithMessaege:@"请先点击开始录制"];
        return;
    }
    self.isShowPreView = NO;
    [self.tipsVC hiddenPreCheckView];
    [self.logic rerecordSubTipAtTipIndex:tipIndex subTipIndex:subTipIndex];
}

/** 选中某一节点 */
- (void)selectNodeAtIndex:(NSInteger)index {
    [self.logic selectNodeAtIndex:index];
    [self reloadCurrentNode];
}

- (void)reloadCurrentNode {
    self.tipsVC.currentIndex = self.logic.tipManager.currentTipIndex;
    self.previewVC.notice = [self.logic getNotice];
    [self reloadBotttomView];
    [self reloadListView];
    [self.tipsVC closeTipPopView];
    [self.bottomView hiddenActionBtns:NO];
}

/**
 切换摄像头至指定的位置
 @param front   YES：切换到前置摄像头，NO：切换到后置摄像头。
 */
- (void)switchCameraToFront:(BOOL)front {
    if (front == [self.sdk isPositionFront])
        return;
    [self.sdk switchCamera];
}

#pragma mark — MoonLightDelegate
- (void)captureOutputAppCPU:(float)appCPU systemCPU:(float)systemCPU appMemory:(float)appMemory gpuUsage:(float)gpuUsage gpuInfo:(NSString *)gpuInfo {
    YcLogInfo(@"CPU rate == %lf, appCPU == %lf, systemCPU == %lf, appMemory == %lf, gpuUsage == %lf, gpuInfo == %@", appCPU/systemCPU,appCPU, systemCPU, appMemory, gpuUsage, gpuInfo);
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        weakself.cpuLab.text = [NSString stringWithFormat:@"CPU rate == %lf, appCPU == %lf, systemCPU == %lf, appMemory == %lf", appCPU/systemCPU,appCPU, systemCPU, appMemory];
    });
}

#pragma mark — RecordSDK

- (void)configSDK {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    YcLogInfo(@"transactionId == %@, isRTC == %ld, needNetDate == %ld, needLocation == %ld, requiredLocationAddress == %@, startDuration == %ld", self.transactionId, self.isRTC, self.needNetDate, self.needLocation, self.requiredLocationAddress, self.startDuration);
    
    self.isSureExit = YES;
    
    self.sdk = [[YCORecordSDK alloc] initWithIsRTC:self.isRTC];
    
    if (![YcoreConfiguration sharedInstance].isDebug) [self.sdk openAudioCaptureCheck];
    
    if (self.isRTC) {
        self.sdk.roomId = self.roomId;
        self.sdk.sdkAppId = self.sdkAppId;
        self.sdk.userSig = self.userSig;
        self.sdk.userId = self.userId;
        YcLogInfo(@"configSDK roomId == %@, sdkAppId == %@, userSig == %@, userSig == %@", self.roomId, self.sdkAppId, self.userSig, self.userId);
    }
    
    ///设置视频保存地址
    self.file = [[YcoreFileBean alloc] init];
    self.file.transactionId = self.transactionId;
    self.file.fileId = [YcoreStringUtil uuidStr];
    self.file.title = @"录屏视频";
    self.file.isPlayedVoice = YES;
    self.file.isTRTC = self.isRTC;
    self.file.roomId = self.roomId;
    self.file.fileType = YcoreFileTypeVideo;
    self.file.filePath = [YcoreFileUtil generateVideoRelativePathWithUUID:self.file.fileId];
    
    [self.sdk setReplayScreenVideoPath:[self.file getFullFilePath] keyFrame:[YcoreUserManager sharedInstance].keyFrameValue rate:[YcoreUserManager sharedInstance].rateValue];
    
    Ycore_WeakSelf(self)
    ///刷新采集音频的声音大小
    [self.sdk volumeUpdateBlock:^(double volume) {
        [weakself.bottomView updateVolume:volume];
    }];
    
    // TTS播报进度
    [self.sdk setTTSProgressBlock:^(CGFloat progress) {
        if (weakself.logic.ttsProgressBlock) weakself.logic.ttsProgressBlock(progress);
    }];
    
    ///TTS完成
    [self.sdk setTTSFinishedBlock:^(YCOBaseError * _Nonnull error) {
        if (error) {
            NSString *msg = [NSString stringWithFormat:@"语音合成失败，请点击播报按钮进行重试。\n%@", error.localizedDescription];
            [weakself.hud warningWithMessaege:msg];
        }
        [weakself.logic ttsFinishedHandler:error == nil];
        [weakself reloadListView];
    }];
    
    ///人脸检测
    [self.sdk faceNumResultBlock:^(NSInteger localFaceNumber, NSInteger rtcLocalFaceNumber, NSInteger rtcDistalFaceNumber) {
        [weakself.logic faceLocationFinishedWithLocalFaceNumber:localFaceNumber rtcLocalFaceNumber:rtcLocalFaceNumber rtcDistalFaceNumber:rtcDistalFaceNumber];
    }];
    
    [self.sdk startEnterRoomBlock:^{
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself.hud loadingWithMessage:@"加入房间中..."];
        });
    }];
    
    [self.sdk remoteUserEnterRoomBlock:^(NSString * _Nullable string) {
        NSLog(@"远端进入房间");
        YcLogInfo(@"远端进入房间, userId == %@", string);
        [weakself.logic sendMessageWithType:YcoreIMMessageType_location];
        [weakself.logic resendMessageToUserId:string];
        
        if ([weakself.logic isAllRemoteEnterRoom]) [weakself.logic ttsPlayOrPause:NO];
    }];
    
    // 远端离开房间
    [self.sdk remoteUserLeaveRoomBlock:^(NSString * _Nullable string) {
        NSLog(@"远端离开房间");
        YcLogInfo(@"远端离开房间, userId == %@", string);
        [weakself.logic ttsPlayOrPause:YES];
    }];
    
    ///网络状况回调
    [self.sdk setNeworkQualityUpdateBlock:^(YcoreNetworkQualityModel * _Nonnull localNetworkQuality, NSArray<YcoreNetworkQualityModel *> * _Nullable remoteNetworkQuality) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [weakself.bottomView setNeworkState:localNetworkQuality.state];
            [weakself.previewVC setRemoteNetworkQuality:remoteNetworkQuality];
        });
    }];
}

- (void)configIM {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    
    if (self.isRTC) {
        Ycore_WeakSelf(self)
        [self.logic configIMWithSDKAppID:self.sdkAppId userId:self.userId suerSig:self.userSig completion:^(NSError * _Nullable error) {
            weakself.isConfigIM = error == nil;
            if (error) {
                YcLogError(@"configIM error == %@", error);
                [YcoreMessageAlert alert].title(@"错误提示").message([NSString stringWithFormat:@"即时通讯报错：code = %ld，%@", error.code, error.localizedDescription]).confirmAction(@"重试", ^{
                    [weakself configIM];
                }).cancelAction(@"退出", ^{
                    [weakself back];
                }).showAction();
            }
            else {
                [weakself prepareRecord];
            }
        }];
    }
}

- (void)prepareRecord {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    ///定位
    if (self.needLocation && !self.isGetLocation) {
        [self getLocation];
    }
    
    ///校验定位地址
    else if (self.needLocation && self.isGetLocation && Ycore_ValidString(self.requiredLocationAddress) && ![[self.sdk getAgentLocationAddress] containsString:self.requiredLocationAddress]) {
        Ycore_WeakSelf(self)
        NSString *message = [NSString stringWithFormat:@"业务员当前位置不在%@", self.requiredLocationAddress];
        YcLogError(@"prepareRecord error == %@", message);
        [YcoreMessageAlert alert].title(@"错误提示").message(message).confirmAction(@"重试", ^{
            [weakself getLocation];
        }).cancelAction(@"退出", ^{
            [weakself back];
        }).showAction();
    }
    
    ///获取网络时间
    else if (self.needNetDate && !self.isGetNetDate) {
        self.isGetNetDate = YES;
        [self.netDateManager getNetDate];
        [self prepareRecord];
    }
    
    ///初始化IM
    else if (self.isRTC && !self.isConfigIM) {
        [self configIM];
    }
    
    else if ([self chouldStartRecord]) {
        Ycore_WeakSelf(self)
        self.isPrepareRecord = YES;
        [self.sdk prepareRecordWithRecordDurationDidChanged:^(NSString * _Nullable string) {
            weakself.logic.currentDuration = weakself.sdk.duration;
            weakself.previewVC.durationString = string;
        } completion:^(YCOBaseError * _Nullable error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [weakself.hud dismiss];
                if (error) {
                    BOOL shouldSaveVideo = [weakself.logic chouldSaveVideoInfoWhenRecordIsInterrputed];///是否保存录制视频
                    
                    if (shouldSaveVideo) {
                        
                        [weakself stopCurrentAction];
                        
                        [weakself.hud loadingWithMessage:@"保存视频中..."];
                        weakself.isSureExit = NO;
                        [weakself finishRecord];
                        
                        YcoreMessageAlert *alert = [YcoreMessageAlert alert].title(@"错误提示").message([NSString stringWithFormat:@"录制发生错误：%@，导致录制中断。你可以在视频保存结束后，选择续录或删除重录。", error.localizedDescription]).cancelAction(@"确定", ^{
                            weakself.isSureExit = YES;
                            if (weakself.isVideoSaved)
                                [weakself back];
                        });
                        ///指定alert的superView是为了避免后台唤起时，导致UI刷新的崩溃问题。
                        alert.yc_superView = weakself.view;
                        [alert show];
                        
                        ///app进入后台后，添加后台执行任务，已继续执行视频保存
                        if (error.errorType == YcoreBaseErrorType_YcoreRecordSDK_ApplicationDidEnterBackground) {
                            
                            [weakself.logic startBackgroundTask];
                        }
                    }
                    else {
                        
                        YcLogError(@"prepareRecord error == %@", error);
                        [YcoreMessageAlert alert].title(@"错误提示").message(error.localizedDescription).cancelAction(@"确定", ^{
                                [weakself back];
                        }).showAction();
                    }
                }
            });
        }];
    }
}

/** 开始录制 */
- (BOOL)startRecord {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    
    YcLogInfo(@"app version:%@", [YcoreDeviceUtil getAppVersion]);
    
    [self.sdk startRecord];
    self.logic.isStartRecord = YES;
    self.file.videoStartTime = [NSDate date];
    
    if (!self.logic.isAllTipRecorded) {
        [self.logic doCurrentTipAction];
        [self reloadListView];
    }
    return YES;
}

/** 结束录制 */
- (void)finishRecord {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    
    Ycore_WeakSelf(self)
    [self.sdk finishRecordWithCompletion:^(YCOBaseError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (error) {
                [weakself.hud warningWithMessaege:error.localizedDescription];
            }
            else {
                [weakself.hud dismiss];
                
                ///删除旧的数据
                YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:weakself.transactionId];
//                [transaction deleteAllRelatedInfo];
                
                ///更新续录状态
                transaction.isNormalFinishedRecord = weakself.isNormalFinishedRecord;
                
                ///更新保单的文件上传状态
                transaction.uploadState = YcoreUploadStateNotUpload;
                
                NSString *videoPath = [weakself.file getFullFilePath];
                ///1.获取视频参数信息
                weakself.file.fileSize = [YcoreFileUtil getFileSizeWithPath:videoPath];
                weakself.file.videoDuration = [YcoreFileUtil getVideoDurationWithPath:videoPath];
                ///2.取出缩略图
                NSString *thumbImageName = [YcoreStringUtil uuidStr];
                NSString *thumbImagePath = [YcoreFileUtil generateThumbNailImageRelativePathWithUUID:thumbImageName];
                weakself.file.posterPath = thumbImagePath;
                UIImage *thumbImage = [YcoreFileUtil getVideoThumbNailImageWithVideoPath:videoPath];
                NSString *fullThumbImagePath = [weakself.file getFullPosterPath];
                [UIImageJPEGRepresentation(thumbImage, 0.7) writeToFile:fullThumbImagePath atomically:YES];
                
                NSString *allTips = [weakself.logic.recordTimeList yy_modelToJSONString];
                YcoreTipBean *tip = [[YcoreTipBean alloc] init];
                tip.fileId = weakself.file.fileId;
                tip.transactionId = weakself.transactionId;
                tip.tip = [weakself.logic tipJsonString];
                tip.allTips = allTips;
                
                YcLogInfo(@"YcoreTransactionBean == %@", [transaction yy_modelToJSONString]);
                YcLogInfo(@"YcoreFileBean == %@", [weakself.file yy_modelToJSONString]);
                YcLogInfo(@"YcoreTipBean == %@", [tip yy_modelToJSONString]);
                
                tip.allFiles = [weakself.logic getAllSnapshotInfoJsonString];
                
                
                weakself.isVideoSaved = YES;
                
                if (weakself.file.videoDuration == 0) {
                    [YcoreMessageAlert alert].title(@"异常提示").message(@"检测到当前录制视频异常，建议您在录制结束后，再次预览视频。确认视频是否可以正常播放，如若无法正常播放，请删除并重新录制。").confirmAction(@"确认", ^{
                        if (weakself.isSureExit)
                            [weakself back];
                    }).showAction();
                }
                else {
                    [YcoreTipDAO insertTip:tip];
                    [YcoreFileDAO insertFileWith:weakself.file];
                    [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
                    
                    if (weakself.isSureExit) [weakself back];
                }
            }
        });
    }];
}

/** 取消录制 */
- (void)cancelRecord {
    Ycore_WeakSelf(self)
    [YcoreMessageAlert alert].title(@"提示").message(@"请确认是否要退出双录，退出后视频 将重新录制").confirmAction(@"确认", ^{
        [weakself back];
    }).cancelAction(@"取消", ^{
        [self.logic ttsPlayOrPause:NO];;
    }).showAction();
}

- (BOOL)chouldStartRecord {
    BOOL result = YES;
    result = result && self.isViewDidAppear;
    if (self.needNetDate) {
        result = result && self.isGetNetDate;
    }
    if (self.needLocation) {
        result = result && self.isGetLocation;
        if (Ycore_ValidString(self.requiredLocationAddress)) {
            result = result && [[self.sdk getAgentLocationAddress] containsString:self.requiredLocationAddress];
        }
    }
    if (self.isRTC) {
        result = result && self.isConfigIM;
    }
    
    result = result && !self.isPrepareRecord;
    
    return result;
}

- (BOOL)isTTS {
    YcoreTTSStatus status = [self.sdk ttsStatus];
    BOOL res = NO;
    switch (status) {
        case YcoreTTSStatusStart:
        case YcoreTTSStatusPause:
        case YcoreTTSStatusResume:
            res = YES;
            break;
            
        default:
            break;
    }
    return res;
}

- (BOOL)isASR {
    return [self.sdk isASR];
}

- (BOOL)isOCR {
    return [self.sdk isOCR];
}

- (BOOL)isRecognizeIdCard {
    return [self.logic isIdCardRecognize];
}

- (BOOL)isRecognizeSeal {
    return [self.logic isSealRecognize];
}

- (BOOL)isRecognizeQRCode {
    return [self.sdk isQRCodeRecognize];
}

- (void)getLocation {
    Ycore_WeakSelf(self)
    [self.hud loadingWithMessage:@"定位中..."];
    [self.sdk setLocationUpdateWithCompletion:^(NSString * _Nullable string) {
        NSString *policyholderAddress = [weakself.sdk getPolicyholderLocationAddress];
//        NSString *agentAddress = [weakself.sdk getAgentLocationAddress];
        [weakself.logic sendMessageWithType:YcoreIMMessageType_location];
        if (weakself.needLocation &&
            Ycore_ValidString(weakself.requiredLocationAddress) &&
            Ycore_ValidString(policyholderAddress) &&
            ![policyholderAddress containsString:weakself.requiredLocationAddress]) {
            NSString *message = [NSString stringWithFormat:@"投保人当前位置不在%@", weakself.requiredLocationAddress];
            [YcoreMessageAlert alert].title(@"错误提示").message(message).confirmAction(@"重试", ^{
                [weakself getLocation];
            }).cancelAction(@"退出", ^{
                [weakself back];
            }).showAction();
        }
    }];
    [self.sdk getLocationWithCompletion:^(YCOBaseError * _Nullable error) {
        [weakself.hud dismiss];
        weakself.isGetLocation = error == nil;
        if (error && weakself) {
            [YcoreMessageAlert alert].title(@"错误提示").message(error.localizedDescription).confirmAction(@"重试", ^{
                [weakself getLocation];
            }).cancelAction(@"退出", ^{
                [weakself back];
            }).showAction();
        }
        else {
            [weakself prepareRecord];
        }
    }];
}

#pragma mark — UI相关
/** 加载listView */
- (void)reloadListView {
    [self.tipsVC reloadTipListViewWithDataSource:[self.logic getDataSourceOfListView]
                          userInteractionEnabled:self.logic.isStartRecord voiceContentPlayed:[self.logic voiceContentPlayed]];
    
}

/** 加载popView */
- (void)reloadPopView {
    [self.bottomView hiddenActionBtns:YES];
    [self.tipsVC reloadTipPopViewWithDataSource:[self.logic getDataSourceOfPopView]
                                          title:[self.logic getTitleOfPopView]
                                   alertMessage:[self.logic getAlertMessageOfPopView]
                                      countDown:[self.logic getCountdownOfPopView]
                                    contentType:[self.logic getConntentTypeOfPopView]];
}

/** 展示预检 */
- (void)showPreCheckView {
    self.isShowPreView = YES;
    self.bottomView.shouldShowSaveBtn = YES;
    self.tipsVC.currentIndex = [self.logic getMenuTitles].count - 1;
    [self.tipsVC showPreCheckViewWithDataSource:[self.logic getDataSourceOfPreView]];
}

- (void)reloadBotttomView {
    self.bottomView.shouldShowSaveBtn = NO;
}

/**
 缩放预览view
 @param user 执行缩放的预览端对象
 @param isBig   预览view的当前是否为大屏。如果view当前为大屏，则缩小；反之，如果是小屏，则放大。
 */
- (void)zoomPreviewWithUser:(YcoreRTCUserModel *)user isBig:(BOOL)isBig {
    ///缩小
    if (isBig) {
        [user.preview insertSubview:user.preview.previewView atIndex:0];
        [user.preview.previewView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(user.preview);
        }];
        
    }
    ///放大
    else {
        UIView *preview = user.preview.previewView;
        [self.view addSubview:preview];
        [self.view bringSubviewToFront:preview];
        [preview mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
    }
}

- (void)setupView
{
    [[YcoreRTCUserManager sharedInstance] setLocalUserVideoPreviewLayerView:self.sdk.localPreviewView];
    
    Ycore_WeakSelf(self)
    [YcoreRTCUserManager sharedInstance].zoomBlock = ^(YcoreRTCUserModel * _Nonnull user, BOOL isBig) {
        [weakself zoomPreviewWithUser:user isBig:isBig];
    };
    
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.equalTo(self.view);
    }];
    
    [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.and.bottom.and.right.equalTo(self.view);
    }];
    
    [self.previewVC.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom).offset(3);
        make.left.equalTo(self.view.mas_safeAreaLayoutGuideLeft);
        make.bottom.equalTo(self.bottomView.mas_top).offset(-5);
        make.width.equalTo(self.view.mas_width).multipliedBy(330/1024.0);
//        if ([YcoreDeviceUtil isPhone]) {
//            make.width.equalTo(self.previewVC.view.mas_height).multipliedBy(0.5).offset(-2.5);
//        }
//        else {
//            make.width.equalTo(self.view.mas_width).multipliedBy(330/1024.0);
//        }
    }];
    
    [self.tipsVC.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.bottom.equalTo(self.previewVC.view);
        make.right.mas_equalTo(-3);
        make.left.equalTo(self.previewVC.view.mas_right).offset(3);
    }];
    
    [self.tipsVC reloadMenuWithTitles:[self.logic getMenuTitles]];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (weakself.logic.isAllTipRecorded) {
            [weakself showPreCheckView];
            weakself.previewVC.notice = [self.logic getNotice];
        }
        else
            [weakself reloadCurrentNode];
    });
    
    
    if ([YcoreConfiguration sharedInstance].isDebug) {
        _cpuLab = [[UILabel alloc] init];
        _cpuLab.textColor = [UIColor redColor];
        _cpuLab.font = [UIFont systemFontOfSize:13];
        [self.view addSubview:_cpuLab];
        [_cpuLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(20);
            make.centerX.equalTo(self.view);
        }];
    }
}

#pragma mark - 懒加载

- (YcoreProgressHUD *)faceLocationHud {
    if (!_faceLocationHud) {
        _faceLocationHud = [[YcoreProgressHUD alloc] init];
        _faceLocationHud.yc_superView = self.view;
    }
    return _faceLocationHud;
}

- (YcoreMessageAlert *)alert {
    if (!_alert) {
        _alert = [YcoreMessageAlert alert];
        _alert.yc_superView = self.view;
        Ycore_WeakSelf(self)
        _alert.title(@"提示").message(@"是否要跳过当前环节").cancelAction(@"取消", ^{
            
        }).confirmAction(@"跳过", ^{
            [weakself.logic skipCurrentTip];
            [weakself stopCurrentAction];
            [weakself.logic nextAction];
        });
    }
    return _alert;
}

- (YcoreRecordIpadHeaderView *)headerView {
    if (!_headerView) {
        _headerView = [[YcoreRecordIpadHeaderView alloc] init];
        _headerView.backgroundColor = ycore_ColorHex(@"#F1F6F9");
        [self.view addSubview:_headerView];
    }
    return _headerView;
}

- (YcoreRecordBottomFunctionView *)bottomView {
    if (!_bottomView) {
        _bottomView = [[YcoreRecordBottomFunctionView alloc] init];
        Ycore_WeakSelf(self)
        _bottomView.cameraBlock = ^{
            [weakself cameraBtnClicked];
        };
        _bottomView.backBlock = ^{
            [weakself backBtnClicked];
        };
        _bottomView.nextBlock = ^{
            [weakself nextBtnClicked];
        };
        _bottomView.saveBlock = ^{
            [weakself saveBtnClicked];
        };
        _bottomView.exitBlock = ^{
            [weakself back];
        };
        _bottomView.startBlock = ^{
            return [weakself startRecord];
        };
        
        [_bottomView updateDate:@""];
        if (self.isRTC) {
            [_bottomView updateDate:[NSString stringWithFormat:@"房间号：%@", self.roomId]];
        }
        [self.view addSubview:_bottomView];
    }
    return _bottomView;
}

- (YcoreRecordPreviewViewController *)previewVC {
    if (!_previewVC) {
        _previewVC = [[YcoreRecordPreviewViewController alloc] init];
        _previewVC.isRTC = self.isRTC;
        [self.view addSubview:_previewVC.view];
        [self addChildViewController:_previewVC];
    }
    return _previewVC;
}

- (YcoreRecordTipsViewController *)tipsVC {
    if (!_tipsVC) {
        _tipsVC = [[YcoreRecordTipsViewController alloc] init];
        Ycore_WeakSelf(self)
        
        ///选中节点
        _tipsVC.selectBlock = ^(NSInteger index) {
            if ([weakself.logic selectNodeAtIndex:index]) {
            }
        };
        ///重录
        _tipsVC.rerecordBlock = ^(NSInteger tipIndex, NSInteger subTipIndex) {
            [weakself rerecordAtTipIndex:tipIndex subTipIndex:subTipIndex];
        };
        ///关闭popView
        _tipsVC.popCloseBlock = ^{
            [weakself.logic popViewCloseHandler];
            [weakself.bottomView hiddenActionBtns:NO];
            if ([weakself.logic isTTSOfPDFVoiceContent]) {
                [weakself stopTTS];
            }
        };
        
        [self.view addSubview:_tipsVC.view];
        [self addChildViewController:_tipsVC];
    }
    return _tipsVC;
}

- (YcoreRecordLogic *)logic {
    if (!_logic) {
        _logic = [[YcoreRecordLogic alloc] init];
        _logic.isRTC = self.isRTC;
        _logic.transactionId = self.transactionId;
        _logic.startDuration = self.startDuration;
        [_logic setTips:self.tipJsonString];
        Ycore_WeakSelf(self)
        ///取消录制
        _logic.cancelRecordBlock = ^{
            [weakself cancelRecord];
        };
        ///取消重录
        _logic.cancelRerecordBlock = ^{
            [weakself showPreCheckView];
        };
        ///完成重录
        _logic.finishRerecordBlock = ^{
            [weakself showPreCheckView];
        };
        ///正常录制完成后的最后一个《下一步》回调
        _logic.lastNextActionBlock = ^{
            [weakself showPreCheckView];
        };
        
        ///播报按钮点击回调
        _logic.ttsBlock = ^(NSString * _Nonnull text) {
            [weakself.sdk startTTSWithText:text];
        };
        
        _logic.ttsPlayOrPauseBlock = ^{
            switch (weakself.sdk.ttsStatus) {
                case YcoreTTSStatusPause:
                    [weakself.sdk resumeTTS];
                    break;
                case YcoreTTSStatusStart:
                case YcoreTTSStatusResume:
                    [weakself.sdk pauseTTS];
                    break;
                    
                default:
                    break;
            }
        };
        
        _logic.reloadCurrentNodeViewBlock = ^{
            [weakself reloadCurrentNode];
        };
        
        _logic.reloadListViewBlock = ^{
            [weakself reloadListView];
        };
        
        _logic.reloadPoPViewBlock = ^{
            [weakself reloadPopView];
        };
        
        _logic.replayBlock = ^{
            [weakself stopASR];
            [weakself hiddenRecognizeAssistView];
            [weakself.logic doCurrentTipAction];
            [weakself reloadListView];
        };
        
        _logic.alertMessageBlock = ^(NSString * _Nullable string) {
            [weakself.hud warningWithMessaege:string];
        };
        _logic.loadingAlertMessageBlock = ^(NSString * _Nullable string) {
            [weakself.hud loadingWithMessage:string];
        };
        _logic.dismissAlertMessageBlock = ^{
            [weakself.hud dismiss];
        };
        
        ///语音识别
        _logic.asrBlock = ^(YcoreRTCIdentityType roleType, NSArray<NSString *> * _Nonnull keywords, YcoreSubTipModel * _Nonnull subTipModel) {
            if (!Ycore_ValidArray(keywords)) {
                [weakself.hud warningWithMessaege:@"语音识别内容为空"];
                return;
            }
            [weakself.sdk startASRWithKeywords:keywords roleType:roleType completion:^(BOOL result, NSString * _Nonnull keyword, NSError * _Nullable error) {
                if (![weakself.logic.tipManager.subTipModel isEqual:subTipModel]) {
                    return;
                }
                YcoreRecognitionState state = result ? YcoreRecognitionStateSuccess : YcoreRecognitionStateFail;
                ///更新话术
                [weakself.logic asrFinishedWithResult:state keyword:keyword errorMsg:error.localizedDescription];
                ///更新ui
                [weakself reloadListView];
            }];
        };
        
        // 准备身份证识别
        _logic.prepareIdCardRecognizeBlock = ^(YcoreRTCIdentityType roleType, YcoreSubTipModel * _Nonnull subTipModel) {
            [weakself switchCameraToFront:YES];
            [weakself.previewVC showRecognizeAssistViewWithRoleType:roleType type:YcorePreviewAssistViewType_Rectangle];
        };
        
        ///身份证识别
        _logic.idCardRecognizeBlock = ^(YcoreRTCIdentityType roleType, NSString * _Nonnull cardName, NSString * _Nonnull cardNumber, YcoreSubTipModel * _Nonnull subTipModel) {
            [weakself recognizeIdCardWithRoleType:roleType name:cardName cardNum:cardNumber subTipModel:subTipModel];
        };
        
        ///印章识别
        _logic.sealRecognizeBlock = ^(YcoreRTCIdentityType roleType, NSString * _Nonnull sealContent, YcoreSubTipModel * _Nonnull subTipModel) {
            [weakself recognizeSealWithRoleType:roleType sealContent:sealContent subTipModel:subTipModel];
        };
        
        ///文字识别
        _logic.ocrBlock = ^(YcoreRTCIdentityType roleType, NSString * _Nonnull keyword, YcoreSubTipModel * _Nonnull subTipModel) {
            [weakself recognizeTextWithRoleType:roleType textContent:keyword subTipModel:subTipModel];
        };
        
        ///准备人脸认证
        _logic.prepareFaceCheckBlock = ^(YcoreRTCIdentityType roleType, YcoreSubTipModel * _Nonnull subTipModel) {
            [weakself.previewVC showRecognizeAssistViewWithRoleType:roleType type:YcorePreviewAssistViewType_Circle];
        };
        
        ///人脸认证
        _logic.faceCheckBlock = ^(YcoreRTCIdentityType roleType, NSString * _Nonnull cardName, NSString * _Nonnull cardNumber, YcoreSubTipModel * _Nonnull subTipModel) {
            [weakself faceCheckWithWithRoleType:roleType name:cardName cardNum:cardNumber subTipModel:subTipModel];
        };
        
        ///下载签名二维码
        _logic.willDownloadSignQrcodeBlock = ^(NSString * _Nullable string) {
            if (Ycore_ValidString(string)) {
                [weakself.hud warningWithMessaege:string];
            }
            else {
                [weakself downloadSignQrcode];
            }
        };
        
        ///下载签名图片
        _logic.willDownloadSignImageBlock = ^(NSString * _Nullable string) {
            if (Ycore_ValidString(string)) {
                [weakself.hud warningWithMessaege:string];
            }
            else {
                [weakself downloadSignImage];
            }
        };
        
        ///上传签名图片
        _logic.willUploadSignImageBlock = ^{
            [weakself uploadSignImage];
        };
        
        ///下载pdf文件
        _logic.willDownloadPDFFileBlock = ^{
            [weakself downloadPDFFile];
        };
        
        ///下载业务员执业证
        _logic.willDownloadAgentLicenseBlock = ^{
            [weakself downloadAgentLicense];
        };
        
        _logic.willDownloadImageBlock = ^(NSString * _Nullable string) {
            [weakself downloadImageWithFileName:string];
        };
        
        _logic.startFaceLocationBlock = ^{
            [weakself.sdk startFaceNumDetect];
            [weakself.previewVC setFaceNumberLabHidden:NO];
        };
        
        ///停止人脸检测
        _logic.stopFaceLocationBlock = ^{
            [weakself.sdk stopFaceNumDetect];
            [weakself.previewVC setFaceNumberLabHidden:YES];
        };
        
        _logic.todoNextActionBlock = ^{
            [weakself.alert dismiss];
            [weakself nextBtnClicked];
        };
        
        _logic.closePopViewBlock = ^{
            [weakself.tipsVC closeTipPopView];
        };
        
        _logic.snapShotBlock = ^(YcoreRTCIdentityType roleType) {
            [weakself.sdk snapshotWithRoleType:roleType completion:^(UIImage * _Nonnull image) {
                [weakself.logic snapshotHandler:image];
            }];
        };
    }
    return _logic;
}

- (YcoreNetDateManager *)netDateManager {
    if (!_netDateManager) {
        _netDateManager = [[YcoreNetDateManager alloc] init];
        Ycore_WeakSelf(self)
        _netDateManager.updateNetDateBlock = ^(NSString * _Nonnull netDateString) {
            [weakself.bottomView updateDate:netDateString];
        };
    }
    return _netDateManager;
}

@end
