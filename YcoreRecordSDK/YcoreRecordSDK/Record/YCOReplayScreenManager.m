//
//  YcoreReplayScreenManager.m
//  LFLiveKitDemo
//
//  Created by 顾龙威 on 2020/3/18.
//  Copyright © 2020 admin. All rights reserved.
//

#import "YCOReplayScreenManager.h"
#import <ReplayKit/ReplayKit.h>
#import "YcLogTool.h"

@interface YCOReplayScreenManager ()<RPScreenRecorderDelegate>

@property (nonatomic,strong) YCOBaseError *screenError;

@property (nonatomic,copy) YcoreRecordCompletion completion;

@property (nonatomic,assign) NSInteger videoSampleCount;///统计视频帧数

@end

@implementation YCOReplayScreenManager

-(instancetype)init
{
    self = [super init];
    if (self) {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(stopReplay) name:UIApplicationWillTerminateNotification object:nil];
    }
    return self;
}

-(void)startReplayWithCompletion:(YcoreRecordCompletion)completion handler:(void (^)(CMSampleBufferRef sampleBuffer))handler
{
    NSLog(@"++++++++ 开启录屏");
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    self.videoSampleCount = 0;
    self.screenError = nil;
    self.completion = completion;
    if ([RPScreenRecorder sharedRecorder].isRecording) {
        [self performReplayErrorWithErrorType:YcoreBaseErrorType_ReplayScreen_isReplaying systemError:nil];
        return;
    }
    
    if (@available(iOS 11.0, *)) {
        
        [RPScreenRecorder sharedRecorder].delegate = self;
        __weak typeof(self) weakself = self;
        [[RPScreenRecorder sharedRecorder] startCaptureWithHandler:^(CMSampleBufferRef  _Nonnull sampleBuffer, RPSampleBufferType bufferType, NSError * _Nullable error) {
            if (bufferType == RPSampleBufferTypeVideo) {
                if (weakself.videoSampleCount < 10000) weakself.videoSampleCount++;
                dispatch_async(dispatch_get_main_queue(), ^{
                    CMTime cmtime = CMSampleBufferGetPresentationTimeStamp(sampleBuffer);
                    if (cmtime.value && weakself.delegate && [weakself.delegate conformsToProtocol:@protocol(YcoreReplayScreenManagerDelegate)] &&
                        [weakself.delegate respondsToSelector:@selector(replayScreenManager:cmtime:error:)]){
                        [weakself.delegate replayScreenManager:weakself cmtime:cmtime error:error];
                    }
                });
                if (handler) handler(sampleBuffer);

//                if (weakself.delegate && [weakself.delegate conformsToProtocol:@protocol(YcoreReplayScreenManagerDelegate)] && [weakself.delegate respondsToSelector:@selector(replayScreenManager:captureSampleBuffer:sampleBufferType:error:)]) {
//                    [weakself.delegate replayScreenManager:weakself captureSampleBuffer:sampleBuffer sampleBufferType:bufferType error:error];
//                }
            }
        } completionHandler:^(NSError * _Nullable error) {
            NSLog(@"++++++++ 开启录屏 error == %@", error);
            YcLogInfo(@"++++++++ 开启录屏 error == %@", error);
            if (error == nil){
                if (weakself.completion) completion(nil);
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(15 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    if (weakself.videoSampleCount == 0) [weakself performReplayErrorWithErrorType:YcoreBaseErrorType_ReplayScreen_lostVideoSample systemError:nil];
                });
            }
            else
            {
                [weakself performError:error];
            }
        }];
    }
    else
    {
        NSLog(@"当前设备不支持录屏");
        YcLogError(@"当前设备不支持录屏");
        [self performReplayErrorWithErrorType:YcoreBaseErrorType_ReplayScreen_SystemVersionNotSupported systemError:nil];
    }
}

-(void)stopReplay
{
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    
    if ([RPScreenRecorder sharedRecorder].isRecording) {
        if (@available(iOS 11.0, *)) {
            ///结束屏幕录制
            __weak typeof(self) weakself = self;
            [[RPScreenRecorder sharedRecorder] stopCaptureWithHandler:^(NSError * _Nullable error) {
                NSLog(@"finishBroadcastWithHandler:%@", error.localizedDescription);
                if (error) [weakself performReplayErrorWithErrorType:YcoreBaseErrorType_ReplayScreen_StopError systemError:error];
            }];
        }
    }
    self.screenError = nil;
}

-(YCOBaseError *)isEnableReplayScreen
{
    return self.screenError;
}

-(void)performError:(NSError *)error
{
    
    if (error) {
        YcoreBaseErrorType type = YcoreBaseErrorType_System;
        if (error.code == -5801)///拒绝录屏
        {
            type = YcoreBaseErrorType_Authorization_ReplayScreen_Unavailable;
        }
        else if (error.code == -5806)
        {
            type = YcoreBaseErrorType_ReplayScreen_Interrupt;
        }
        else if (error.code == -5807)
        {
            type = YcoreBaseErrorType_ReplayScreen_contentResizeError;
        }
        [self performReplayErrorWithErrorType:type systemError:error];
    }
}

-(void)performReplayErrorWithErrorType:(YcoreBaseErrorType)errorType systemError:(NSError *)error
{
    if (self.screenError == nil) {
        
        YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:errorType systermError:error];
        self.screenError = bError;
        
        if (self.completion) self.completion(bError);
        
        if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreReplayScreenManagerDelegate)] && [self.delegate respondsToSelector:@selector(ycoreReplayScreenManager:error:)]) {
            [self.delegate ycoreReplayScreenManager:self error:bError];
        }
    }
}

#pragma mark — RPScreenRecorderDelegate
- (void)screenRecorder:(RPScreenRecorder *)screenRecorder didStopRecordingWithPreviewViewController:(nullable RPPreviewViewController *)previewViewController error:(nullable NSError *)error
{
    [self performError:error];
    NSLog(@"++++++++ 开启录屏 delegate error == %@", error);
    YcLogError(@"++++++++ 开启录屏 delegate error == %@", error);
}

- (void)screenRecorderDidChangeAvailability:(RPScreenRecorder *)screenRecorder
{
    YcLogInfo(@"replay available == %d", screenRecorder.isAvailable);
}

-(void)addNotification
{
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(stopReplay) name:UIApplicationWillTerminateNotification object:nil];
}

-(void)removeNotification
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(void)dealloc
{
    [self removeNotification];
}
@end
