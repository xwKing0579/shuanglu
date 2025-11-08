//
//  YcoreTTSManager.h
//  AliyunOSSiOS
//
//  Created by glw on 2020/12/22.
//

#import <Foundation/Foundation.h>
#import <YcoreRecordSDK/YCOBaseError.h>
#import <YcoreRecordSDK/YCOCommonEnum.h>
#import "YcoreBGMManager.h"

NS_ASSUME_NONNULL_BEGIN

@interface YCOTTSManager : NSObject

+ (NSString *)titleWithSpeedType:(YcoreTTSSSpeedType)speed;

+ (float)valueWithSpeedType:(YcoreTTSSSpeedType)speed;

+ (NSString *)titleWithVoiceType:(YcoreTTSSVoiceType)voice;

+ (int)valueWithVoiceType:(YcoreTTSSVoiceType)voice;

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

@end

@interface YcoreQTTSTextSliceModel : NSObject

/** 文本分片 */
@property (nonatomic,copy) NSString *text;

/** 文本分片的id */
@property (nonatomic,copy) NSString *Id;

/** 文本分片是否已播报 */
@property (nonatomic,assign) BOOL isPlayed;

@end

NS_ASSUME_NONNULL_END
