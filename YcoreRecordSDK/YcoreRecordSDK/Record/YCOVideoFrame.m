//
//  YcoreVideoFrame.m
//  YcoreCapture
//
//  Created by glw on 2020/7/22.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOVideoFrame.h"

@implementation YCOVideoFrame

+(instancetype)frameWithTRTCFrame:(TRTCVideoFrame *)frame
{
    YCOVideoFrame *videoFrame = [[YCOVideoFrame alloc] init];
    if (videoFrame) {
        videoFrame.pixelBuffer = frame.pixelBuffer;
        videoFrame.timestamp = frame.timestamp;
    }
    return videoFrame;
}

@end
