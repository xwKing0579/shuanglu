//
//  YcoreVideoFrame.h
//  YcoreCapture
//
//  Created by glw on 2020/7/22.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import <TXLiteAVSDK_TRTC/TRTCCloud.h>

NS_ASSUME_NONNULL_BEGIN

@interface YCOVideoFrame : NSObject

@property (nonatomic, assign, nullable) CVPixelBufferRef pixelBuffer;

@property (nonatomic, assign) uint64_t timestamp;

+(instancetype)frameWithTRTCFrame:(TRTCVideoFrame *)frame;


@end

NS_ASSUME_NONNULL_END
