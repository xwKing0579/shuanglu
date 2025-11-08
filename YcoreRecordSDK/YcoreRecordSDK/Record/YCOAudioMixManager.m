//
//  YcoreAudioMixManager.m
//  YcoreCapture
//
//  Created by glw on 2020/7/24.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOAudioMixManager.h"

@interface YCOAudioMixManager ()

///混合音频数据的队列
@property (nonatomic,strong) dispatch_queue_t mixAudioQueue;

@property (nonatomic,strong) YCOAudioFrame *mainFrame;
@property (nonatomic,strong) NSMutableDictionary *auxiliaryFrameDic;

@end

@implementation YCOAudioMixManager

-(instancetype)init
{
    self = [super init];
    if (self) {
        _mixAudioQueue = dispatch_queue_create("com.YcoreRecordSDK.AudioMixManager", DISPATCH_QUEUE_SERIAL);
        _auxiliaryFrameDic = [NSMutableDictionary dictionary];
    }
    return self;
}

-(void)mixWithMainFrame:(YCOAudioFrame *)frame
{
    dispatch_async(_mixAudioQueue, ^{
        self.mainFrame = [frame copy];
        @autoreleasepool {
            [self mixAudio];
        }
    });
}

-(void)mixWithAuxiliaryFrame:(YCOAudioFrame *)frame userId:(nonnull NSString *)userId
{
    dispatch_async(_mixAudioQueue, ^{
        [self addAuxiliaryFrame:frame userId:userId];
    });
}

#pragma mark — Private
-(void)mixAudio
{
    ///将要混合的辅音流
    NSArray *allAudioSources = [self.auxiliaryFrameDic allValues];
    
    ///将要混合的辅音帧数据）
    NSMutableArray *willMixFrames = [NSMutableArray array];
    
    ///取出每个辅音的第一个音频数据，执行混合
    [allAudioSources enumerateObjectsUsingBlock:^(YCOAudioMixModel *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if ([obj isKindOfClass:[YCOAudioMixModel class]] && obj.frames.count > 0) {
            ///取出需要混合的频帧数据
            [willMixFrames addObject:obj.frames.firstObject];
            
            ///从原有数据中移除将要混合的音频帧数据
            [obj.frames removeObjectAtIndex:0];
            if (obj.frames.count == 0) {
                [self.auxiliaryFrameDic removeObjectForKey:obj.userId];
            }
        }
    }];
    
    
    if (willMixFrames.count > 0) {
        
        NSInteger mixCount = willMixFrames.count + 1;
        NSInteger size = self.mainFrame.data.length;///音频数据的大小
        ///混合后的数据存储对象
        char *bufferMix = malloc(size);
        
        ///混合数据的集合
        char *sourceFile[mixCount];
        
        ///添加辅音
        for (NSInteger i = 0; i < willMixFrames.count; i++) {
            YCOAudioFrame *frame = willMixFrames[i];
            ///如果辅音的声道数大于主音,需要降低声道至于主音相等(暂时只考虑声道数为1或2的情况)
            if (frame.channels > self.mainFrame.channels) {
                frame.data = [self reduceChannelOfPcmData:frame.data];
            }
            sourceFile[i] = (char *)frame.data.bytes;
        }
        ///添加主音
        sourceFile[mixCount - 1] = (char *)self.mainFrame.data.bytes;
        
        ///采样点的阈值
        int const MAX = 32767;
        int const MIN = -32768;
        
        
        double f = 1;
        int output;
        for (int i = 0; i < size/2; i++) {
            int temp = 0;
            for (int j = 0; j < mixCount; j++) {
                char *point = sourceFile[j];
                temp += *(short *)(point + i*2);
            }
            
//            temp = temp/2;
            output = (int)(temp*f);
                     
                    if (output > MAX)
                    {
                        f = (double)MAX / (double)(output);
                        output = MAX;
                    }
                    if (output < MIN)
                    {
                        f = (double)MIN / (double)(output);
                        output = MIN;
                    }
                    if (f < 1)
                    {
                        f += ((double)1 - f) / (double)32;
                    }
                    
                   *(short *)(bufferMix + i*2) = (short)output;
        }
        
        NSData *mixData = [NSData dataWithBytes:bufferMix length:size];
        YCOAudioFrame *frame = [[YCOAudioFrame alloc] init];
        frame.data = mixData;
        frame.sampleRate = self.mainFrame.sampleRate;
        frame.channels = self.mainFrame.channels;
        frame.timestamp = self.mainFrame.timestamp;
        [self performMixDidFinishedWithFrame:frame];
        
        ///清除数据
        free(bufferMix);
        self.mainFrame = nil;
        
    }
    else
    {
        [self performMixDidFinishedWithFrame:self.mainFrame];
        self.mainFrame = nil;
    }
}

-(void)addAuxiliaryFrame:(YCOAudioFrame *)frame userId:(NSString *)userId
{
    if (userId) {
        YCOAudioMixModel *model = self.auxiliaryFrameDic[userId];
        if (model == nil) {
            model = [[YCOAudioMixModel alloc] init];
            model.userId = userId;
            [self.auxiliaryFrameDic setObject:model forKey:userId];
        }
        [model.frames addObject:frame];
    }
}


/** 降低pcmdata的声道(即双声道降为单声道) */
-(NSData *)reduceChannelOfPcmData:(NSData *)pcmData
{
    NSData *singleChnnelData = pcmData;
    ///1.将双声道转换为单声道数据
    Byte *dataByte = (Byte *)pcmData.bytes;
    Byte *newByte = malloc(pcmData.length);
    int j = 0;
    for (int i = 0; i < pcmData.length; i = i + 4, j = j + 2) {
        newByte[j] = dataByte[i];
        newByte[j+1] = dataByte[i+1];
    }
    singleChnnelData = [[NSData alloc] initWithBytes:newByte length:j];
    free(newByte);
    return singleChnnelData;
}

-(void)performMixDidFinishedWithFrame:(YCOAudioFrame *)frame
{
    if (self.delegate && [self.delegate conformsToProtocol:@protocol(YcoreAudioMixManagerDelegate)] && [self.delegate respondsToSelector:@selector(mixDidFinishedWithManager:framme:)]) {
        [self.delegate mixDidFinishedWithManager:self framme:frame];
    }
}


@end

@implementation YCOAudioMixModel

-(instancetype)init
{
    self = [super init];
    if (self) {
        self.frames = [NSMutableArray array];
    }
    return self;
}

@end
