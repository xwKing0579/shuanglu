//
//  YcoreReadyRecordLogic.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/4/22.
//

#import "YcoreReadyRecordLogic.h"

#import "YcLogTool.h"

///view
#import "YcoreMessageAlert.h"

///tool
#import "YcoreReachability.h"
#import "YcoreAuthorizationUtil.h"

#import "YCOHttpManager.h"
#import "YCOTTSManager.h"
#import "YcoreASRManager.h"
#import "YcoreUserManager.h"
#import "YCOCaptureManager.h"
#import "YCOLocationManager.h"

#import "YcoreConfiguration.h"

@interface YcoreReadyRecordLogic ()<YcoreCaptureManagerDelegate>

@property (nonatomic,strong) NSArray<YcoreReadyRecordFunctionCheckResultModel *> *checkResult;

@property(nonatomic,strong)YcoreReachability *reachability;

@property (nonatomic,strong) YCOTTSManager *ttsManager;

@property (nonatomic,strong) YcoreASRManager *asrManager;
@property (nonatomic,assign) BOOL micphoneAvailable;///麦克风是否可用，标识ASR是否可以正常执行

/** 光线亮度检测 */
@property (nonatomic,strong) YCOCaptureManager *captureManager;
@property (nonatomic,strong) NSDate *date;///光线首次满足条件的时间
@property (nonatomic,assign) CGFloat brightnessCriticalValue;///光线亮度临界值
@property (nonatomic,assign) CGFloat currentBrightnessValue;///光强当前值
@property (nonatomic,strong) dispatch_source_t timer;
@property (nonatomic,assign) BOOL isCaptureBrightness;///标识是否继续检测光线检测
@property (nonatomic,assign) NSInteger timerCount;///计时器执行次数

@property (nonatomic,assign) BOOL isCheck;///是否已经完成检测
@property (nonatomic,assign) BOOL policyRtc;///投保人是否具有远程录制功能
@property (nonatomic,assign) BOOL insureRtc;///被保人是否具有远程录制功能


@end

@implementation YcoreReadyRecordLogic

- (instancetype)init {
    self = [super init];
    if (self) {
        [self.reachability startNotifier];
    }
    return self;
}

- (BOOL)isOKOfCurrentBatteryLevel {
    return [YcoreDeviceUtil getCurrentBatteryLevel] > 0.05;
}

- (BOOL)isOKOfFunctionCheck {
    __block BOOL res = YES;
    [self.checkResult enumerateObjectsUsingBlock:^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.state != YcoreReadyRecordFunctionCheckState_pass) {
            res = NO;
            *stop = YES;
        }
    }];
    return res;
}

- (void)gotoAuthorSetting {
    NSURL *url = [NSURL URLWithString:UIApplicationOpenSettingsURLString];
    [[UIApplication sharedApplication] openURL:url options:@{} completionHandler:^(BOOL success) {
        
    }];
}

- (void)startFunctionCheck {
    [self.checkResult enumerateObjectsUsingBlock:^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.state == YcoreReadyRecordFunctionCheckState_fail) {
            obj.error = nil;
            obj.state = YcoreReadyRecordFunctionCheckState_Idle;
        }
    }];
    
    [self goToCheck];
}

- (void)stopFunctionCheck {
    YcLogInfo(@"YcoreReadyRecordLogic stopFunctionCheck");
    [self.checkResult enumerateObjectsUsingBlock:^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.state == YcoreReadyRecordFunctionCheckState_doing) {
            obj.error = nil;
            obj.state = YcoreReadyRecordFunctionCheckState_Idle;
            switch (obj.type) {
                case YcoreReadyRecordFunctionCheckType_tts:
                    [self.ttsManager stopSpeak];
                    break;
                case YcoreReadyRecordFunctionCheckType_asr:
                    if (self.asrManager.isASR) [self.asrManager stopASR];
                    break;
                case YcoreReadyRecordFunctionCheckType_brightness:
                    if (self.isCaptureBrightness) [self stopBrightnessCheck];
                    break;
                    
                default:
                    break;
            }
        }
    }];
    
    [self updateCheckProgressUI];
}

- (void)getLocationWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOLocationManager sharedInstance] startUpdateLocationWithAddressCompletion:^(BOOL isAuthorized, CLLocation * _Nullable location, NSString * _Nullable address, NSError * _Nullable error) {
        
        NSString *cityName = nil;
        NSString *msg = error.localizedDescription;
        
        if (Ycore_ValidString(address))
            cityName = [address componentsSeparatedByString:@" "].lastObject;
        
        if (!Ycore_ValidString(msg)) {
            if (!isAuthorized)
                msg = @"定位未授权，请在设置中开启权限后重试。";
            else if (!Ycore_ValidString(cityName))
                msg = @"未获取到当前用户所在城市。";
        }
        
        YCOBaseError *err = nil;
        if (msg) {
            err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:msg];
        }
        else
            weakself.city = cityName;
        
        if (completion)
            completion(err);
    }];
}

- (void)checkPrepareInfoOfRecordWithCompletion:(void (^)(YCOBaseError * _Nullable))completion {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] checkPrepareInfoOfRecordWithRecordType:self.isRTC locationCity:self.city success:^(NSDictionary * _Nonnull responseObject) {
        weakself.isCheck = YES;
        NSDictionary *content = responseObject[YcoreResponseContentKey];
        if (Ycore_ValidDictionary(content)) {
            weakself.policyRtc = [content[@"policyRtc"] boolValue];
            weakself.insureRtc = [content[@"insureRtc"] boolValue];
        }
        
        if (completion) completion(nil);
        
    } failure:completion];
}

- (NSString *)createtRoomId
{
    if ([YcoreConfiguration sharedInstance].isDebug) {
        return @"1012345678";
    }
    
    //房间号 = 项目编号（2位） + 时间戳后7位（m毫秒）+随机数（0-9）
    
    //项目编号
    NSString *progrectNumber = @"10";
    
    //中间7位
    NSTimeInterval timeStamp = [[NSDate date] timeIntervalSince1970];
    NSString *string = [NSString stringWithFormat:@"%.0f", timeStamp];
    string = [string substringFromIndex:string.length - 7];
    
    //随机数
    NSInteger rand = arc4random() % 10;
    
    NSMutableString *roomId = [NSMutableString string];
    [roomId appendString:progrectNumber];
    [roomId appendString:string];
    [roomId appendString:[NSString stringWithFormat:@"%ld", rand]];
    return [roomId copy];
}

#pragma mark —---------------------------------------------- Private

- (void)checkVideo {
    
    [YcoreAuthorizationUtil handleVideoAuthorizationWithCompletion:^(YcoreAuthorizationStatus status) {
        
        YCOBaseError *error = nil;
        
        YcoreReadyRecordFunctionCheckState state = [YcoreAuthorizationUtil isAvailableVideo] ? YcoreReadyRecordFunctionCheckState_pass : YcoreReadyRecordFunctionCheckState_fail;
        
        if (state == YcoreReadyRecordFunctionCheckState_fail)
            error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Camera_Unavailable];
        
        [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_video state:state error:error];
    }];
}

- (void)checkAudio {
    [YcoreAuthorizationUtil handleAudioAuthorizationWithCompletion:^(YcoreAuthorizationStatus status) {
        
        YCOBaseError *error = nil;
        
        YcoreReadyRecordFunctionCheckState state = [YcoreAuthorizationUtil isAvailableAudio] ? YcoreReadyRecordFunctionCheckState_pass : YcoreReadyRecordFunctionCheckState_fail;
        
        if (state == YcoreReadyRecordFunctionCheckState_fail)
            error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Microphone_Unavailable];
        
        [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_audio state:state error:error];
        
    }];
}

- (void)checkTTS {
    
    Ycore_WeakSelf(self)
    [YcoreMessageAlert alert].title(@"提示").message(@"点击‘开始播报’后，app会播报一段语音。请在播报结束之后，确认是否可以清晰听到。").confirmAction(@"开始播报", ^{
        [weakself showLoadingHudWithtext:@"语音合成播报中..." type:YcoreReadyRecordFunctionCheckType_tts];
        [weakself adjustSystemVolume];
        [weakself.ttsMananger startSpeak];
    }).showAction();
}

#pragma mark — ASR检测
- (void)checkASR {
    if (![YcoreAuthorizationUtil isAvailableAudio]) {
        [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_asr
                                  state:YcoreReadyRecordFunctionCheckState_fail
                                  error:[[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Microphone_Unavailable]];
        return;
    }
    
    self.micphoneAvailable = NO;
    
    NSString *key = @"明白";
    NSString *str1 = [NSString stringWithFormat:@"'%@'", key];
    NSString *str = [NSString stringWithFormat:@"点击‘开始识别’后的10秒内，清晰的说出%@两字。app会自动检查识别是否正常。", str1];
    NSMutableAttributedString *msg = [[NSMutableAttributedString alloc] initWithString:str];
    NSRange range = [str rangeOfString:str1];
    [msg setAttributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:14]} range:NSMakeRange(0, str.length)];
    [msg setAttributes:@{NSForegroundColorAttributeName : Ycore_MainColor, NSFontAttributeName : [YcoreFont systemFontOfSize:18]} range:range];
    
    Ycore_WeakSelf(self)
    [YcoreMessageAlert alert].title(@"提示").attributeMessage(msg).confirmAction(@"开始识别", ^{
        [weakself showLoadingHudWithtext:@"语音识别中..." type:YcoreReadyRecordFunctionCheckType_asr];
        
        [self performASRDelay];
        
        [weakself.asrManager startASRWithKeywords:@[key] completion:^(BOOL result, NSString * _Nullable keyword, NSError * _Nullable error) {
            [weakself cancelASRDelay];
            NSLog(@"---- cancelASRDelay");
            
            [weakself hiddenHud];
            if ([keyword isEqualToString:key]) {
                [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_asr
                                              state:YcoreReadyRecordFunctionCheckState_pass
                                              error:nil];
            }
            else if (error) {
                YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_ASR_Other localizedDesc:error.localizedDescription];
                [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_asr
                                              state:YcoreReadyRecordFunctionCheckState_fail
                                              error:err];
            }
        }];
    }).showAction();
}

/** 执行关于ASR的延时方法 */
- (void)performASRDelay {
    [self performSelector:@selector(handleASRDelay) withObject:nil afterDelay:10];
}

/** 取消关于ASR的延时方法 */
- (void)cancelASRDelay {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(handleASRDelay) object:nil];
}

/** ASR延时方法。用于检测麦克风功能、处理识别超时等问题 */
- (void)handleASRDelay {
    [self.asrManager stopASR];
    NSString *desc = nil;
    if (self.micphoneAvailable) {
        desc = @"语音识别检测超时，请在规定时间内说出指定的文字。";
    }
    else {
        desc = @"语音识别开启录音功能失败，请检查设备的麦克风功能是否可以正常使用。";
    }
    YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_System localizedDesc:desc];
    [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_asr
                                  state:YcoreReadyRecordFunctionCheckState_fail
                              error:error];
    [self hiddenHud];
}

#pragma mark — 光线亮度检测
- (void)checkBrightness {
    if (![YcoreAuthorizationUtil isAvailableVideo]) {
        [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_brightness
                                      state:YcoreReadyRecordFunctionCheckState_fail
                                  error:[[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_Authorization_Camera_Unavailable]];
        return;
    }
    self.isCaptureBrightness = YES;
    
    [self.captureManager setupVideoCapture];
    [self.captureManager startCaptureVideo];
    [self showLoadingHudWithtext:@"准备光感检测中..." type:YcoreReadyRecordFunctionCheckType_brightness];
}
- (void)updateBrightnessValue:(CGFloat)brightValue {
    NSLog(@"brightness value == %lf", brightValue);
    YcLogInfo(@"YcoreReadyRecordLogic updateBrightnessValue: brightness value == %lf, isCaptureBrightness = %ld", brightValue, self.isCaptureBrightness);
    
    if (!self.isCaptureBrightness) return;
    
    dispatch_async(dispatch_get_main_queue(), ^{
        [self hiddenHud];
        [self stopBrightnessCheck];
        
        YCOBaseError *err = nil;
        
        if (brightValue < self.brightnessCriticalValue)
            err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_Brightness_Other localizedDesc:@"光线较暗"];
        
        YcoreReadyRecordFunctionCheckState state = err ? YcoreReadyRecordFunctionCheckState_fail : YcoreReadyRecordFunctionCheckState_pass;
        
        [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_brightness state:state error:err];
    });
    
//    if ((self.currentBrightnessValue < self.brightnessCriticalValue && brightValue < self.brightnessCriticalValue) || (self.currentBrightnessValue > self.brightnessCriticalValue && brightValue > self.brightnessCriticalValue)) {
//        if (!self.timer) [self startTimer];
//    }
//    else {
//        if (self.timer) [self stopTimer];
//        [self startTimer];
//    }
//
//    self.currentBrightnessValue = brightValue;
}

- (void)startTimer {
    if (!self.timer) {
        self.timerCount = 0;
        
        ///延时执行时间
        NSTimeInterval delayInterval = 0;
        dispatch_time_t delayTime = dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delayInterval * NSEC_PER_SEC));
        
        self.timer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, dispatch_get_main_queue());
        dispatch_source_set_timer(self.timer, delayTime, 1.0f * NSEC_PER_SEC, 0.0f * NSEC_PER_SEC);
        
        Ycore_WeakSelf(self)
        dispatch_source_set_event_handler(self.timer, ^{
            [weakself timerHandler];
        });
        dispatch_resume(self.timer);
    }
}

- (void)stopTimer {
    if (self.timer) {
        dispatch_source_cancel(self.timer);
        self.timer = nil;
    }
}
- (void)timerHandler {
    NSInteger timeInterval = 10;
    
    self.timerCount++;
    if (self.timerCount >= timeInterval) {
        [self hiddenHud];
        [self stopBrightnessCheck];
        
        YCOBaseError *err = nil;
        
        if (self.currentBrightnessValue < self.brightnessCriticalValue)
            err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_Brightness_Other localizedDesc:@"光线较暗"];
        
        YcoreReadyRecordFunctionCheckState state = err ? YcoreReadyRecordFunctionCheckState_fail : YcoreReadyRecordFunctionCheckState_pass;
        
        [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_brightness state:state error:err];
        
        return;
    }
    
    NSString *message = nil;
    if (self.brightnessCriticalValue > self.currentBrightnessValue) {
        message = [NSString stringWithFormat:@"当前光线较暗，%ld秒后，系统会自动标记光线检测失败。为保证录制质量，请移至光亮处，完成环境检测。", timeInterval - self.timerCount];
    }
    else {
        message = [NSString stringWithFormat:@"当前光线满足检测要求，请保持%ld秒", timeInterval - self.timerCount];
    }
    [self showLoadingHudWithtext:message type:YcoreReadyRecordFunctionCheckType_brightness];
}

- (void)stopBrightnessCheck {
    YcLogInfo(@"YcoreReadyRecordLogic stopBrightnessCheck");
    self.isCaptureBrightness = NO;
    [self stopTimer];
    [self.captureManager stopCapture];
}


- (void)ycoreCaptureFail:(YCOBaseError *)error {
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakself hiddenHud];
        [weakself stopBrightnessCheck];
        [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_brightness
                                      state:YcoreReadyRecordFunctionCheckState_fail
                                  error:error];
    });
}

#pragma mark — 网络检测
- (void)checkNetwork {
    
    YcoreReadyRecordFunctionCheckState state = [self.reachability isReachable] ? YcoreReadyRecordFunctionCheckState_pass : YcoreReadyRecordFunctionCheckState_fail;
    
    YCOBaseError *error = nil;
    if (state == YcoreReadyRecordFunctionCheckState_fail)
        error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"当前网络不可用，请检查网络，确认网络正常后，可重新检测。"];
    
    [self updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_Network state:state error:error];
}

#pragma mark — other
/** 更新指定检测类型的检测状态 */
- (void)updateCheckObjectWithType:(YcoreReadyRecordFunctionCheckType)type
                            state:(YcoreReadyRecordFunctionCheckState)state
                            error:(YCOBaseError * _Nullable)error {
    YcLogInfo(@"YcoreReadyRecordLogic updateCheckObjectWithType: type = %ld, state = %ld, error = %@", type, state, error);
    YcoreReadyRecordFunctionCheckResultModel *model = [self getCheckOjbectWithType:type];
    model.state = state;
    model.error = error;
    [self updateCheckProgressUI];
    [self goToCheck];
}

/** 检测进度已更新，更新相关UI */
- (void)updateCheckProgressUI {
    if (self.checkProgressUpdatedBlock) self.checkProgressUpdatedBlock();
}


- (void)goToCheck {
    for (NSInteger i = 0; i < self.checkResult.count; i++) {
        YcoreReadyRecordFunctionCheckResultModel *model = self.checkResult[i];
        if (model.state == YcoreReadyRecordFunctionCheckState_Idle) {
            model.state = YcoreReadyRecordFunctionCheckState_doing;
            switch (model.type) {
                case YcoreReadyRecordFunctionCheckType_Network:
                    [self checkNetwork];
                    break;
                case YcoreReadyRecordFunctionCheckType_video:
                    [self checkVideo];
                    break;
                case YcoreReadyRecordFunctionCheckType_audio:
                    [self checkAudio];
                    break;
                case YcoreReadyRecordFunctionCheckType_tts:
                    [self checkTTS];
                    break;
                case YcoreReadyRecordFunctionCheckType_asr:
                    [self checkASR];
                    break;
                case YcoreReadyRecordFunctionCheckType_brightness:
                    [self checkBrightness];
                    break;
                    
                default:
                    break;
            }
            return;
        }
    }
}

- (void)updateCheckState:(YcoreReadyRecordFunctionCheckState)state error:(YCOBaseError *)error {
    [self.checkResult enumerateObjectsUsingBlock:^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.state == YcoreReadyRecordFunctionCheckState_doing) {
            obj.state = state;
            obj.error = error;
            *stop = YES;
        }
    }];
    
    [self updateCheckProgressUI];
    [self goToCheck];
}

- (void)showLoadingHudWithtext:(NSString *)text type:(YcoreReadyRecordFunctionCheckType)type {
    if (self.showLoadingHudBlock) self.showLoadingHudBlock(text, type);
}

- (void)hiddenHud {
    if (self.hiddenHudBlock) self.hiddenHudBlock();
}

/** 调整系统音量，保持音量在大于或等于0.5 */
- (void)adjustSystemVolume {
    if ([[YcoreDeviceUtil sharedInstance] getSystemVolume] < 0.5) {
        [[YcoreDeviceUtil sharedInstance] setSystemVolume:0.5];
    }
}

- (YcoreReadyRecordFunctionCheckResultModel *)getCheckOjbectWithType:(YcoreReadyRecordFunctionCheckType)type {
    __block YcoreReadyRecordFunctionCheckResultModel *model = nil;
    [self.checkResult enumerateObjectsUsingBlock:^(YcoreReadyRecordFunctionCheckResultModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.type == type) {
            model = obj;
            *stop = YES;
        }
    }];
    return model;
}

#pragma mark - 懒加载
- (NSArray<YcoreReadyRecordFunctionCheckResultModel *> *)checkResult {
    if (!_checkResult) {
        NSMutableArray *arr = [NSMutableArray array];
        for (NSInteger i = 0; i < 6; i++) {
            YcoreReadyRecordFunctionCheckResultModel *model = [[YcoreReadyRecordFunctionCheckResultModel alloc] init];
            model.type = (YcoreReadyRecordFunctionCheckType) (i + 1);
            if ([YcoreConfiguration sharedInstance].isDebug) model.state = YcoreReadyRecordFunctionCheckState_pass;
            [arr addObject:model];
        }
        _checkResult = [arr copy];
    }
    return _checkResult;
}

- (YcoreReachability *)reachability {
    if (!_reachability) {
        _reachability = [YcoreReachability reachabilityWithHostName:kReachilityHostName];
        
        Ycore_WeakSelf(self)
        _reachability.unreachableBlock = ^(YcoreReachability *reachability) {
            dispatch_async(dispatch_get_main_queue(), ^{
                
                [weakself checkNetwork];
                
            });
        };
        
        [_reachability startNotifier];
    }
    return _reachability;
}

- (YCOTTSManager *)ttsMananger {
    if (!_ttsManager) {
        _ttsManager = [[YCOTTSManager alloc] init];
        NSString *speedTitle = [YCOTTSManager titleWithSpeedType:[YcoreUserManager sharedInstance].ttsSpeed];
        NSString *voiceTitle = [YCOTTSManager titleWithVoiceType:[YcoreUserManager sharedInstance].ttsVoiceRole];
        _ttsManager.speakString = [NSString stringWithFormat:@"当前语音语速：%@，语音角色：%@", speedTitle, voiceTitle];
        Ycore_WeakSelf(self)
        _ttsManager.finishedBlock = ^(YCOBaseError * _Nullable error) {
            [weakself hiddenHud];
            if (!error) {
                [YcoreMessageAlert alert].title(@"播报结果确认").message(@"语音已播报结束，请确认是否完整清晰的听到？").cancelAction(@"没有听到", ^{
                    YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_TTS_NoSound localizedDesc:@"请检查设备的扬声器是否可以正常使用。"];
                    
                    [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_tts
                                                  state:YcoreReadyRecordFunctionCheckState_fail
                                                  error:error];
                    
                }).confirmAction(@"确认听到", ^{
                    
                    [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_tts
                                                  state:YcoreReadyRecordFunctionCheckState_pass
                                                  error:nil];
                }).showAction();
            }
            else {
                [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_tts
                                              state:YcoreReadyRecordFunctionCheckState_fail
                                              error:error];
            }
        };
    }
    return _ttsManager;
}

- (YcoreASRManager *)asrManager {
    if (!_asrManager) {
        _asrManager = [[YcoreASRManager alloc] initWithEndRecognizeWhenDetectSilence:NO];
        
        Ycore_WeakSelf(self)
        _asrManager.didStartRecordBlock = ^(NSError * _Nullable error) {
            weakself.micphoneAvailable = YES;
            if (error) {
                
                YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_ReadyRecordFunctionCheck_ASR_Other localizedDesc:[NSString stringWithFormat:@"语音识别开启录音功能异常：%@", error.localizedDescription]];
                
                [weakself updateCheckObjectWithType:YcoreReadyRecordFunctionCheckType_asr
                                              state:YcoreReadyRecordFunctionCheckState_fail
                                              error:err];
            }
        };
    }
    return _asrManager;
}

- (YCOCaptureManager *)captureManager {
    if (!_captureManager) {
        _brightnessCriticalValue = 0;
        _currentBrightnessValue = _brightnessCriticalValue--;
        _captureManager = [[YCOCaptureManager alloc] initWithPreviewView:nil];
        _captureManager.isDefaultFront = YES;
        _captureManager.delegate = self;
        Ycore_WeakSelf(self)
        _captureManager.brightnessBlock = ^(CGFloat brightnessValue) {
            [weakself updateBrightnessValue:brightnessValue];
        };
    }
    return _captureManager;
}

@end
