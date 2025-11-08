//
//  YcoreAudioUtil.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/5/19.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YcoreAudioUtil : NSObject

/**
 转换音频数据格式为采样率16k的单声道数据，满足百度ASR要求
 @param pcmData 原始音频数据
 @param channels 原始音频声道数
 */
+ (NSData *)audioData48KTo16K:(NSData *)pcmData channels:(NSInteger)channels;

@end

NS_ASSUME_NONNULL_END
