//
//  YcoreAudioMixManager.h
//  YcoreCapture
//
//  Created by glw on 2020/7/24.
//  Copyright © 2020 yuancore. All rights reserved.
//

/** PS: 1.此方法只适用于，采样率、采样时长、采样深度相同的音频数据。声道如果不同，以主声音为准，对辅声音做降低（或升高）声道处理.
        2.目前代码中只做了降低声道的处理。
        3.一定要保证朱胜银的稳定连续，混合只会在输入主声音后执行*/

#import <Foundation/Foundation.h>
#import "YCOAudioFrame.h"

NS_ASSUME_NONNULL_BEGIN


@class YCOAudioMixManager;

@protocol YcoreAudioMixManagerDelegate <NSObject>

@optional

-(void)mixDidFinishedWithManager:(YCOAudioMixManager *)mixManager framme:(YCOAudioFrame *)frame;


@end

@interface YCOAudioMixManager : NSObject

@property (nonatomic,weak) id<YcoreAudioMixManagerDelegate> delegate;

/**
 混音的主声音。决定最终导出音频数据的属性（时间戳，声道，采样率）
 @param frame       音频数据
 */
-(void)mixWithMainFrame:(YCOAudioFrame *)frame;

/**
 混音的辅声音。
 @param frame       音频数据
 
 @param userId      音频数据对应的用户id
 */
-(void)mixWithAuxiliaryFrame:(YCOAudioFrame *)frame userId:(NSString *)userId;

@end

@interface YCOAudioMixModel : NSObject

@property (nonatomic,copy) NSString *userId;
@property (nonatomic,strong) NSMutableArray<YCOAudioFrame *> *frames;

@end

NS_ASSUME_NONNULL_END
