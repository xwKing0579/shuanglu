//
//  YcoreCheckCaptureFunctionManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/10/20.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

#import "YCOBaseError.h"

typedef void(^YcoreCheckCaptureFunctionBlock)(YCOBaseError * _Nullable error);

NS_ASSUME_NONNULL_BEGIN

/** 检测音视频采集功能是否正常的工具 */
@interface YcoreCheckCaptureFunctionManager : NSObject

/** 检测的时间间隔 */
@property (nonatomic,assign) NSTimeInterval interval;

/** 检测功能结果回调 */
@property (nonatomic,copy) YcoreCheckCaptureFunctionBlock block;


/** 开始检测 */
- (void)startCheck;

/** 更新最近一次采集数据返回的时间 */
- (void)updateLastCaptureDate;

/** 停止检测 */
- (void)stopCheck;


/**
 计时器执行方法（即检测方法）。仅为子类拓展使用
 @return 返回当次检测的结果
*/
- (BOOL)checkCaptureFunction;

/**
 处理回调的方法。仅为子类拓展使用
 @param errorType   发生错误的类型
 */
- (void)perfromBlockWithErrorType:(YcoreBaseErrorType)errorType;

@end

/** 视频采集功能检测工具 */
@interface YcoreVideoCheckCaptureFunctionManager : YcoreCheckCaptureFunctionManager
@end


/** 音频采集功能检测工具 */
@interface YcoreAudioCheckCaptureFunctionManager : YcoreCheckCaptureFunctionManager



@end

NS_ASSUME_NONNULL_END
