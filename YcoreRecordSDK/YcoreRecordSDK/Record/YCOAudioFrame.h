//
//  YcoreAudioFrame.h
//  YcoreCapture
//
//  Created by glw on 2020/7/21.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <TXLiteAVSDK_TRTC/TRTCCloud.h>

NS_ASSUME_NONNULL_BEGIN

@interface YCOAudioFrame : NSObject

///音频数据
@property (nonatomic,strong) NSData *data;

///采集音频分贝(0-1)
@property (nonatomic,assign) double volume;

///采样率
@property (nonatomic,assign) NSInteger sampleRate;

///声道数
@property (nonatomic,assign) int channels;

/// 每帧的采样时间;默认0.02s
@property (nonatomic,assign) Float64 sampleTime;

///时间戳，单位ms
@property (nonatomic,assign) uint64_t timestamp;

/** 每帧的数据长度(默认采样深度16bit；) 计算方法为：48000 × 0.02s × 1 × 16bit = 15360bit = 1920字节 */
@property (nonatomic,assign, readonly) int sampleLen;

+(instancetype)frameWithTRTCFrame:(TRTCAudioFrame *)frame;
//WARN:方案一 转腾讯音频
+(TRTCAudioFrame *)frameWithYcoreFrame:(YCOAudioFrame*)frame;

@end

NS_ASSUME_NONNULL_END
