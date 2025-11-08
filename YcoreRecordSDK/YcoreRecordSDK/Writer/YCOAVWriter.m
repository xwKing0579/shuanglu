//
//  YcoreAVWriter.m
//  YcoreCapture
//
//  Created by glw on 2020/7/21.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOAVWriter.h"
#import "YCOBaseError.h"
#import "YcoreRecordSDKDef.h"
#import "YcLogTool.h"

@interface YCOAVWriter ()

@property (nonatomic,strong) AVAssetWriter *assetWriter;
@property (nonatomic,assign) CMTime beginTime;

/** video相关 */
@property (nonatomic,strong) AVAssetWriterInput *videoAssetWriterInput;///视频CMSampleBufferRef文件输入
@property (nonatomic,strong) AVAssetWriterInputPixelBufferAdaptor *pixelBufferAdaptor;///视频CVPixelBufferRef文件输入
@property (nonatomic,assign) NSInteger pixelIndex;
@property (nonatomic,assign) Float64 lastVideoTimestamp;///最近保存的视频时间戳

/** audio相关 */
@property (nonatomic,strong) AVAssetWriterInput *audioAssetWriterInput;///音频CMSampleBufferRef文件输入
@property (nonatomic,strong) dispatch_queue_t writerQueue;
@property (nonatomic,assign) BOOL writable;///可以写入
@property (nonatomic,assign) Float64 lastAudioTimestamp;///最近保存的音频时间戳
@property (nonatomic,strong) NSData *silencePcmData;
@property (nonatomic,strong) NSMutableArray<YcoreAudioBufferModel *> *audioBufferList;//音频帧的数据队列
@property (nonatomic,strong) dispatch_source_t audioTimer;

@property (nonatomic,copy) void (^completionHandler)(YCOBaseError * _Nullable);


@end

@implementation YCOAVWriter

{
    CMSampleBufferRef _silenceAudioBuffer;
}

-(instancetype)initWithQueue:(dispatch_queue_t)queue
{
    self = [super init];
    if (self) {
        
        if (queue)
            _writerQueue = queue;
        else
            _writerQueue = dispatch_queue_create("com.YcoreRecordSDK.YcoreAVWriter", DISPATCH_QUEUE_SERIAL);
        
        self.pixelIndex = 0;
        self.beginTime =kCMTimeZero;
        self.videoConfig = [YCOVideoConfig defaultConfig];
        self.audioConfig = [YCOAudioConfig defaultConfig];
        self.audioConfig.sampleRate = 48000;
        self.audioConfig.channel = 1;
        
        YcLogInfo(@"%@ 初始化音视频写入对象：self == %@, queue == %@", NSStringFromSelector(_cmd), self, _writerQueue);
    }
    return self;
}

#pragma mark — Public

-(void)prepareToWriter
{
    YcLogInfo(@"%@ 准备写入：self == %@", NSStringFromSelector(_cmd), self);
    if (!Ycore_ValidString(_videoConfig.outputVideoPath)) {
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_OutputPath_Null systemError:nil];
    }
    
    if ([[NSFileManager defaultManager] fileExistsAtPath:_videoConfig.outputVideoPath]) {
        NSError *error = nil;
        BOOL result = [[NSFileManager defaultManager] removeItemAtPath:_videoConfig.outputVideoPath error:&error];
        if (!result) {
            YcLogError(@"%@ 创建写入地址失败：self == %@, errorr == %@", NSStringFromSelector(_cmd), self, error);
            [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Init_ClearOutputPathFileError systemError:error];
            return;
        }
    }
    
    _writable = YES;
    _assetWriter = nil;
    _pixelIndex = 0;
    _lastVideoTimestamp = 0;
    _lastAudioTimestamp = 0;
    [self setupAssetWriter];

}

- (void)startWriter {
    Ycore_WeakSelf(self)
    dispatch_async(_writerQueue, ^{
        weakself.writable = YES;
    });
}
-(BOOL)isWritable
{
    return self.writable;
}

-(void)appendVideoSampleBuffer:(CMSampleBufferRef)sampleBuffer
{
    if (!sampleBuffer || sampleBuffer == NULL) return;

    CFRetain(sampleBuffer);
    dispatch_async(_writerQueue, ^{
        CGFloat timestamp = [[NSDate date] timeIntervalSince1970];
        ///过滤掉不符合keyframe的帧
        if (!self->_writable || (self->_lastVideoTimestamp != 0 && (timestamp - self->_lastVideoTimestamp) < 1/(Float64)self.videoConfig.keyFrame)) {
            if (sampleBuffer && sampleBuffer != NULL ) {
                CFRelease(sampleBuffer);
            }
            return;
        }
        
        self->_lastVideoTimestamp = timestamp;
        
        [self checkAssestWriter];
        CMTime time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer);
        [self setupSourceTime:time];
        
//        YcLogInfo(@"%@ 准备写入视频帧：self == %@, timestamp == %lf", NSStringFromSelector(_cmd), self, timestamp);
        
        if (sampleBuffer == NULL) {
            [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_NullBuffer systemError:nil];
//            return;
        }
        
        else if (self.assetWriter.status != AVAssetWriterStatusWriting){
            [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_AppendError systemError:nil];
//            return;
        }
        
        else if (self->_videoAssetWriterInput.readyForMoreMediaData == NO) {
//            [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_NotReadyForMoreMediaData systemError:nil];
//            return;
        }
        
        else if ([self->_videoAssetWriterInput appendSampleBuffer:sampleBuffer] == NO) {
            [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_AppendError systemError:nil];
        }
        else {
//            YcLogInfo(@"%@ 视频帧写入成功: timestamp == %lf", NSStringFromSelector(_cmd), timestamp);
        }
        
        if (sampleBuffer) CFRelease(sampleBuffer);
    });
}

- (void)appendVideoPixelBuffer:(CVPixelBufferRef)pixelBuffer
{
    CVPixelBufferRetain(pixelBuffer);
    dispatch_async(_writerQueue, ^{
        if (self->_writable)
        {
            [self checkAssestWriter];
            CMTime time = kCMTimeZero;
            time.timescale = self->_videoConfig.keyFrame;
            time.value = self.pixelIndex;
            time.flags = kCMTimeFlags_Valid;
            self.pixelIndex += 1;
            [self setupSourceTime:time];
            
            if (pixelBuffer == NULL) {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_NullBuffer systemError:nil];
//                return;
            }
            
            else if (self.assetWriter.status != AVAssetWriterStatusWriting) {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_AppendError systemError:nil];
//                return;
            }
            
            else if (self.videoAssetWriterInput.readyForMoreMediaData == NO) {
//                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_NotReadyForMoreMediaData systemError:nil];
//                return;
            }
            
            else if ([self.pixelBufferAdaptor appendPixelBuffer:pixelBuffer withPresentationTime:time] == NO) {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_AppendError systemError:nil];
            }
        }
        if (pixelBuffer) CVPixelBufferRelease(pixelBuffer);
    });
}

-(void)appendVideoPixelBuffer:(CVPixelBufferRef)pixelBuffer timestamp:(Float64)timestamp
{
    CVPixelBufferRetain(pixelBuffer);
    dispatch_async(_writerQueue, ^{
        if (self->_writable) {
            ///过滤掉不符合keyframe的帧，否者会报出-11036错误
            if (self->_lastVideoTimestamp != 0 && (timestamp - self->_lastVideoTimestamp) < 1/(Float64)self.videoConfig.keyFrame) {
                CVPixelBufferRelease(pixelBuffer);
                return;
            }
            self->_lastVideoTimestamp = timestamp;
            [self checkAssestWriter];
            CMTime time = CMTimeMakeWithSeconds(timestamp, self->_videoConfig.keyFrame);
            [self setupSourceTime:time];
            
            if (pixelBuffer == NULL) {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_NullBuffer systemError:nil];
            }
            
            else if (self.assetWriter.status != AVAssetWriterStatusWriting){
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_AppendError systemError:nil];
//                return;
            }
            
            else if (self.videoAssetWriterInput.readyForMoreMediaData == NO)
            {
                [self writerFailLog];
//                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_NotReadyForMoreMediaData systemError:nil];
            }
            
            else if ([self.pixelBufferAdaptor appendPixelBuffer:pixelBuffer withPresentationTime:time] == NO) {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Video_AppendError systemError:nil];
            }
        }
        if (pixelBuffer) CVPixelBufferRelease(pixelBuffer);
    });
}

-(void)appendAudioData:(NSData *)data channels:(int)channels sampleRate:(Float64)sampleRate timestamp:(Float64)timestamp
{
    dispatch_async(_writerQueue, ^{
        if (!self->_writable) {
            return;
        }
        if ([data isKindOfClass:[NSData class]]) {
            Float64 ts = timestamp;
            Float64 beginTs =  CMTimeGetSeconds(self.beginTime);
            if (self.lastAudioTimestamp == 0) self.lastAudioTimestamp = beginTs;
            
            Float64 interval = ts - self.lastAudioTimestamp;
            if (interval < self.audioConfig.sampleTime) {
                interval = MAX(interval, self.audioConfig.sampleTime);
                ts = self.lastAudioTimestamp + interval;
            }
            
            int rate = round(interval / self.audioConfig.sampleTime) - 1;
            
            if (self.audioConfig.isStuffSilence) {
                
                // 如果当前音频帧的时间戳与上一次音频帧的时间戳之差 <= 每帧音频的采样时间，说明是连续的，可直接写入队列中。
                if (rate < 1) {
//                    YcLogInfo(@"写入音频数据 rate == %d, interval == %lf, current ts == %lf, %lf, last ts == %lf, %lf", rate, interval, timestamp, timestamp - beginTs, self.lastAudioTimestamp, self.lastAudioTimestamp - beginTs);
                    [self yc_addAudioBufferWithData:data channels:channels sampleRate:sampleRate timestamp:ts];
                }
                
                // 如果当前音频帧的时间戳与上一次音频帧的时间戳之差 > 每帧音频的采样时间，则说明音频不连续，为了保证音视频同步，需要填充空白音频
                else {
                    
                    // 创建空白音频数据
                    Float64 lastAudioTimestamp = self.lastAudioTimestamp;
                    
//                    YcLogInfo(@"填充静音数据 rate == %d, interval == %lf, current ts == %lf, %lf, last ts == %lf, %lf", rate, interval, timestamp, timestamp - beginTs, self.lastAudioTimestamp, self.lastAudioTimestamp - beginTs);
                    
                    
                    for (int i = 0; i < rate; i++) {
                        
//                        YcLogInfo(@"填充静音数据 index == %ld, current ts == %lf, %lf", i, lastAudioTimestamp + self.audioConfig.sampleTime * (i + 1), lastAudioTimestamp + self.audioConfig.sampleTime * (i + 1) - beginTs);
                        
                        // 填充空白音频
                        [self yc_addAudioBufferWithData:nil channels:channels sampleRate:sampleRate timestamp:lastAudioTimestamp + self.audioConfig.sampleTime * (i + 1)];
                        
                    }
                    
                    // 写入当前音频帧
                    ts = lastAudioTimestamp + self.audioConfig.sampleTime * (rate + 1);
                    [self yc_addAudioBufferWithData:data channels:channels sampleRate:sampleRate timestamp:ts];
                    
                }
                
            }
            else
                [self yc_addAudioBufferWithData:data channels:channels sampleRate:sampleRate timestamp:ts];
            
        }
        
        [self startAudioTime];
    });
}

-(void)finishWriterWithCompletionHandler:(void (^)(YCOBaseError * _Nullable))completionHandler
{
    dispatch_async(_writerQueue, ^{
        
        YcLogInfo(@"%@ %@, count == %ld", NSStringFromClass([self class]), NSStringFromSelector(_cmd), self.audioBufferList.count);
        
        self->_writable = NO;
        
        if (!Ycore_ValidArray(self.audioBufferList)) {
            [self stopAudioTime];
            [self yc_finishWriterWithCompletionHandler:completionHandler];
        }
        else {
            self.completionHandler = completionHandler;
        }
    });
}

-(void)cancelWriter
{
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    
    Ycore_WeakSelf(self)
    dispatch_async(_writerQueue, ^{
        
        weakself.writable = NO;
        
        [self stopAudioTime];
        
        if (self->_silenceAudioBuffer) {
            CFRelease(self->_silenceAudioBuffer);
        }
        
        YcLogInfo(@"%@ 检查视频写入状态：self.assetWriter == %@, status == %ld", NSStringFromSelector(_cmd), weakself.assetWriter, weakself.assetWriter.status);
        
        if (weakself.assetWriter && weakself.assetWriter.status == AVAssetWriterStatusWriting) {
            YcLogInfo(@"will cancelWriting, 文件是否存在 == %ld", [[NSFileManager defaultManager] fileExistsAtPath:weakself.videoConfig.outputVideoPath]);
            [weakself.assetWriter cancelWriting];
            
            YcLogInfo(@"did cancelWriting, 文件是否存在 == %ld", [[NSFileManager defaultManager] fileExistsAtPath:weakself.videoConfig.outputVideoPath]);
        }
        else
        {
            YcLogInfo(@"%@ %@ will removeItemAtPath", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
            if ([[NSFileManager defaultManager] fileExistsAtPath:self.videoConfig.outputVideoPath]) {
                [[NSFileManager defaultManager] removeItemAtPath:self.videoConfig.outputVideoPath error:nil];
                YcLogInfo(@"%@ %@ did removeItemAtPath", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
            }
        }
    });
}


#pragma mark — Private
-(void)checkAssestWriter
{
    if (_assetWriter == nil) {
        [self setupAssetWriter];
    }
}

/** 创建写入对象 */
-(void)setupAssetWriter
{
    NSURL *outUrl = [NSURL fileURLWithPath:_videoConfig.outputVideoPath];
    NSError *error = nil;
    _beginTime = kCMTimeZero;
    _assetWriter = [AVAssetWriter assetWriterWithURL:outUrl fileType:AVFileTypeMPEG4 error:&error];
    if (error) {
        ///创建AVAssetWriter 失败，执行失败回调
        self.writable = NO;
        self.assetWriter = nil;
        YcLogError(@"%@：self == %@, error == %@", NSStringFromSelector(_cmd), self, error);
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Init_AssetWriterCreateError systemError:error];
    }
    else
    {
        YcLogInfo(@"%@ 准备写入：self == %@, _assetWriter == %@, filePath == %@", NSStringFromSelector(_cmd), self, _assetWriter, _videoConfig.outputVideoPath);
        [self setupAssetWriterVideo];
        [self setupAsssetWriterAudio];
        [_assetWriter startWriting];
        [self performStart];
    }
}

/** 创建视频写入对象 */
-(void)setupAssetWriterVideo
{
    NSDictionary *videoCompressSetting = @{AVVideoAverageBitRateKey:@(_videoConfig.bitrate),
    AVVideoMaxKeyFrameIntervalKey:@(_videoConfig.keyFrame),
    AVVideoExpectedSourceFrameRateKey:@(_videoConfig.keyFrame),
    AVVideoProfileLevelKey : AVVideoProfileLevelH264BaselineAutoLevel};
    
    NSDictionary *codecSetting = @{AVVideoCodecKey:AVVideoCodecTypeH264,
    AVVideoScalingModeKey : AVVideoScalingModeResizeAspectFill,
    AVVideoWidthKey:@(_videoConfig.size.width),
    AVVideoHeightKey:@(_videoConfig.size.height),
    AVVideoCompressionPropertiesKey:videoCompressSetting
    };
    
    _videoAssetWriterInput = [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeVideo outputSettings:codecSetting];
    _pixelBufferAdaptor =[[AVAssetWriterInputPixelBufferAdaptor alloc] initWithAssetWriterInput:_videoAssetWriterInput sourcePixelBufferAttributes:[NSDictionary dictionaryWithObjectsAndKeys:[NSNumber numberWithInt:kCVPixelFormatType_32BGRA],kCVPixelBufferPixelFormatTypeKey,nil]];
    _videoAssetWriterInput.expectsMediaDataInRealTime = YES;
    if ([_assetWriter canAddInput:_videoAssetWriterInput]) {
        [_assetWriter addInput:_videoAssetWriterInput];
        YcLogInfo(@"%@ 创建视频写入对象成功：self == %@, _videoAssetWriterInput == %@", NSStringFromSelector(_cmd), self, _videoAssetWriterInput);
    }
    else
    {
        self.writable = NO;
        self.assetWriter = nil;
        YcLogError(@"%@：self == %@, error == 创建视频写入对象失败", NSStringFromSelector(_cmd), self);
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Init_Video_InputCreateError systemError:nil];
    }
}

/** 创建音频写入对象 */
-(void)setupAsssetWriterAudio
{
    NSDictionary *audioCompressionSettings = @{ AVEncoderBitRatePerChannelKey : @(_audioConfig.bitrate),
    AVFormatIDKey : @(kAudioFormatMPEG4AAC),
    AVNumberOfChannelsKey : @(_audioConfig.channel),
    AVSampleRateKey : @(_audioConfig.sampleRate) };
    _audioAssetWriterInput = [AVAssetWriterInput assetWriterInputWithMediaType:AVMediaTypeAudio outputSettings:audioCompressionSettings];
    _audioAssetWriterInput.expectsMediaDataInRealTime = YES;
    
    if ([_assetWriter canAddInput:_audioAssetWriterInput]) {
        [_assetWriter addInput:_audioAssetWriterInput];
        YcLogInfo(@"%@ 创建音频写入对象成功：self == %@, _audioAssetWriterInput == %@", NSStringFromSelector(_cmd), self, _audioAssetWriterInput);
    }
    else
    {
        self.writable = NO;
        self.assetWriter = nil;
        YcLogError(@"%@：self == %@, error == 创建音频写入对象失败", NSStringFromSelector(_cmd), self);
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Init_Audio_InputCreateError systemError:nil];
    }
    
    _audioBufferList = [NSMutableArray array];
}

/** 设置写入的起始时间 */
-(void)setupSourceTime:(CMTime)time
{
    if (CMTimeCompare(_beginTime, kCMTimeZero) == 0) {
        _beginTime = time;
        [_assetWriter startSessionAtSourceTime:_beginTime];
    }
}

- (void)startAudioTime {
    if (_audioTimer) return;
    
    Ycore_WeakSelf(self)
    _audioTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, self.writerQueue);
    dispatch_source_set_timer(_audioTimer, DISPATCH_TIME_NOW, 0.01 * NSEC_PER_SEC, 0 * NSEC_PER_SEC);
    dispatch_source_set_event_handler(_audioTimer, ^{
        
        if (Ycore_ValidArray(weakself.audioBufferList)) {
            YcoreAudioBufferModel *buffer = weakself.audioBufferList.firstObject;
            BOOL res = [weakself yc_appendAudioData:buffer.pcmData ? buffer.pcmData : weakself.silencePcmData channels:buffer.channel sampleRate:buffer.sampleRate timestamp:buffer.timestamp];
            [weakself.audioBufferList removeObject:buffer];
        }
        else if (!weakself.writable) {
            [weakself stopAudioTime];
            if (weakself.completionHandler) {
                [weakself yc_finishWriterWithCompletionHandler:weakself.completionHandler];
                weakself.completionHandler = nil;
            }
        }
        
    });
    dispatch_resume(_audioTimer);
}

- (void)stopAudioTime {
    if (self.audioTimer) {
        dispatch_source_cancel(self.audioTimer);
        self.audioTimer = nil;
    }
}

// 缓冲音频帧数据
- (void)yc_addAudioBufferWithData:(NSData * _Nullable)data channels:(int)channels sampleRate:(Float64)sampleRate timestamp:(Float64)timestamp {
    YcoreAudioBufferModel *buffer = [[YcoreAudioBufferModel alloc] init];
    buffer.pcmData = data;
    buffer.channel = channels;
    buffer.sampleRate = sampleRate;
    buffer.timestamp = timestamp;
    [self.audioBufferList addObject:buffer];
    self.lastAudioTimestamp = timestamp;
}

// 写入音频帧数据
- (BOOL)yc_appendAudioData:(NSData *)data channels:(int)channels sampleRate:(Float64)sampleRate timestamp:(Float64)timestamp {
    BOOL res = NO;
    
    CMSampleBufferRef buff =  [self createAudioSample:(void *)data.bytes frame:(UInt32)data.length channels:channels sampleRate:sampleRate timestamp:timestamp];
    if (buff != nil)
    {
        res = [self yc_appendAudioSampleBuffer:buff];
        CFRelease(buff);
    }
    
    return res;
}

-(BOOL)yc_appendAudioSampleBuffer:(CMSampleBufferRef)sampleBuffer
{
    BOOL res = NO;
    
    CFRetain(sampleBuffer);
        
        Float64 beginTs =  CMTimeGetSeconds(self.beginTime);
        Float64 timestamp =  CMTimeGetSeconds(CMSampleBufferGetPresentationTimeStamp(sampleBuffer));
        
        if (self->_writable && self.assetWriter.status == AVAssetWriterStatusWriting)
        {
            [self checkAssestWriter];
            CMTime time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer);
            [self setupSourceTime:time];
            
//            YcLogInfo(@"%@ 准备写入音频帧：self == %@, time.value == %lld, time.timescale == %d", NSStringFromSelector(_cmd), self, time.value, time.timescale);
            
            if (sampleBuffer == NULL) {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Audio_NullBuffer systemError:nil];
            }
            
            else if (self.assetWriter.status != AVAssetWriterStatusWriting){
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Audio_AppendError systemError:nil];
//                return;
            }
            
            else if (self->_audioAssetWriterInput.readyForMoreMediaData == NO)
            {
//                YcLogInfo(@"写入音频数据 失败 readyForMoreMediaData == NO  last ts == %lf, %lf, current ts == %lf, %lf", timestamp, timestamp - beginTs, self.lastAudioTimestamp, self.lastAudioTimestamp - beginTs);
//                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Audio_NotReadyForMoreMediaData systemError:nil];
            }
            else if ([self->_audioAssetWriterInput appendSampleBuffer:sampleBuffer] == NO)
            {
                [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Audio_AppendError systemError:nil];
            }
            else {
                res = YES;
//                YcLogInfo(@"%@ 音频帧写入成功: self == %@, time.value == %lld, time.timescale == %d", NSStringFromSelector(_cmd), self, time.value, time.timescale);
//                YcLogInfo(@"写入音频数据成功 last ts == %lf, %lf, current ts == %lf, %lf", timestamp, timestamp - beginTs, self.lastAudioTimestamp, self.lastAudioTimestamp - beginTs);
//                self.lastAudioTimestamp = timestamp;
            }
        }
        if (sampleBuffer) CFRelease(sampleBuffer);
    
    return res;
}

- (void)yc_finishWriterWithCompletionHandler:(void (^)(YCOBaseError * _Nullable))completionHandler
{
    YcLogInfo(@"%@ %@, count == %ld", NSStringFromClass([self class]), NSStringFromSelector(_cmd), self.audioBufferList.count);
    
    if (self->_silenceAudioBuffer) {
        CFRelease(self->_silenceAudioBuffer);
    }
    
    YcLogInfo(@"%@ 检查视频写入状态：self.assetWriter == %@, status == %ld", NSStringFromSelector(_cmd), self->_assetWriter, self->_assetWriter.status);

    if (self->_assetWriter && self->_assetWriter.status != AVAssetWriterStatusCompleted) {
        [self->_videoAssetWriterInput markAsFinished];
        [self->_audioAssetWriterInput markAsFinished];
        
        __weak typeof(self) weakself = self;
        [self->_assetWriter finishWritingWithCompletionHandler:^{
            
            YcLogInfo(@"%@ 结束视频写入完成：self.assetWriter == %@, status == %ld", NSStringFromSelector(_cmd), weakself.assetWriter, weakself.assetWriter.status);
            
            YCOBaseError *error = nil;
            AVAssetWriterStatus status = weakself.assetWriter.status;
            if (status == AVAssetWriterStatusCompleted) {
                
                YcLogInfo(@"%@ 结束视频写入完成：filePath == %@, status == %ld", NSStringFromSelector(_cmd), weakself.videoConfig.outputVideoPath, weakself.assetWriter.status);
                if ([[NSFileManager defaultManager] fileExistsAtPath:weakself.videoConfig.outputVideoPath]) {
                    [weakself performFinish];
                }
                else
                {
                    error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_AVWriter_Output_FileNotExists];
                    YcLogError(@"%@ 导出视频文件不存在：error == %@", NSStringFromSelector(_cmd), error);
                    [weakself performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Output_FileNotExists systemError:nil];
                }
            }
            else
            {
                NSError *err = weakself.assetWriter.error;
                YcLogError(@"%@ 1导出视频失败：error == %@", NSStringFromSelector(_cmd), err);
                error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_AVWriter_FinishError systermError:err];
                [weakself performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_FinishError systemError:error];
            }
            
            if (completionHandler) {
                completionHandler(error);
            }
        }];
    }
    else if (self->_assetWriter.error)
    {
        NSError *err = self.assetWriter.error;
        YcLogError(@"%@ 2导出视频失败：error == %@", NSStringFromSelector(_cmd), err);
        YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_AVWriter_FinishError systermError:err];
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_FinishError systemError:err];
        if (completionHandler) completionHandler(error);
    }
    else
    {
        YcLogInfo(@"%@ 结束视频导出：self.assetWriter == %@, status == %ld", NSStringFromSelector(_cmd), self->_assetWriter, self->_assetWriter.status);
        if (completionHandler) {
            completionHandler(nil);
        }
        [self performFinish];
    }
}

/**
 使用音频的pcm数据填充buffer
 @param audioData 音频的原生数据
 @param len 数据的长度
 @param channels 声道数
 @param sampleRate 采样率
 @param timestamp 时间戳(单位s)
 */
-(CMSampleBufferRef)createAudioSample:(void *)audioData frame:(UInt32)len channels:(int)channels sampleRate:(Float64)sampleRate timestamp:(Float64)timestamp
{
//    int channels = 1;//2;
    AudioBufferList audioBufferList;
    audioBufferList.mNumberBuffers = 1;
    audioBufferList.mBuffers[0].mNumberChannels=channels;
    audioBufferList.mBuffers[0].mDataByteSize=len;
    audioBufferList.mBuffers[0].mData = audioData;
    
    AudioStreamBasicDescription asbd = [self getAudioFormatWithChannels:channels sampleRate:sampleRate];
    
    CMSampleBufferRef buff = NULL;
    
    CMFormatDescriptionRef format = NULL;
    
    CMTime time = CMTimeMake(len/(2*channels) , sampleRate);
    if (timestamp > 0) {
        time = CMTimeMakeWithSeconds(timestamp, sampleRate);
    }
    
    CMSampleTimingInfo timing = {CMTimeMake(1,sampleRate), time, kCMTimeInvalid };
    
    OSStatus error = 0;
    
    if(format == NULL)
        
        error = CMAudioFormatDescriptionCreate(kCFAllocatorDefault, &asbd, 0, NULL, 0, NULL, NULL, &format);
    
    error = CMSampleBufferCreate(kCFAllocatorDefault, NULL, false, NULL, NULL, format, len/(2*channels), 1, &timing, 0, NULL, &buff);
    
    if ( error ) {
        NSLog(@"CMSampleBufferCreate returned error: %ld", (long)error);
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Audio_DataStuffBufferError systemError:nil];
        CFRelease(format);
        CFRelease(buff);
        return NULL;
    }
    
    error = CMSampleBufferSetDataBufferFromAudioBufferList(buff, kCFAllocatorDefault, kCFAllocatorDefault, 0, &audioBufferList);
    
    if( error )
    {
        NSLog(@"CMSampleBufferSetDataBufferFromAudioBufferList returned error: %ld", (long)error);
        [self performWriterFailWithErrorType:YcoreBaseErrorType_AVWriter_Input_Audio_DataStuffBufferError systemError:nil];
        CFRelease(format);
        CFRelease(buff);
        return NULL;
    }
    CFRelease(format);
    return buff;
}

-(AudioStreamBasicDescription) getAudioFormatWithChannels:(int)channels sampleRate:(Float64)sampleRate
{
    AudioStreamBasicDescription format;
    
    format.mSampleRate = sampleRate;
    
    format.mFormatID = kAudioFormatLinearPCM;
    
    format.mFormatFlags = kLinearPCMFormatFlagIsPacked | kLinearPCMFormatFlagIsSignedInteger;
    
    format.mBytesPerPacket = channels * 2;
    
    format.mFramesPerPacket = 1;
    
    format.mBytesPerFrame = channels * 2;
    
    format.mChannelsPerFrame = channels;
    
    format.mBitsPerChannel = 16;
    
    format.mReserved = 0;
    
    return format;
}

-(NSData *)silencePcmData
{
    if (!_silencePcmData) {
        Byte *bytes = malloc(self.audioConfig.sampleLen);
        for (int i = 0; i < self.audioConfig.sampleLen; i++) {
            bytes[i] = 1;
        };
        
        _silencePcmData = [[NSData alloc] initWithBytes:bytes length:self.audioConfig.sampleLen];
        free(bytes);
    }
    return _silencePcmData;
}

#pragma mark — Delegate方法
/** 执行代理方法：CaptureWriterStart */
-(void)performStart
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreAVWriterDelegate)] && [self.delegate respondsToSelector:@selector(ycoreWriterStart:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.delegate ycoreWriterStart:self];
        });
    }
}

-(void)performWriterFailWithErrorType:(YcoreBaseErrorType)errorType systemError:(NSError *)error
{
    self.writable = NO;
    
    @autoreleasepool {
        [self writerFailLog];
//        YcLogError(@"%@: self.assetWriter == %@, status == %ld, error == %@, errorType == %ld", NSStringFromSelector(_cmd), self.assetWriter, self.assetWriter.status, error, errorType);
        YCOBaseError *bError = [[YCOBaseError alloc] initWithErrorType:errorType systermError:error];
        if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreAVWriterDelegate)] && [self.delegate respondsToSelector:@selector(ycoreWriterFail:error:)]) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.delegate ycoreWriterFail:self error:bError];
            });
        }
    }
}

-(void)performFinish
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreAVWriterDelegate)] && [self.delegate respondsToSelector:@selector(ycoreWriterFinish:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.delegate ycoreWriterFinish:self];
        });
    }
}

-(void)writerFailLog
{
    if (self.assetWriter && self.assetWriter.status == AVAssetWriterStatusFailed) {
        NSLog(@"写入视频失败：%@，queue -- %@", self.assetWriter.error, self.writerQueue);
    }
}

@end

@implementation YcoreAudioBufferModel

@end
