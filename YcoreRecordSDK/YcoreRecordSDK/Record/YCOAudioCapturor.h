//
//  YcoreAudioCapturor.h
//  YcoreCapture
//
//  Created by glw on 2020/8/11.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@protocol YcoreAudioCapturorDelegate

- (void)onAudioCaptureFail:(NSError *)error;

/**
 音频采集回调
 @param pcmData     音频pcm数据
 
 @param sampleRate  音频采样率
 
 @param channels    音频采样声道数
 
 @param timestampMs 采样时间戳（单位：毫秒）
 @param volume  采集到的声音分贝比值（0~1）
 */
- (void)onAudioCapturePcm:(NSData *)pcmData sampleRate:(int)sampleRate channels:(int)channels ts:(uint32_t)timestampMs volume:(double)volume;

@end


@interface YCOAudioCapturor : NSObject

@property(nonatomic, weak)id<YcoreAudioCapturorDelegate> delegate;

+ (instancetype) sharedInstance;

/**
 * 开始采集音频
 * @param sampleRate 采样率
 * @param channels 声道
 * @param sampleLen 采样长度
 */
- (void)start:(int)sampleRate nChannels:(int)channels nSampleLen:(int)sampleLen;

- (void)stop;

@end

NS_ASSUME_NONNULL_END
