//
//  YcoreVideoConfig.h
//  YcViewLib
//
//  Created by 顾龙威 on 2020/3/9.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YCOVideoConfig : NSObject

+(YCOVideoConfig *)defaultConfig;

/** 录制的视频输出路径 */
@property(nonatomic,copy)NSString *outputVideoPath;
@property(nonatomic,assign)CGSize size;

/** 比特率 */
@property(nonatomic,assign)NSInteger bitrate;

/** 帧率 */
@property (nonatomic,assign) int32_t keyFrame;

/** 摄像头位置，默认为YES：前置摄像头 */
@property (nonatomic,assign) BOOL isFrontCamera;


@end

NS_ASSUME_NONNULL_END
