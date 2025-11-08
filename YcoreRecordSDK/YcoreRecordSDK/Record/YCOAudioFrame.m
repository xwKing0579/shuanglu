//
//  YcoreAudioFrame.m
//  YcoreCapture
//
//  Created by glw on 2020/7/21.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOAudioFrame.h"

@implementation YCOAudioFrame

+(instancetype)frameWithTRTCFrame:(TRTCAudioFrame *)frame
{
    YCOAudioFrame *audioFrame = [[YCOAudioFrame alloc] init];
    if (audioFrame) {
        audioFrame.data = [frame.data copy];
        audioFrame.channels = frame.channels;
        audioFrame.timestamp = frame.timestamp;
        audioFrame.sampleRate = frame.sampleRate;
    }
    return audioFrame;
}

//WARN:方案一 转腾讯
+(TRTCAudioFrame *)frameWithYcoreFrame:(YCOAudioFrame*)frame {
    TRTCAudioFrame *audioFrame = [[TRTCAudioFrame alloc] init];
    if (audioFrame) {
        audioFrame.data = frame.data;
        audioFrame.channels = frame.channels;
        audioFrame.timestamp = frame.timestamp;
        audioFrame.sampleRate = frame.sampleRate;
    }
    return audioFrame;
}


-(instancetype)init
{
    self = [super init];
    if (self) {
        self.sampleTime = 0.02;
    }
    return self;
}

-(id)copy
{
    YCOAudioFrame *frame = [YCOAudioFrame new];
    frame.data = self.data;
    frame.sampleRate = self.sampleRate;
    frame.timestamp = self.timestamp;
    frame.channels = self.channels;
    return frame;
}

-(int)sampleLen
{
    return self.channels * self.sampleRate * self.sampleTime * 16/8;
}


@end
