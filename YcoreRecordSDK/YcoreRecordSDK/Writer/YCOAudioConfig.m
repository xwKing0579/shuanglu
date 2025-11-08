//
//  YcoreAudioConfig.m
//  YcViewLib
//
//  Created by 顾龙威 on 2020/3/9.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import "YCOAudioConfig.h"

@implementation YCOAudioConfig

+(YCOAudioConfig *)defaultConfig {
    YCOAudioConfig *config = [[YCOAudioConfig alloc] init];
    config.channel = 1;
    config.bitrate = 64000;
    config.sampleRate = 48000;
    config.sampleTime = 0.02;
    config.isStuffSilence = YES;
    return config;
}

-(int)sampleLen
{
    return self.channel * self.sampleRate * self.sampleTime * 16/8;
}

@end
