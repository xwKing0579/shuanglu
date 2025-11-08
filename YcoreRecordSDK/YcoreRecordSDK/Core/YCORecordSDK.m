//
//  YcoreRecordSDK.m
//  YcoreCapture
//
//  Created by glw on 2020/7/23.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <TXLiteAVSDK_TRTC/TRTCCloud.h>
#import <TXLiteAVSDK_TRTC/TRTCCloudDef.h>

#import "YCORecordSDK.h"

#import "YcoreAudioUtil.h"
#import "YcoreDateUtil.h"
#import "YCOAVWriter.h"
#import "YcoreAuthorizationUtil.h"
#import "YcoreRecordSDKDef.h"

#import "YCOLocationModel.h"

#import "YCOTTSManager.h"
#import "YCOTencentRTCManager.h"
#import "YCOCaptureManager.h"
#import "YCOLocationManager.h"
#import "YCOReplayScreenManager.h"
#import "YcoreCheckCaptureFunctionManager.h"
#import "YCOCommonEnum.h"
#import "YcoreNetPingManager.h"
#import "YcoreConfiguration.h"

#import "YcLogTool.h"

@interface  YCORecordSDK()<YcoreReplayScreenManagerDelegate, YcoreRTCManagerDelegate, YcoreCaptureManagerDelegate, YcoreAVWriterDelegate>

@property (nonatomic,assign) BOOL isRecording;
@property (nonatomic,copy) YcoreRecordCompletion recordCompletion;
@property (nonatomic,copy) YcoreRecordStringBlock durationBlock;
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock localEnterRoomBlock;
@property (nonatomic,copy) YcoreRecordStringBlock remoteEnterRoomBlock;
@property (nonatomic,copy) YcoreRecordStringBlock remoteLeaveRoomBlock;
@property (nonatomic,copy) YcoreRTCRemoteUserVideoAvailableBlock videoAvailableBlock;
@property (nonatomic,copy) void(^volumeBlock)(double volume) ;

@property (nonatomic,assign) Float64 screenFirstFrameTimestamp;///开始录制的时间戳
@property (nonatomic,assign) Float64 screenCurrentFrameTimestamp;///当前的时间戳
@property (nonatomic,assign) NSInteger duration;///录制时长
@property (nonatomic,strong) NSDate *screenFirstFrameDate;
@property (nonatomic,strong) YCOAVWriter *screenWriter;

@property (nonatomic,strong) NSMutableArray<YCOAVWriter *> *writerList;

@property (nonatomic,strong) YCOReplayScreenManager *replayScreenManager;
@property (nonatomic,strong) YCOTencentRTCManager *rtcManager;
@property (nonatomic,strong) YCOCaptureManager *captureManager;

///view
@property (nonatomic,strong) YcoreVideoPreviewLayerView *localPreviewView;

@property (nonatomic,assign) YcoreRecordType recordType;

///定位信息更新回调（当成功获取本地或远端用户的定位信息后，会执行此回调;参数为定位信息的json字符串）
@property (nonatomic,copy) YcoreRecordStringBlock locationUpdateBlock;
@property (nonatomic,strong) NSMutableArray<YCOLocationModel *> *locations;

///语音合成
@property (nonatomic,strong) YCOTTSManager *ttsManager;
///语音识别
@property (nonatomic,strong) YcoreASRManager *asrManager;
///文字识别
@property (nonatomic,strong) YcoreOCRManager *ocrManager;
///截图
@property (nonatomic,strong) YcoreSnapshotManager *snapManager;
@property (nonatomic,strong) YcoreDetectFaceManager *faceManager;
@property (nonatomic,copy) YcoreSnapshotBlock snapshotBlock;///截图结果回调
@property (nonatomic,assign) BOOL isSnapshotFace;///是否正在截人脸图（与单纯的截图区分）

///识别端的身份类型
@property (nonatomic,assign) YcoreRTCIdentityType detectRoleType;

/** 检测采集是否正常 */
@property (nonatomic,strong) YcoreVideoCheckCaptureFunctionManager *videoCaptureCheckManager;
@property (nonatomic,strong) YcoreAudioCheckCaptureFunctionManager *audioCaptureCheckManager;

@property (nonatomic,strong) YCOBaseError *currentError;///当前的异常错误

@property (nonatomic,strong) YcoreNetPingManager *networkQualityManager;///本地录制时的网络质量检测工具
@property (nonatomic,strong) YcoreNetworkQualityModel *localNetworkModel;
@property (nonatomic,copy) YcoreNetworkQualityBlock networkQualityBlock;

@end

@implementation YCORecordSDK

#pragma mark —---------------------------------------------- Public
-(instancetype)initWithIsRTC:(BOOL)isRTC
{
    self = [super init];
    if (self) {
        self.recordType = isRTC ? YcoreRecordTypeRTC : YcoreRecordTypeLocal;
        
        self.duration = 0;
        self.screenFirstFrameTimestamp = 0;
        self.screenCurrentFrameTimestamp = 0;
        self.screenFirstFrameDate = nil;
        self.ttsManager = [[YCOTTSManager alloc] init];
        self.asrManager = [[YcoreASRManager alloc] init];
        self.ocrManager = [[YcoreOCRManager alloc] init];
        self.snapManager = [[YcoreSnapshotManager alloc] init];
        self.faceManager = [[YcoreDetectFaceManager alloc] init];
        
        _locations = [NSMutableArray array];
        
        [self addNotification];
    }
    return self;
}

-(void)setLocationUpdateWithCompletion:(YcoreRecordStringBlock)completion
{
    _locationUpdateBlock = completion;
}

-(void)getLocationWithCompletion:(YcoreRecordCompletion)compleiton{
    __weak typeof(self) weakself = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [[YCOLocationManager sharedInstance] startUpdateLocationWithAddressCompletion:^(BOOL isAuthorized, CLLocation * _Nullable location, NSString * _Nullable address, NSError * _Nullable error) {
            
            YCOBaseError *bError = nil;
            if (isAuthorized == NO) {
                bError = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Authorization_Location_Unavailable];
            }
            else if (error)
            {
                bError = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Location_Error];
            }
            else
            {
                YcoreRTCUserModel *localModel = [[YcoreRTCUserManager sharedInstance] getLocalUser];
                [[YcoreRTCUserManager sharedInstance] onLocation:location address:address userId:localModel.userId];
                [weakself dealLocation:location address:address type:YcoreRTCIdentityType_Agent];
            }
            
            if (compleiton) {
                compleiton(bError);
            }
        }];
    });
}

- (NSString *)getAgentLocationAddress {
    return [self getLocationAddressWithType:YcoreRTCIdentityType_Agent];
}

- (NSString *)getPolicyholderLocationAddress {
    return [self getLocationAddressWithType:YcoreRTCIdentityType_Policyholder];
}

-(void)setReplayScreenVideoPath:(NSString *)replayScreenVideoPath keyFrame:(NSInteger)keyFrame rate:(CGFloat)rate
{
    self.screenWriter.videoConfig.outputVideoPath = replayScreenVideoPath;
    
    
    CGSize size = [UIScreen mainScreen].bounds.size;
    CGFloat width = MAX(size.width, size.height);
    CGFloat height = MIN(size.width, size.height);
    self.screenWriter.videoConfig.size = CGSizeMake(width, height);
    self.screenWriter.videoConfig.bitrate = width * height * rate;
    self.screenWriter.videoConfig.keyFrame = keyFrame;
}

-(void)switchCamera
{
    [self.captureManager switchCamera];
}

- (BOOL)isPositionFront {
    return [self.captureManager isPositionFront];
}

- (void)startEnterRoomBlock:(YcoreRecordNoReturnNoParamBlock)block {
    self.localEnterRoomBlock = block;
}

- (void)remoteUserEnterRoomBlock:(YcoreRecordStringBlock)block {
    self.remoteEnterRoomBlock = block;
}

- (void)remoteUserLeaveRoomBlock:(YcoreRecordStringBlock)block {
    self.remoteLeaveRoomBlock = block;
}

- (void)remoteUserVideoAvailable:(void (^)(NSString * _Nonnull, BOOL, UIView * _Nonnull))block {
    self.videoAvailableBlock = block;
}

-(void)prepareRecordWithRecordDurationDidChanged:(YcoreRecordStringBlock)durationBlock completion:(YcoreRecordCompletion)completion
{
    self.currentError = nil;
    self.durationBlock = nil;
    self.recordCompletion = nil;
    
    self.durationBlock = durationBlock;
    self.recordCompletion = completion;
    
    // 不是横屏状态
    if (Ycore_ScreenWidth < Ycore_ScreenHeight) {
        YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_YcoreRecordSDK_ScreenAutorotateFailed];
        [self recordCompletionHandler:err];
        return;
    }
    
    ///已经在录制了
    if (self.isRecording) {
        YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_YcoreRecordSDK_IsRecording];
        [self recordCompletionHandler:err];
        return;
    }
    
    ///清除旧的录制相关对象
    if (self.captureManager) {
        [self.captureManager stopCapture];
    }
    if (self.replayScreenManager) {
        [self.replayScreenManager stopReplay];
    }
    if (self.screenWriter) {
        [self.screenWriter cancelWriter];
    }
    
    // 本地录制或远程录制都是用TRTC的SDK音频采集功能
    _rtcManager = [[YCOTencentRTCManager alloc] init];
    _rtcManager.userId = self.userId;
    _rtcManager.sdkAppId = self.sdkAppId;
    _rtcManager.userSig = self.userSig;
    _rtcManager.roomId = self.roomId;
    _ttsManager.bgmManager = [[YcoreBGMManager alloc] init];
    _ttsManager.bgmManager.rtcManager = _rtcManager;
    
    __weak typeof(self) weakself = self;
    
    ///1.开启本地采集
    dispatch_async(dispatch_get_main_queue(), ^{
        weakself.captureManager = [[YCOCaptureManager alloc] initWithPreviewView:weakself.localPreviewView];
        weakself.captureManager.delegate = weakself;
        weakself.captureManager.completion = ^(YCOBaseError * _Nullable error) {
            if (error) {
                [weakself recordCompletionHandler:error];
            }
            else
            {
                ///1.视频采集
                [weakself.captureManager startCaptureVideo];
//                                    [weakself.captureManager startCaptureAudio];
//                if (weakself.recordType == YcoreRecordTypeLocal) {
//                    [weakself.captureManager startCaptureAudio];
//                    [weakself startAudioCheck];
//                }
                ///设置默认前置摄像头
                weakself.localPreviewView.hidden = YES;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    [weakself.captureManager switchCamera];
                    weakself.localPreviewView.hidden = NO;
                });
                
                ///2.开启录屏
                weakself.replayScreenManager = [[YCOReplayScreenManager alloc] init];
                weakself.replayScreenManager.delegate = weakself;
                [weakself.replayScreenManager startReplayWithCompletion:^(YCOBaseError * _Nullable screenError) {
                    if (screenError) {
                        [weakself recordCompletionHandler:screenError];
                    }
                    else
                    {
                        [weakself startVideoCheck];
//                        [weakself startAudioCheck];
                        ///3.如果是本地录制，直接开始录制；如果是远端录制，先获取通话签名信息
                        if (weakself.recordType == YcoreRecordTypeLocal) {
                            [weakself recordCompletionHandler:nil];
                            [weakself startAudioCheck];
                        }
                        else {
                            weakself.rtcManager.enterRoomCompletion = ^(YCOBaseError * _Nullable error) {
                                [weakself recordCompletionHandler:error];
                                [weakself startAudioCheck];
                            };
                        }
                        dispatch_async(dispatch_get_main_queue(), ^{
                            [weakself setupRTC];
                        });
                    }
                } handler:^(CMSampleBufferRef  _Nonnull sampleBuffer) {
                    if (!weakself.screenWriter.isWritable) return;
                    NSLock *lock = [[NSLock alloc] init];
                    [lock lock];
                    [weakself.screenWriter appendVideoSampleBuffer:sampleBuffer];
                    [lock unlock];
                }];
            }
        };

        [self.captureManager checkAuthorization];
        [weakself.screenWriter prepareToWriter];

    });
}

-(void)startRecord
{
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    self.isRecording = YES;
    [self.screenWriter startWriter];
}

-(void)cancelRcord
{
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    YcLogInfo(@"isRecording == %ld", self.isRecording);
    [self endRecord];
    
    if (self.isRecording) {
        self.isRecording = NO;
        [self.screenWriter cancelWriter];
        [self.ttsManager stopSpeak];
        [self.asrManager stopASR];
    }
}

-(void)finishRecordWithCompletion:(void (^)(YCOBaseError * _Nullable error))completion
{
    
    YcLogInfo(@"%@ %@ isRecording == %ld", NSStringFromClass([self class]), NSStringFromSelector(_cmd), self.isRecording);
    
    self.isRecording = NO;
    __weak typeof(self) weakself = self;
    [self finishWriterWithCompletion:^(YCOBaseError * _Nullable error) {
        if (!error) {
            [weakself endRecord];
        }
        if (completion) completion(error);
    }];
}

- (void)volumeUpdateBlock:(void (^)(double))block {
    self.volumeBlock = block;
}


#pragma mark — 人脸检测
- (void)startFaceNumDetect {
    [self.captureManager startFaceLocation];
    [[YcoreRTCUserManager sharedInstance] startFaceNumDetect];
}

- (void)stopFaceNumDetect {
    [self.captureManager stopFaceLocation];
    [[YcoreRTCUserManager sharedInstance] stopFaceNumDetect];
}

- (void)faceNumResultBlock:(YcoreRTCUpdateFaceNumResultBlock)block {
    [YcoreRTCUserManager sharedInstance].faceNumResultBlock = block;
}

#pragma mark — TTS(语音合成)
-(void)startTTSWithText:(NSString *)text {
    self.ttsManager.speakString = text;
    [self.ttsManager startSpeak];
}

- (void)pauseTTS {
    [self.ttsManager pauseSpeak];
}

- (void)resumeTTS {
    [self.ttsManager resumeSpeak];
}

- (void)stopTTS {
    [self.ttsManager stopSpeak];
}

- (void)setTTSProgressBlock:(YcoreTTSProgressBlock)progressBlock {
    self.ttsManager.progress = progressBlock;
}

- (void)setTTSFinishedBlock:(void (^)(YCOBaseError *))finishedBlock {
    self.ttsManager.finishedBlock = finishedBlock;
}

- (YcoreTTSStatus)ttsStatus {
    return self.ttsManager.currentStatus;
}

#pragma mark — ASR(语音识别)
- (void)startASRWithKeywords:(NSArray<NSString *> *)keywords roleType:(YcoreRTCIdentityType)roleType completion:(nonnull YcoreASRBlock)completion {
    self.detectRoleType = roleType;
    Ycore_WeakSelf(self)
    [self.asrManager startASRWithKeywords:keywords completion:^(BOOL result, NSString * _Nonnull keyword, NSError * _Nullable error) {
        [weakself resetDetectRole];
        if (completion) completion(result, keyword, error);
    }];
}
- (void)stopASR {
    [self resetDetectRole];
    [self.asrManager stopASR];
}
-(BOOL)isASR {
    return self.asrManager.isASR;;
}

#pragma mark — OCR(文字识别)
- (void)startOCRWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreOCRBlock)completion {
    self.detectRoleType = roleType;
    self.ocrManager.type = YcoreOCRType_Text;
    self.ocrManager.textRecognizeBlock = completion;
    [self.snapManager startSnapshot];
}

- (void)stopOCR {
    [self resetDetectRole];
    [self.ocrManager cancel];
}

- (BOOL)isOCR {
    return self.ocrManager.type == YcoreOCRType_Text && [self.ocrManager isRecognize];
}

#pragma mark — Idcard Recognize(身份证识别)
- (void)startIdcardRecognizeWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreIdCardRecognizeBlock)completion {
    self.detectRoleType = roleType;
    self.ocrManager.type = YcoreOCRType_IdCard;
    Ycore_WeakSelf(self)
    self.ocrManager.idCardRecognizeBlock = ^BOOL(BOOL result, NSString * _Nullable cardName, NSString * _Nullable cardNum, NSError * _Nullable error) {
        ///是否继续识别
        BOOL shouldContinueRecognize = YES;
        if (result) {
            result = Ycore_ValidString(cardName) && Ycore_ValidString(cardNum);
        }
        if (completion) shouldContinueRecognize = completion(result, cardName, cardNum, error);
        ///未识别成功，继续截图识别
        if (shouldContinueRecognize) {
            [weakself.snapManager startSnapshot];
        }
        else {
            [weakself resetDetectRole];
        }
        return shouldContinueRecognize;
    };
    [self.snapManager startSnapshot];
}

- (void)stopIdcardRecognize {
    [self resetDetectRole];
    [self.ocrManager cancel];
    [self.snapManager endSnapshot];
}

- (BOOL)isIdcardRecognize {
    return self.ocrManager.type == YcoreOCRType_IdCard && [self.ocrManager isRecognize];
}

- (void)startQRCodeRecognizeWithUserId:(NSString *)userId completion:(YcoreOCRBlock)completion {
//    self.userId = userId;
//    self.ocrManager.type = YcoreOCRType_QRCode;
//    self.ocrManager.qrcodeBlock = completion;
//    [self.snapManager startSnapshot];
}

- (void)stopQRCodeRecognize {
//    [self.ocrManager cancel];
//    [self.snapManager endSnapshot];
}

- (BOOL)isQRCodeRecognize {
    return self.ocrManager.type == YcoreOCRType_QRCode && [self.ocrManager isRecognize];
}

#pragma mark — 截图
/**
 截取某一端的预览图片
 @param roleType 指定端的类型
 @param completion  结果回调
 */
- (void)snapshotWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreSnapshotBlock)completion {
    self.detectRoleType = roleType;
    [self.snapManager startSnapshot];
    self.snapshotBlock = completion;
}

/**
 截取某一端包含人脸的预览图片
 @param roleType 指定端的类型
 @param completion  结果回调
 */
- (void)snapshotFaceWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreSnapshotBlock)completion {
    
    Ycore_WeakSelf(self)
    self.faceManager.faceCaptureBlock = ^(UIImage * _Nonnull faceImage) {
        [weakself stopSnapshotFace];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (completion) completion(faceImage);
        });
    };
    
    self.isSnapshotFace = YES;
    self.detectRoleType = roleType;
    [self.faceManager startDetect];
}

- (void)stopSnapshotFace {
    self.isSnapshotFace = NO;
    [self.faceManager stopDetect];
}

- (void)stopSnapshot {
    [self.snapManager endSnapshot];
}

#pragma mark — 网络状况
- (void)setNeworkQualityUpdateBlock:(YcoreNetworkQualityBlock)block {
    self.networkQualityBlock = block;
}

#pragma mark — 开启音视频采集数据异常检测
- (void)openAudioCaptureCheck {
    Ycore_WeakSelf(self)
    self.videoCaptureCheckManager = [[YcoreVideoCheckCaptureFunctionManager alloc] init];
    self.videoCaptureCheckManager.block = ^(YCOBaseError * _Nullable error) {
//        if (error) [weakself recordCompletionHandler:error];
    };
    self.audioCaptureCheckManager = [[YcoreAudioCheckCaptureFunctionManager alloc] init];
    self.audioCaptureCheckManager.block = ^(YCOBaseError * _Nullable error) {
        if (error) [weakself recordCompletionHandler:error];
    };
}

#pragma mark —---------------------------------------------- Private
/** 开启视频数据采集功能检测 */
- (void)startVideoCheck {
    ///做一个延时，因为replaykit开启一段时间后才会有视频帧返回
    Ycore_WeakSelf(self)
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [weakself.videoCaptureCheckManager startCheck];
    });
}

/** 停止视频数据采集检测 */
- (void)stopVideoCheck {
    [self.videoCaptureCheckManager stopCheck];
}

/** 开启音频数据采集功能检测 */
- (void)startAudioCheck {
    [self.audioCaptureCheckManager startCheck];
}

/** 停止音频数据采集检测 */
- (void)stopAudioCheck {
    [self.audioCaptureCheckManager stopCheck];
}

-(void)enterRoomWithCompletion:(YcoreRecordCompletion)completion
{
    if (self.recordType == YcoreRecordTypeRTC) {
        YCOBaseError *error = nil;
        if (self.rtcManager == nil) {
            error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_RTC_Sign_Failed];
            if (completion) completion(error);
        }
        else
        {
            [self.rtcManager setEnterRoomCompletion:completion];
            [self setupRTC];
        }
    }
    else
    {
        if (completion) completion(nil);
    }
}

-(void)endRecord
{
    [self stopVideoCheck];
    [self stopAudioCheck];
    
    [self.networkQualityManager stopPing];
    [self.captureManager stopCapture];
    [self.replayScreenManager stopReplay];
    if (self.recordType == YcoreRecordTypeRTC){
        [self.rtcManager exitRoom];
    }
}

/** 取消所有的音视频写入本地操作 */
-(void)cancelWriter
{
    for (YCOAVWriter *writer in self.writerList) {
        [writer cancelWriter];
    }
}

/** 结束所有音视频的写入操作 */
-(void)finishWriterWithCompletion:(void (^)(YCOBaseError * _Nullable error))completion
{
    __block YCOBaseError *err = nil;
    dispatch_group_t group = dispatch_group_create();
    dispatch_queue_t queue = dispatch_get_global_queue(0, 0);
    
    for (YCOAVWriter *writer in self.writerList) {
        dispatch_group_enter(group);
        dispatch_group_async(group, queue, ^{
            [writer finishWriterWithCompletionHandler:^(YCOBaseError * _Nullable error) {
                if (error && !err) err = error;
                dispatch_group_leave(group);
            }];
        });
    }
    
    dispatch_group_notify(group, queue, ^{
       if (completion) completion(err);
    });
}

-(void)dealLocation:(CLLocation *)location address:(NSString *)address type:(YcoreRTCIdentityType)type
{
    
    YCOLocationModel *model = [[YCOLocationModel alloc] init];
    model.type = type;
    model.address = address;
    if (location) {
        model.longitude = [NSString stringWithFormat:@"%f", location.coordinate.longitude];
        model.latitude = [NSString stringWithFormat:@"%f", location.coordinate.latitude];
    }
    
    __block BOOL isContain = NO;
    __block NSInteger index = -1;
    [self.locations enumerateObjectsUsingBlock:^(YCOLocationModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.type == model.type){
            isContain = YES;
            index = idx;
            *stop = YES;
        }
    }];
    
    if (isContain && index >= 0 && index < self.locations.count) {
        [self.locations replaceObjectAtIndex:index withObject:model];
    }
    else
    {
        [self.locations addObject:model];
    }
    
    NSMutableArray *array = [NSMutableArray array];
    [self.locations enumerateObjectsUsingBlock:^(YCOLocationModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        [array addObject:[obj modelToDictionary]];
    }];
    
    if (self.locationUpdateBlock) {
        NSError *error = nil;
        NSData *data = [NSJSONSerialization dataWithJSONObject:array options:NSJSONWritingPrettyPrinted error:&error];
        NSString *jsonString = [[NSString alloc] initWithData:data encoding:NSUTF8StringEncoding];
        
        if (error == nil) {
            self.locationUpdateBlock(jsonString);
        }
        else
        {
            NSLog(@"转换定位数据为json字符串失败");
        }
    }
}

- (NSString *)getLocationAddressWithType:(YcoreRTCIdentityType)type {
    __block NSString *address = nil;
    [self.locations enumerateObjectsUsingBlock:^(YCOLocationModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.type == type) {
            address = obj.address;
            *stop = YES;
        }
    }];
    return address;
}

/** 执行录制时间更新回调 */
-(void)recordDurationHandler
{
    NSInteger hour  = self.duration / 3600;//当前小时
    NSInteger min   = (self.duration % 3600)/60;//当前分钟
    NSInteger sec   = self.duration % 60; //当前秒
    NSString *timeStr = [NSString stringWithFormat:@"%02zd:%02zd:%02zd", hour,min, sec];
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        if (weakself.durationBlock) weakself.durationBlock(timeStr);
    });
}

/**
 执行录制结束回调
 @param error 如果是正常的录制完成结束，error为nil；录制异常时，error为相关的错误
 */
- (void)recordCompletionHandler:(YCOBaseError *_Nullable)error {
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!error || !weakself.currentError) {
            weakself.currentError = error;
            if (weakself.recordCompletion) weakself.recordCompletion(error);
        }
    });
}

- (void)applicationDidEnterBackgroundNotification {
//    [self cancelRcord];
    YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_YcoreRecordSDK_ApplicationDidEnterBackground];
    [self recordCompletionHandler:error];
}

-(void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationDidEnterBackgroundNotification object:nil];
}

-(void)removeNotification
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)saveVideoToPhoto {
    NSString *urlStr = self.screenWriter.videoConfig.outputVideoPath;
                        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                            if (UIVideoAtPathIsCompatibleWithSavedPhotosAlbum(urlStr)) {
                                //保存相册核心代码
                                UISaveVideoAtPathToSavedPhotosAlbum(urlStr, self, nil, nil);
                            }
                        });
}

- (BOOL)isRecognizeLocal {
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getLocalUser];
    return user.roleType & self.detectRoleType;
}

/** 重置识别、采集数据源 */
- (void)resetDetectRole {
    self.detectRoleType = YcoreRTCIdentityType_None;
}

- (void)dealSnapshotWithPixelBuffer:(CVPixelBufferRef)pixelBuffer {
    Ycore_WeakSelf(self)
    [self.snapManager snapshotWithCVPixelBuffer:pixelBuffer completion:^(UIImage * _Nonnull image) {
        [weakself.ocrManager recognizeWithImage:image];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (weakself.snapshotBlock)
                weakself.snapshotBlock(image);
                weakself.snapshotBlock = nil;
        });
    }];
}

/** 开启网络质量检测 */
- (void)startLocalNetworkQualityTest {
    _networkQualityManager = [[YcoreNetPingManager alloc] init];
    _localNetworkModel = [[YcoreNetworkQualityModel alloc] init];
    Ycore_WeakSelf(self)
    _networkQualityManager.stateDidChangedBlock = ^(YcoreNetPingState state, double ping) {
        weakself.localNetworkModel.state = state;
        if (weakself.networkQualityBlock) weakself.networkQualityBlock(weakself.localNetworkModel, nil);
    };
    [_networkQualityManager startPing];
}

- (void)checkDiskSize {
    float size = [YcoreDeviceUtil getDeviceAvalibleDiskSize];
    if (size < 100) {
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_DeviceAvalibleDiskSize_Not_Enough];
        [self recordCompletionHandler:error];
    }
}

-(void)dealloc
{
    [self removeNotification];
}


#pragma mark — setup
/** 初始化RTC */
-(void)setupRTC
{
    self.rtcManager.delegate = self;
    [self.rtcManager configRTC];
    if (self.recordType == YcoreRecordTypeRTC) {
        [self.rtcManager enterRoom];
        if (self.localEnterRoomBlock) self.localEnterRoomBlock();
    }
}

#pragma mark — CaptureDelegate
- (void)ycoreCaptureFail:(YCOBaseError *)error {
    [self recordCompletionHandler:error];
}

/** 相机或麦克风的权限不可用回调 */
-(void)ycoreCaptureAuthorizationError:(YCOBaseError *)error
{
    [self recordCompletionHandler:error];
}

-(void)ycoreCaptureDidOutputAudioframe:(YCOAudioFrame *)frame
{
    ///更新最新的音频帧采集时间
    [self.audioCaptureCheckManager updateLastCaptureDate];
    
    if (self.volumeBlock) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.volumeBlock(frame.volume);
        });
    }
    if (self.screenFirstFrameDate) {
        
        Float64 timestamp = [YcoreDateUtil getTimestampWithFirstFrameTimestamp:self.screenFirstFrameTimestamp firstFrameDate:self.screenFirstFrameDate];
        [self.screenWriter appendAudioData:frame.data channels:frame.channels sampleRate:frame.sampleRate timestamp:timestamp];
    }
    
//    if (self.isRecognizeLocal && self.asrManager.isASR) {
//        [self.asrManager sendAduioData:[YcoreAudioUtil audioData48KTo16K:frame.data channels:frame.channels]];
//    }
}

- (void)ycoreCaptureDidOutputVideoSampleBuffer:(CMSampleBufferRef)videoSampleBuffer {
    
    ///视频推流
    [self.rtcManager pushVideoBuffer:videoSampleBuffer];
    
    if (self.isRecognizeLocal) {
        
        ///截人脸图
        if (self.isSnapshotFace) {
            [self.faceManager detectFaceNumWithPixelBuffer:CMSampleBufferGetImageBuffer(videoSampleBuffer)];
        }
        ///截图、图片文字识别
        else {
            [self dealSnapshotWithPixelBuffer:CMSampleBufferGetImageBuffer(videoSampleBuffer)];
        }
    }
}

- (void)ycoreCaptureDidDetectFaceWithRects:(NSArray<NSString *> *)faceRects {
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getLocalUser];
    dispatch_async(dispatch_get_main_queue(), ^{
        [user updateFaceRects:faceRects];
    });
}

#pragma mark — ReplayScreenDelegate
-(void)ycoreReplayScreenManager:(YCOReplayScreenManager *)manager error:(YCOBaseError *)error
{
    [self recordCompletionHandler:error];
}

- (void)replayScreenManager:(YCOReplayScreenManager *)manager cmtime:(CMTime)cmtime error:(NSError * _Nullable)error{
        ///更新最新的视频帧采集时间
        [self.videoCaptureCheckManager updateLastCaptureDate];
        
//        [self.rtcManager pushVideoBuffer:sampleBuffer];
        if (self.isRecording) {
            Float64 seconds = CMTimeGetSeconds(cmtime);

            if (self.screenFirstFrameDate == nil) {
                self.screenFirstFrameDate = [NSDate date];
                self.screenFirstFrameTimestamp = seconds;
                [self recordDurationHandler];
            }
            if (seconds < _screenCurrentFrameTimestamp) return;
            if (_screenCurrentFrameTimestamp && seconds - _screenCurrentFrameTimestamp > 60) return;
      
            _screenCurrentFrameTimestamp = seconds;
            NSInteger videoDuration = (NSInteger)(_screenCurrentFrameTimestamp - _screenFirstFrameTimestamp);
            if (videoDuration - self.duration >= 1) {
                self.duration = videoDuration;
                [self recordDurationHandler];
                [self checkDiskSize];
            }

//            [self.screenWriter appendVideoSampleBuffer:sampleBuffer];
        }
    
}

-(void)replayScreenManager:(YCOReplayScreenManager *)manager captureSampleBuffer:(CMSampleBufferRef)sampleBuffer sampleBufferType:(RPSampleBufferType)bufferType error:(NSError * _Nullable)error
{
    if (bufferType == RPSampleBufferTypeVideo) {
        ///更新最新的视频帧采集时间
        [self.videoCaptureCheckManager updateLastCaptureDate];
        
//        [self.rtcManager pushVideoBuffer:sampleBuffer];
        if (self.isRecording) {
            if (self.screenFirstFrameDate == nil) {
                self.screenFirstFrameDate = [NSDate date];
                self.screenFirstFrameTimestamp = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer));
                [self recordDurationHandler];
            }

            _screenCurrentFrameTimestamp = CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer));
            NSInteger videoDuration = (NSInteger)(_screenCurrentFrameTimestamp - _screenFirstFrameTimestamp);
            if (videoDuration - self.duration >= 1) {
                self.duration = videoDuration;
                [self recordDurationHandler];
                [self checkDiskSize];
            }

            [self.screenWriter appendVideoSampleBuffer:sampleBuffer];
        }
    }
}

#pragma mark — RTCDelegate

-(void)ycoreRTCManagerOnError:(YCOBaseError *)error
{
    [self recordCompletionHandler:error];
}

- (void)onRemoteUserEnterRoom:(NSString *)userId {
    [[YcoreRTCUserManager sharedInstance] onRemoteUserEnterRoom:userId];
    
    if (self.remoteEnterRoomBlock) {
        self.remoteEnterRoomBlock(userId);
    }
}

- (void)onRemoteUserLeaveRoom:(NSString *)userId {
    [[YcoreRTCUserManager sharedInstance]onRemoteUserLeaveRoom:userId];
    
    if (self.remoteLeaveRoomBlock) {
        self.remoteLeaveRoomBlock(userId);
    }
}

-(void)onLocation:(CLLocation *)location address:(NSString *)address userId:(NSString *)userId
{
    [[YcoreRTCUserManager sharedInstance] onLocation:location address:address userId:userId];
    
    
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserById:userId];
    
    [self dealLocation:location address:address type:user.clientType];
}

- (void)onUserVideoAvailable:(NSString *)userId available:(BOOL)available view:(UIView * _Nullable)view {
    [[YcoreRTCUserManager sharedInstance] onUserVideoAvailable:userId available:available view:view];
    
    if (self.videoAvailableBlock) self.videoAvailableBlock(userId, available, view);
}

- (void)onRenderVideoFrame:(YCOVideoFrame *)frame userId:(NSString *)userId {
    [[YcoreRTCUserManager sharedInstance] onRenderVideoFrame:frame userId:userId];
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserById:userId];
    if (user.clientType == self.detectRoleType) {
        if (self.isSnapshotFace) {
            [self.faceManager detectFaceNumWithPixelBuffer:frame.pixelBuffer];
        }
        else {
            [self dealSnapshotWithPixelBuffer:frame.pixelBuffer];
        }
    }
}

- (void)onPlayAudioFrame:(YCOAudioFrame *)frame userId:(NSString *)userId {
    YcoreRTCUserModel *user = [[YcoreRTCUserManager sharedInstance] getUserById:userId];
//    if (user.clientType == self.detectRoleType && self.asrManager.isASR) {
//        [self.asrManager sendAduioData:[YcoreAudioUtil audioData48KTo16K:frame.data channels:frame.channels]];
//    }
}

- (void)onCapturedAudioFrame:(YCOAudioFrame *)frame {
    ///更新最新的音频帧采集时间
    [self.audioCaptureCheckManager updateLastCaptureDate];
    
    if (self.volumeBlock) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.volumeBlock(frame.volume);
        });
    }
    
//    if (self.isRecognizeLocal && self.asrManager.isASR) {
//        [self.asrManager sendAduioData:[YcoreAudioUtil audioData48KTo16K:frame.data channels:frame.channels]];
//    }
}

- (void)onMixAudioFrame:(YCOAudioFrame *)frame {
    
    if (self.screenWriter.audioConfig.channel != frame.channels || self.screenWriter.audioConfig.sampleRate != frame.sampleRate) {
        self.screenWriter.audioConfig.channel = frame.channels;
        self.screenWriter.audioConfig.sampleRate = frame.sampleRate;
    }
    
    if (self.screenFirstFrameDate) {
        Float64 timestamp = [YcoreDateUtil getTimestampWithFirstFrameTimestamp:self.screenFirstFrameTimestamp firstFrameDate:self.screenFirstFrameDate];
        [self.screenWriter appendAudioData:frame.data channels:frame.channels sampleRate:frame.sampleRate timestamp:timestamp];
    }
}

- (void)onNetworkQuality:(YcoreNetworkQualityModel *)localQuality remoteQuality:(NSArray<YcoreNetworkQualityModel *> *)remoteQuality {
    self.networkQualityBlock(localQuality, remoteQuality);
}

#pragma mark — WriterDelegate
/** 开始写入数据回调 */
-(void)ycoreWriterStart:(YCOAVWriter *)writer
{
    NSLog(@"start write -- %@", writer);
}

/** 写入发生错误回调 */
-(void)ycoreWriterFail:(YCOAVWriter *)writer error:(YCOBaseError *_Nullable)error
{
    [self recordCompletionHandler:error];
}

/** 写入完成或取消回调 */
-(void)ycoreWriterFinish:(YCOAVWriter *)writer
{
    NSLog(@"writer or cancel finish -- %@", writer);
}

#pragma mark - 懒加载

-(YcoreVideoPreviewLayerView *)localPreviewView
{
    if (!_localPreviewView) {
        _localPreviewView = [[YcoreVideoPreviewLayerView alloc] init];
        _localPreviewView.backgroundColor = [UIColor blackColor];
    }
    return _localPreviewView;
}

-(YCOAVWriter *)screenWriter
{
    if (!_screenWriter)
    {
        dispatch_queue_attr_t attr = dispatch_queue_attr_make_with_qos_class(DISPATCH_QUEUE_SERIAL, QOS_CLASS_USER_INTERACTIVE, -1);
        dispatch_queue_t queue = dispatch_queue_create("com.YcoreRecordSDK.YcoreAVWriter.ReplayScreen", attr);
        _screenWriter = [[YCOAVWriter alloc] initWithQueue:queue];
        _screenWriter.delegate = self;
        CGSize size = [UIScreen mainScreen].bounds.size;
        CGFloat width = MAX(size.width, size.height);
        CGFloat height = MIN(size.width, size.height);
        _screenWriter.videoConfig.size = CGSizeMake(width, height);
        _screenWriter.videoConfig.bitrate = width * height * 7.5;
        _screenWriter.videoConfig.keyFrame = 15;
        [self.writerList addObject:_screenWriter];
    }
    return _screenWriter;
}

- (NSMutableArray<YCOAVWriter *> *)writerList
{
    if (!_writerList)
    {
        _writerList = [NSMutableArray array];
    }
    return _writerList;
}

@end
