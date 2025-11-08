//
//  YcoreASRManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/23.
//

#import <Foundation/Foundation.h>

#import <QCloudRealTime/QCloudRealTimeRecognizer.h>
#import <QCloudRealTime/QCloudConfig.h>
#import <QCloudRealTime/QCloudRealTimeResult.h>
#import <QCloudRealTime/QCloudAudioDataSource.h>

NS_ASSUME_NONNULL_BEGIN

@class YcoreASRAudioDataSource;

/**
 识别结果回调
 @param result  是否识别成功。如果识别中有keywords中的关键字，表示成功。
 @param keyword 识别到的关键字。
 @param error   识别错误。
 */
typedef void(^YcoreASRBlock)(BOOL result, NSString *keyword, NSError * _Nullable error);

/** 语音识别工具 */
@interface YcoreCustomASRManager : NSObject

/** 是否正在识别 */
@property (nonatomic,assign,readonly) BOOL isASR;

/**
 开启语音识别
 @param keywords    语音识别的关键字
 @param completion  结果回调
 */
- (void)startASRWithKeywords:(NSArray<NSString *> *)keywords completion:(YcoreASRBlock)completion;
/** 关闭语音识别 */
- (void)stopASR;

/** 输入语音识别的音频数据。格式为pcm的采样率为16k，采样深度为16的原始音频数据 */
- (void)sendAduioData:(NSData *)pcmData;


@end

@interface YcoreASRAudioDataSource : NSObject<QCloudAudioDataSource>

-(void)sendAudioData:(NSData *)pcmData;

@end

NS_ASSUME_NONNULL_END
