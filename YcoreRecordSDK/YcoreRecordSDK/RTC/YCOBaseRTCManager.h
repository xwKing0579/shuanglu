//
//  YcoreBaseRTCManager.h
//  YcoreCapture
//
//  Created by glw on 2020/8/19.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "YCOAudioMixManager.h"
#import "YCOBaseError.h"
#import "YCOAudioFrame.h"
#import "YCOVideoFrame.h"
#import "YCOCommonEnum.h"
#import <CoreLocation/CoreLocation.h>
#import "YcoreNetworkQualityModel.h"

NS_ASSUME_NONNULL_BEGIN

@protocol YcoreRTCManagerDelegate <NSObject>

@optional

-(void)ycoreRTCManagerOnError:(YCOBaseError *)error;

- (void)onRemoteUserEnterRoom:(NSString *)userId;

- (void)onRemoteUserLeaveRoom:(NSString *)userId;

-(void)onLocation:(CLLocation * _Nullable)location address:(NSString * _Nullable)address userId:(NSString *)userId;

- (void)onUserVideoAvailable:(NSString *)userId available:(BOOL)available view:(UIView * _Nullable)view;

///视频呢数据回调
-(void)onRenderVideoFrame:(YCOVideoFrame *)frame userId:(NSString *)userId;

///混音前的每一路远程用户的音频数据回调
-(void)onPlayAudioFrame:(YCOAudioFrame *)frame userId:(NSString *)userId;

///本地麦克风采集到的音频数据回调
-(void)onCapturedAudioFrame:(YCOAudioFrame *)frame;

///本地和远端音频混合回调
-(void)onMixAudioFrame:(YCOAudioFrame *)frame;

///网络质量的实时统计回调
- (void)onNetworkQuality:(YcoreNetworkQualityModel *)localQuality remoteQuality:(NSArray<YcoreNetworkQualityModel *> *)remoteQuality;

@end


@interface YCOBaseRTCManager : NSObject<YcoreAudioMixManagerDelegate>

@property (nonatomic,weak) id<YcoreRTCManagerDelegate> delegate;

@property (nonatomic,strong, nullable) YCOAudioMixManager *audioMixManager;///音频混合工具

@property (nonatomic,assign) BOOL pushable;///是否可以推流

@property (nonatomic,copy) YcoreRecordCompletion enterRoomCompletion;///进入房间结果回调

- (void)configRTC;

/** 进入房间 */
-(void)enterRoom;

/** 离开房间 */
-(void)exitRoom;

/**
 远端用户进入房间后的后续事件处理
 @param userId 远端用户id
 */
-(void)remoteUserEnterRoomHandler:(NSString *)userId;

/**
远端用户离开房间后的后续事件处理
@param userId 远端用户id
*/
-(void)remoteUserLeaveRoomHandler:(NSString *)userId;

#pragma mark — 自定义音视频推流
/**
 推送视频数据
 @param sampleBuffer    视频帧数据
 */
- (void)pushVideoBuffer:(CMSampleBufferRef)sampleBuffer;

///**
// 推送音频
// @param sampleBuffer    音频帧数据
// */
//- (void)pushAudioBuffer:(CMSampleBufferRef)sampleBuffer;
/**
 * 推送音频
 * @param pcmData 音频pcm数据
 * @param sampleRate 音频采样率
 * @Param channels 声道
 * @param timestamp 时间戳
 */
- (void)pushAudioPcmData:(NSData *)pcmData sampleRate:(int64_t)sampleRate channels:(int)channels timestamp:(int32_t)timestamp;


#pragma mark — 音效
/**
 开始播放音效
 @param soundId         用户给该音效文件分配的ID
 
 @param filePath        音效文件路径
 
 @param progress        播放进度
 
 @param completion      播放完成回调
 
 @return                返回0为成功，其他为失败，并执行错误回调
 */
-(NSInteger)playAudioEffectWithSoundId:(NSInteger)soundId filePath:(NSString *)filePath progress:(void(^)(CGFloat value))progress completion:(YcoreRecordCompletion)completion;

/**
 停止播放音效

 */
-(void)stopAudioEffectWithSoundId:(NSInteger)soundId;

/**
 暂停播放音效
 @param soundId         用户给该音效文件分配的ID
 */
-(void)pauseAudioEffectWithSoundId:(NSInteger)soundId;

/**
 恢复播放音效
 @param soundId         用户给该音效文件分配的ID
 */
-(void)resumeAudioEffectWithSoundId:(NSInteger)soundId;


/**
 获取音效推流音量
 @param soundId         用户给该音效文件分配的ID
 */
-(NSInteger)getAudioEffectPublishVolumeWithSoundId:(NSInteger)soundId;

/**
 设置音效推流音量
 @param soundId         用户给该音效文件分配的ID
 
 @param volume          音量（0~100）
 */
-(void)setAudioEffectPublishVolumeWithSoundId:(NSInteger)soundId volume:(NSInteger)volume;

/**
 获取音效本地播放音量
 @param soundId         用户给该音效文件分配的ID
 */
-(NSInteger)getAudioEffectPlayoutVolumeWithSoundId:(NSInteger)soundId;

/**
 设置音效本地播放音量
 @param soundId         用户给该音效文件分配的ID
 
 @param volume          音量（0~100）
 */
-(void)setAudioEffectPlayoutVolumeWithSoundId:(NSInteger)soundId volume:(NSInteger)volume;

/** 创建房间号 */
+(NSString *)createRoomId;

#pragma mark — YcoreRTCManagerDelegate代理方法检测与回调
-(void)performRTCOnErrorWithErrorType:(YcoreBaseErrorType)errorType systemError:(NSError * _Nullable)error;
- (void)performOnRemoteUserEnterRoom:(NSString *)userId;
- (void)performOnRemoteUserLeaveRoom:(NSString *)userId;
- (void)performOnUserVideoAvailable:(NSString *)userId available:(BOOL)available view:(UIView *)view;
-(void)performOnRenderVideoFrame:(YCOVideoFrame *)frame userId:(NSString *)userId;
-(void)performonPlayAudioFrame:(YCOAudioFrame *)frame userId:(NSString *)userId;
-(void)performOnCapturedAudioFrame:(YCOAudioFrame *)frame;
-(void)performOnMixAudioFrame:(YCOAudioFrame *)frame;
- (void)performOnNetworkQuality:(YcoreNetworkQualityModel *)localQuality remoteQuality:(NSArray<YcoreNetworkQualityModel *> *)remoteQuality;

@end

NS_ASSUME_NONNULL_END
