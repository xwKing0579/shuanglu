//
//  YcoreVideoConfig.m
//  YcViewLib
//
//  Created by 顾龙威 on 2020/3/9.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import "YCOVideoConfig.h"

@implementation YCOVideoConfig

+(YCOVideoConfig *)defaultConfig {
    YCOVideoConfig *config = [[YCOVideoConfig alloc] init];
    
    config.size = CGSizeMake(640, 480);
//    NSString *documentPath = NSSearchPathForDirectoriesInDomains(NSDocumentDirectory, NSUserDomainMask, YES)[0];
//    NSString *videoDir = [documentPath stringByAppendingString:@"/video"];
//    NSFileManager *fileManager = [NSFileManager defaultManager];
//    if(![fileManager fileExistsAtPath:videoDir]){
//        [fileManager createDirectoryAtPath:videoDir withIntermediateDirectories:YES attributes:nil error:nil];
//    }
//    config.outputVideoPath = [NSString stringWithFormat:@"%@/video/%@.mp4",documentPath,[NSUUID UUID].UUIDString];
    
    config.bitrate = 500000;
    config.keyFrame = 30;
    
    config.isFrontCamera = YES;
    
    return config;
}

@end
