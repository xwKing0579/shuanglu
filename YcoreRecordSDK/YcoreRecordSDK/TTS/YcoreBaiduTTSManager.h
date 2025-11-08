//
//  YcoreBaiduTTSManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/10/20.
//

#import <Foundation/Foundation.h>
#import <YcoreRecordSDK/YCOBaseError.h>
#import <YcoreRecordSDK/YCOCommonEnum.h>
#import "YcoreBGMManager.h"
#import "BDSSpeechSynthesizer.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreBaiduTTSManager : NSObject

@property (nonatomic,strong) YcoreBGMManager *bgmManager;

/** 播报内容 */
@property (nonatomic, copy) NSString *speakString;

/** 当前状态 */
@property (nonatomic, assign, readonly) YcoreTTSStatus currentStatus;

@property (nonatomic,copy) YcoreTTSProgressBlock progress;

/** 播报结束回调 */
@property (nonatomic,copy) void(^finishedBlock)(YCOBaseError * _Nullable error);

/**
 开始
 */
- (void)startSpeak;


/**
 停止，与start对应
 */
- (BOOL)stopSpeak;

/**
 暂停
 */
- (BOOL)pauseSpeak;


/**
 恢复
 */
- (void)resumeSpeak;

+ (NSString *)titleWithVoiceType:(NSInteger)voice;

+ (NSString *)titleWithSpeedType:(NSInteger)speed;

@end

NS_ASSUME_NONNULL_END
