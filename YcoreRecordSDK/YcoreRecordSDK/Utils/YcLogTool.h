//
//  YcLogTool.h
//  YcUtils
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//


#import <Foundation/Foundation.h>

#define YcLogError(fmt,...) [[YcLogTool logger] log:YcLogLevelError message:[NSString stringWithFormat:fmt,##__VA_ARGS__]]
#define YcLogDebug(fmt,...) [[YcLogTool logger] log:YcLogLevelDebug message:[NSString stringWithFormat:fmt,##__VA_ARGS__]]
#define YcLogInfo(fmt,...) [[YcLogTool logger] log:YcLogLevelInfo message:[NSString stringWithFormat:fmt,##__VA_ARGS__]]
#define YcLogWarning(fmt,...) [[YcLogTool logger] log:YcLogLevelWarning message:[NSString stringWithFormat:fmt,##__VA_ARGS__]]


typedef enum : NSUInteger {
    YcLogLevelDebug,
    YcLogLevelError,
    YcLogLevelInfo,
    YcLogLevelWarning
} YcLogLevel;

@interface YcLogTool : NSObject

+(YcLogTool *)logger;

-(void)sendLogInfoToServer:(NSString *)serverUrl with:(NSString *)logInfo;
-(void)sendLogFileToServer:(NSString *)serverUrl;
-(void)log:(YcLogLevel)logLevel message:(NSString *)msg;

- (NSArray *)getAllLogFilePaths;
- (void)clearAllLogFile;

@end
