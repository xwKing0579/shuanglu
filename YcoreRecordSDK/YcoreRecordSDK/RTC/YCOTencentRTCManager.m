//
//  YcoreTencentRTCManager.m
//  YcoreCapture
//
//  Created by glw on 2020/8/19.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOTencentRTCManager.h"

#import <TXLiteAVSDK_TRTC/TRTCCloud.h>
#import <TXLiteAVSDK_TRTC/TRTCCloudDef.h>
#import "YcoreRecordSDKDef.h"
#import <YYModel/YYModel.h>

@interface YCOTencentRTCManager ()<TRTCCloudDelegate, TRTCVideoRenderDelegate, TRTCAudioFrameDelegate>

@property (nonatomic,strong) TRTCParams *param;
@property (nonatomic,assign) TRTCVideoResolutionMode resMode;
@property (nonatomic,assign) double localVolume;

@end

@implementation YCOTencentRTCManager
{
    NSInteger _audioEffectPublishVolume;///音效的推流音量
    NSInteger _audioEffectPlayoutVolume;///音效的本地播报音量
}

-(instancetype)init
{
    self = [super init];
    if (self) {
        _audioEffectPublishVolume = 100;
        _audioEffectPlayoutVolume = 100;
        
        switch ([UIApplication sharedApplication].statusBarOrientation) {
            case UIInterfaceOrientationLandscapeLeft:
            case UIInterfaceOrientationLandscapeRight:
                self.resMode = TRTCVideoResolutionModeLandscape;
                break;
            default:
                self.resMode = TRTCVideoResolutionModePortrait;
                break;
        }
    }
    return self;
}

- (void)dealloc {
    [[TRTCCloud sharedInstance] setDelegate:nil];
    [TRTCCloud destroySharedIntance];
}

- (void)configRTC {
    [super configRTC];
    
    self.param = [[TRTCParams alloc] init];
    self.param.userId = self.userId;
    self.param.userSig = self.userSig;
    self.param.sdkAppId = [self.sdkAppId intValue];
    self.param.roomId = [self.roomId intValue];
    
    /** 1.配置RTC参数 */
    [[TRTCCloud sharedInstance] callExperimentalAPI:[self getVideoEncParamWithResoluation:CGSizeMake(MAX(Ycore_ScreenWidth, Ycore_ScreenHeight), MIN(Ycore_ScreenWidth, Ycore_ScreenHeight))]];
    
    [TRTCCloud sharedInstance].delegate = self;
    
    ///视频自采集
    [[TRTCCloud sharedInstance] enableCustomVideoCapture:TRTCVideoStreamTypeBig enable:YES];
    [[TRTCCloud sharedInstance] stopLocalPreview];
    
    ///音频自采集
//    [[TRTCCloud sharedInstance] enableCustomAudioCapture:YES];
//    [[TRTCCloud sharedInstance] stopLocalAudio];
    
    ///TRTC SDK 音频采集
    TRTCAudioVolumeEvaluateParams *volumeParam = [[TRTCAudioVolumeEvaluateParams alloc] init];
    volumeParam.interval = 300;
    volumeParam.enableVadDetection = YES;
    volumeParam.enableSpectrumCalculation = NO;
    [[TRTCCloud sharedInstance] enableAudioVolumeEvaluation:YES withParams:volumeParam];
    [[TRTCCloud sharedInstance] startLocalAudio:TRTCAudioQualityDefault];
    [[TRTCCloud sharedInstance] setAudioFrameDelegate:self];
}

-(void)enterRoom
{
    [super enterRoom];
    [[TRTCCloud sharedInstance] enterRoom:self.param appScene:TRTCAppSceneVideoCall];
    
}

-(void)exitRoom{
    [super exitRoom];
    [[TRTCCloud sharedInstance] exitRoom];
    [TRTCCloud destroySharedIntance];
}

#pragma mark - TRTCCloudDelegate
/**
 * 大多是不可恢复的错误，需要通过 UI 提示用户
 */
- (void)onError:(TXLiteAVError)errCode errMsg:(NSString *)errMsg extInfo:(nullable NSDictionary *)extInfo {
    // 有些手机在后台时无法启动音频，这种情况下，TRTC会在恢复到前台后尝试重启音频，不应调用exitRoom。
    NSString *msg = [NSString stringWithFormat:@"发生错误: %@ [TRTCErrorode = %d]", errMsg, errCode];
    NSError *error = [[NSError alloc] initWithDomain:@"YCOTencentRTCManager" code:0 userInfo:@{NSLocalizedDescriptionKey : msg}];
    [self performRTCOnErrorWithErrorType:YcoreBaseErrorType_RTC_TX_Error systemError:error];
}

- (void)onEnterRoom:(NSInteger)result {
    YCOBaseError *bError = nil;
    if (result >= 0) {
        self.pushable = YES;
        NSLog(@"-------进入房间成功 roomId == %d", self.param.roomId);
        //进房成功
    } else {
        NSString *str = [NSString stringWithFormat:@"进房失败: [TRTCErrorode = %ld]", (long)result];
        NSError *error = [[NSError alloc] initWithDomain:@"YCOTencentRTCManager" code:0 userInfo:@{NSLocalizedDescriptionKey : str}];
        bError = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_RTC_TX_EnterRoomError systermError:error];
        [self performRTCOnErrorWithErrorType:YcoreBaseErrorType_RTC_TX_EnterRoomError systemError:error];
        NSLog(@"-------进入房间失败 error = %@", str);
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.enterRoomCompletion) self.enterRoomCompletion(bError);
    });
}


- (void)onExitRoom:(NSInteger)reason {
    //离开房间;
    NSString *str = [NSString stringWithFormat:@"离开房间: [TRTCErrorode = %ld]", (long)reason];
    NSLog(@"%@", str);
}


/**
 * 有新的用户加入了当前视频房间
 */
- (void)onRemoteUserEnterRoom:(NSString *)userId {
    NSLog(@"onRemoteUserEnterRoom: %@", userId);
    [self remoteUserEnterRoomHandler:userId];
}
/**
 * 有用户离开了当前视频房间
 */
- (void)onRemoteUserLeaveRoom:(NSString *)userId reason:(NSInteger)reason {
    NSLog(@"onRemoteUserLeaveRoom: %@", userId);
    [self remoteUserLeaveRoomHandler:userId];
}

- (void)onUserVideoAvailable:(NSString *)userId available:(BOOL)available {
    NSLog(@"onUserVideoAvailable:userId:%@ available:%u", userId, available);

    __block TXView *view = nil;
    if (userId != nil) {
        if (available) {
            view = [[UIView alloc] init];
            TRTCRenderParams *params = [[TRTCRenderParams alloc] init];
            params.fillMode = TRTCVideoFillMode_Fit;
            [[TRTCCloud sharedInstance] startRemoteView:userId streamType:TRTCVideoStreamTypeBig view:view];
            [[TRTCCloud sharedInstance] setRemoteRenderParams:userId streamType:TRTCVideoStreamTypeBig params:params];
            [[TRTCCloud sharedInstance] setRemoteVideoRenderDelegate:userId delegate:self pixelFormat:TRTCVideoPixelFormat_NV12 bufferType:TRTCVideoBufferType_PixelBuffer];
        }
        else {
            [[TRTCCloud sharedInstance] stopRemoteView:userId streamType:TRTCVideoStreamTypeBig];
        }
    }
    [self performOnUserVideoAvailable:userId available:available view:view];
}

- (void)onNetworkQuality:(TRTCQualityInfo *)localQuality remoteQuality:(NSArray<TRTCQualityInfo *> *)remoteQuality {
    YcoreNetworkQualityModel *localModel = [self getNetworkQualityModelWithInfo:localQuality];
    NSMutableArray *arr = [NSMutableArray array];
    for (TRTCQualityInfo *info in remoteQuality) {
        [arr addObject:[self getNetworkQualityModelWithInfo:info]];
    };
    
    
    [self performOnNetworkQuality:localModel remoteQuality:arr];
}

#pragma mark — TRTCVideoRenderDelegate
-(void)onRenderVideoFrame:(TRTCVideoFrame *)frame userId:(NSString *)userId streamType:(TRTCVideoStreamType)streamType
{
    [self performOnRenderVideoFrame:[YCOVideoFrame frameWithTRTCFrame:frame] userId:userId];
}

#pragma mark — TRTCAudioFrameDelegate
///混音前的每一路远程用户的音频数据回调
- (void)onRemoteUserAudioFrame:(TRTCAudioFrame *)frame userId:(NSString *)userId
{
    @autoreleasepool {
        YCOAudioFrame *ycFrame = [YCOAudioFrame frameWithTRTCFrame:frame];
        [self performonPlayAudioFrame:ycFrame userId:userId];
    }
}

///本地麦克风采集到的音频数据回调
-(void)onCapturedAudioFrame:(TRTCAudioFrame *)frame
{
    @autoreleasepool {
        YCOAudioFrame *ycFrame = [YCOAudioFrame frameWithTRTCFrame:frame];
        ycFrame.volume = self.localVolume;
        [self performOnCapturedAudioFrame:ycFrame];
    }
}

- (void)onMixedAllAudioFrame:(TRTCAudioFrame *)frame {
    @autoreleasepool {
        YCOAudioFrame *ycFrame = [YCOAudioFrame frameWithTRTCFrame:frame];
        [self performOnMixAudioFrame:ycFrame];
    }
}

- (void)onUserVoiceVolume:(NSArray<TRTCVolumeInfo *> *)userVolumes totalVolume:(NSInteger)totalVolume {
    [self updateLocalVolume:userVolumes];
}

#pragma mark — 自定义音视频推流
-(void)pushVideoBuffer:(CMSampleBufferRef)sampleBuffer
{
    if (!self.pushable) {
        return;
    }
    [[TRTCCloud sharedInstance] sendCustomVideoData:TRTCVideoStreamTypeBig frame:[self convertVideoSampleBuffer:sampleBuffer]];
}

-(void)pushAudioBuffer:(CMSampleBufferRef)sampleBuffer
{
    if (!self.pushable) {
        return;
    }
    
    [[TRTCCloud sharedInstance] sendCustomAudioData:[self convertAudioSmapleBuffer:sampleBuffer]];
}

-(void)pushAudioPcmData:(NSData *)pcmData sampleRate:(int64_t)sampleRate channels:(int)channels timestamp:(int32_t)timestamp
{
    if (!self.pushable)
    {
        return;
    }
    TRTCAudioFrame *frame = [[TRTCAudioFrame alloc] init];
    frame.data = pcmData;
    frame.sampleRate = sampleRate;
    frame.channels = channels;
    frame.timestamp = timestamp;
    [[TRTCCloud sharedInstance] sendCustomAudioData:frame];
}

#pragma mark — 转换
- (TRTCAudioFrame *)convertAudioSmapleBuffer:(CMSampleBufferRef) audioSample
{
    
    AudioStreamBasicDescription inAudioStreamBasicDescription = *CMAudioFormatDescriptionGetStreamBasicDescription((CMAudioFormatDescriptionRef)CMSampleBufferGetFormatDescription(audioSample));
    
    //获取pcm数据大小
    Size size = CMSampleBufferGetTotalSampleSize(audioSample);
    
    //分配空间
    int8_t *audio_data = (int8_t *)malloc(size); memset(audio_data, 0, size);
    
    //获取CMBlockBuffer, 这里面保存了PCM数据
    CMBlockBufferRef blockBufferRef = CMSampleBufferGetDataBuffer(audioSample);
    
    //将数据copy到我们分配的空间中
    CMBlockBufferCopyDataBytes(blockBufferRef, 0, size, audio_data);
    
    NSData *data = [NSData dataWithBytes:audio_data length:size];
    
    CMTime currentVideoTimestamp = CMSampleBufferGetPresentationTimeStamp(audioSample);
    Float64 currentSecond = CMTimeGetSeconds(currentVideoTimestamp);
    
    uint32_t channels = inAudioStreamBasicDescription.mChannelsPerFrame;
    uint32_t sampleRate = inAudioStreamBasicDescription.mSampleRate;

    TRTCAudioFrame *frame = [[TRTCAudioFrame alloc] init];
    frame.data = data;
    frame.sampleRate = sampleRate;
    frame.channels = channels;
    frame.timestamp = currentSecond;
    
    free(audio_data);
    return frame;
}

- (TRTCVideoFrame *)convertVideoSampleBuffer:(CMSampleBufferRef)videoSample
{
    TRTCVideoFrame *frame = [[TRTCVideoFrame alloc] init];
    frame.bufferType = TRTCVideoBufferType_PixelBuffer;
    frame.pixelFormat = TRTCVideoPixelFormat_NV12;
    frame.pixelBuffer = CMSampleBufferGetImageBuffer(videoSample);

    return frame;
}

- (NSString *)getVideoEncParamWithResoluation:(CGSize)videoResolution {
    ///TRTC最大分辨率为1920x1080，以此为最大参照，设置视频推流分辨率
    
    ///参照的尺寸参数
    CGFloat referWidth = 1920;
    CGFloat referHeight = 1080;
    CGFloat referRate = referWidth/referHeight;
    
    ///视频帧的原始尺寸参数
    CGFloat videoWidth = videoResolution.width;
    CGFloat videoHeight = videoResolution.height;
    CGFloat videoRate = videoWidth/videoHeight;
    
    ///推流编码参数
    int encWidth = referWidth;
    int encHeight = referHeight;
    
    if (videoRate >= referRate) {
        encWidth = referWidth;
        encHeight = encWidth / videoRate;
    }
    else {
        encHeight = referHeight;
        encWidth = encHeight * videoRate;
    }
    
    if (encWidth % 2) {
        encWidth++;
    }
    if (encHeight % 2) {
        encHeight++;
    }
    
    NSDictionary * jsonObject = @{
        @"api":@"setVideoEncodeParamEx",
        @"params":@{
                @"codecType":@(0),              // 0:软编 or 1:硬编
                @"softwareCodecParams":@{     // 软编控制参数
                @"profile":@(1),            // 编码profile级别  1:baseline   2:main      3:high
                @"enableRealTime":@(0),     // 实时模式     0:关闭   1:开启
                },@"videoWidth":@(encWidth),     // 目标分辨率width (SDK 按照这个分辨率的横竖方向编码)
        @"videoHeight":@(encHeight),    // 目标分辨率height (SDK 按照这个分辨率的横竖方向编码)
        @"videoFps":@(15),
        @"videoBitrate":@(3600),    // 码率 单位kbps
        @"streamType":@(0),         // 参考 TRTCVideoStreamType
        @"rcMethod":@(2)           // 1:CBR, 2:VBR
        }
    };
    
    return [jsonObject yy_modelToJSONString];
    
}

- (void)updateLocalVolume:(NSArray<TRTCVolumeInfo *> *)volumeInfo {
    __block double volume = 0;
    [volumeInfo enumerateObjectsUsingBlock:^(TRTCVolumeInfo * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (!obj.userId) {
            volume = (double)obj.volume/100.0;
            *stop = YES;
        }
    }];

    self.localVolume = volume;
}

- (YcoreNetworkQualityModel *)getNetworkQualityModelWithInfo:(TRTCQualityInfo *)info {
    YcoreNetworkQualityModel *model = [[YcoreNetworkQualityModel alloc] init];
    model.userId = info.userId;
    
    YcoreNetPingState state;
    switch (info.quality) {
        case TRTCQuality_Excellent:
        case TRTCQuality_Good:
            state = YcoreNetPingState_Good;
            break;
        case TRTCQuality_Poor:
            state = YcoreNetPingState_Common;
            break;
        case TRTCQuality_Bad:
        case TRTCQuality_Vbad:
            state = YcoreNetPingState_Bad;
            break;
            
        default:
            state = YcoreNetPingState_Unreachable;
            break;
    }
    
    return model;
}


#pragma mark — 音效
-(NSInteger)playAudioEffectWithSoundId:(NSInteger)soundId filePath:(NSString *)filePath progress:(nonnull void (^)(CGFloat))progress completion:(nonnull YcoreRecordCompletion)completion
{
    NSInteger result = [super playAudioEffectWithSoundId:soundId filePath:filePath progress:progress completion:completion];
    if (result == 0) {
        TXAudioEffectManager *manager = [[TRTCCloud sharedInstance] getAudioEffectManager];
        [manager setAllMusicVolume:100];
        TXAudioMusicParam *param = [[TXAudioMusicParam alloc] init];
        param.ID = (int32_t)soundId;
        param.path = filePath;
        [manager startPlayMusic:param onStart:^(NSInteger errCode) {
            
        } onProgress:^(NSInteger progressMs, NSInteger durationMs) {
            if (progress) progress(progressMs/(1.0 * durationMs));
        } onComplete:^(NSInteger errCode) {
            if (completion) completion(nil);
        }];
    }
    return result;
}

-(void)stopAudioEffectWithSoundId:(NSInteger)soundId
{
    TXAudioEffectManager *manager = [[TRTCCloud sharedInstance] getAudioEffectManager];
    [manager stopPlayMusic:(int32_t)soundId];
}

-(void)pauseAudioEffectWithSoundId:(NSInteger)soundId
{
    TXAudioEffectManager *manager = [[TRTCCloud sharedInstance] getAudioEffectManager];
    [manager pausePlayMusic:(int32_t)soundId];
}

-(void)resumeAudioEffectWithSoundId:(NSInteger)soundId
{
    TXAudioEffectManager *manager = [[TRTCCloud sharedInstance] getAudioEffectManager];
    [manager resumePlayMusic:(int32_t)soundId];
}

-(NSInteger)getAudioEffectPublishVolumeWithSoundId:(NSInteger)soundId
{
    return _audioEffectPublishVolume;
}

-(void)setAudioEffectPublishVolumeWithSoundId:(NSInteger)soundId volume:(NSInteger)volume
{
    if (volume < 0) {
        volume = 0;
    }
    
    if (volume > 100) {
        volume = 100;
    }
    
    _audioEffectPublishVolume = volume;
    
    TXAudioEffectManager *manager = [[TRTCCloud sharedInstance] getAudioEffectManager];
    [manager setMusicPublishVolume:0 volume:_audioEffectPublishVolume];
}

-(NSInteger)getAudioEffectPlayoutVolumeWithSoundId:(NSInteger)soundId
{
    return _audioEffectPlayoutVolume;
}

-(void)setAudioEffectPlayoutVolumeWithSoundId:(NSInteger)soundId volume:(NSInteger)volume
{
    if (volume < 0) {
        volume = 0;
    }
    
    if (volume > 100) {
        volume = 100;
    }
    
    _audioEffectPlayoutVolume = volume;
    TXAudioEffectManager *manager = [[TRTCCloud sharedInstance] getAudioEffectManager];
    [manager setMusicPlayoutVolume:0 volume:_audioEffectPlayoutVolume];
}

@end
