//
//  YcoreAVWriter.h
//  YcoreCapture
//
//  Created by glw on 2020/7/21.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreMedia/CoreMedia.h>
#import "YCOVideoConfig.h"
#import "YCOAudioConfig.h"
#import "YCOBaseError.h"

NS_ASSUME_NONNULL_BEGIN

@class YCOAVWriter;
@protocol YcoreAVWriterDelegate <NSObject>

/** 开始写入数据回调 */
-(void)ycoreWriterStart:(YCOAVWriter *)writer;

/** 写入发生错误回调 */
-(void)ycoreWriterFail:(YCOAVWriter *)writer error:(YCOBaseError *_Nullable)error;

/** 写入完成或取消回调 */
-(void)ycoreWriterFinish:(YCOAVWriter *)writer;
@end

@interface YCOAVWriter : NSObject

@property (nonatomic,strong) YCOVideoConfig *videoConfig;
@property (nonatomic,strong) YCOAudioConfig *audioConfig;
@property (nonatomic,weak) id<YcoreAVWriterDelegate> delegate;

-(instancetype)init UNAVAILABLE_ATTRIBUTE;
+(instancetype)new UNAVAILABLE_ATTRIBUTE;
-(instancetype)initWithQueue:(dispatch_queue_t)queue;

-(void)prepareToWriter;

-(BOOL)isWritable;

/** 添加视频数据 */
-(void)appendVideoSampleBuffer:(CMSampleBufferRef)sampleBuffer;
-(void)appendVideoPixelBuffer:(CVPixelBufferRef)pixelBuffer;
-(void)appendVideoPixelBuffer:(CVPixelBufferRef)pixelBuffer timestamp:(Float64)timestamp;

/**
* 添加音频数据
* @param data 音频数据（pcm数据）
* @param channels 声道 （取值1或2）
* @param sampleRate 采样率
* @param timestamp 时间戳（单位：s，秒）
*/
-(void)appendAudioData:(NSData *)data channels:(int)channels sampleRate:(Float64)sampleRate timestamp:(Float64)timestamp;

/** 停止写入 */
-(void)finishWriterWithCompletionHandler:(void (^)(YCOBaseError * _Nullable error))completionHandler;

/** 取消写入，并删除已写入的内容 */
-(void)cancelWriter;
- (void)startWriter;
@end

@interface YcoreAudioBufferModel : NSObject

// 音频帧的数据。
@property (nonatomic,strong, nullable) NSData *pcmData;

//音频的声道数
@property (nonatomic,assign) int channel;

//音频的采样率
@property (nonatomic,assign) Float64 sampleRate;

//音频帧的时间戳
@property (nonatomic,assign) Float64 timestamp;

@end

NS_ASSUME_NONNULL_END
