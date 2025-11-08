//
//  YcoreAudioConfig.h
//  YcViewLib
//
//  Created by 顾龙威 on 2020/3/9.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface YCOAudioConfig : NSObject

+(YCOAudioConfig *)defaultConfig;

/** 声道， 默认为1*/
@property(nonatomic,assign)int channel;

/** 采样率 默认为48000*/
@property(nonatomic,assign)int sampleRate;

/** 每帧的采样时间;默认20ms*/
@property (nonatomic,assign) Float64 sampleTime;

@property(nonatomic,assign)NSInteger bitrate;

/** 每帧的数据长度(默认采样深度16bit；) 计算方法为：48000 × 0.02s × 1 × 16bit = 15360bit = 1920字节 */
@property (nonatomic,assign, readonly) int sampleLen;

/** 当数据丢失时是否自动填充静音数据；YES:填充，NO:不填充；默认为NO;本地音频采集时，因为几乎不存在数据丢失，不需要设置此参数；当收集远端音频数据时，为了保持音视频同步，需要设置为YES */
@property (nonatomic,assign) BOOL isStuffSilence;



@end

NS_ASSUME_NONNULL_END
