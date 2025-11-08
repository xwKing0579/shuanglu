//
//  YcoreASRManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/23.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN


/**
 识别结果回调
 @param result  是否识别成功。如果识别中有keywords中的关键字，表示成功。
 @param keyword 识别到的关键字。
 @param error   识别错误。
 */
typedef void(^YcoreASRBlock)(BOOL result, NSString * _Nullable keyword, NSError * _Nullable error);

/** 语音识别工具 */
@interface YcoreASRManager : NSObject

/** 是否正在识别 */
@property (nonatomic,assign,readonly) BOOL isASR;

/** 开始录音回调（此方法回调，如果error == nil，表明设备的麦克风可正常采集） */
@property (nonatomic,copy) void(^didStartRecordBlock)(NSError * _Nullable error);

/**
 初始化方法
 @param endRecognizeWhenDetectSilence   是否检测到静音停止识别
 */
- (instancetype)initWithEndRecognizeWhenDetectSilence:(BOOL)endRecognizeWhenDetectSilence;

/**
 开启语音识别
 @param keywords    语音识别的关键字
 @param completion  结果回调
 */
- (void)startASRWithKeywords:(NSArray<NSString *> *)keywords completion:(YcoreASRBlock)completion;
/** 关闭语音识别 */
- (void)stopASR;

@end

NS_ASSUME_NONNULL_END
