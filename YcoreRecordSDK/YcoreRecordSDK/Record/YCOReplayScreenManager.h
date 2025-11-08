//
//  YcoreReplayScreenManager.h
//  LFLiveKitDemo
//
//  Created by 顾龙威 on 2020/3/18.
//  Copyright © 2020 admin. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <ReplayKit/ReplayKit.h>
#import "YCOBaseError.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@class YCOReplayScreenManager;
@protocol YcoreReplayScreenManagerDelegate <NSObject>

@optional

-(void)ycoreReplayScreenManager:(YCOReplayScreenManager *)manager error:(YCOBaseError *)error;
//
//-(void)replayScreenManager:(YCOReplayScreenManager *)manager captureSampleBuffer:(CMSampleBufferRef)sampleBuffer sampleBufferType:(RPSampleBufferType)bufferType error:(NSError * _Nullable)error;
- (void)replayScreenManager:(YCOReplayScreenManager *)manager cmtime:(CMTime)cmtime error:(NSError * _Nullable)error;

@end

@interface YCOReplayScreenManager : NSObject

@property (nonatomic,weak) id<YcoreReplayScreenManagerDelegate> delegate;

/** 开始录屏,即开始保存录屏内容 */
-(void)startReplayWithCompletion:(YcoreRecordCompletion)completion handler:(void (^)(CMSampleBufferRef sampleBuffer))handler;

-(void)stopReplay;

/**
 是否能够正常录屏
 @return  返回nil表示录屏功能已经正常执行
 */
-(YCOBaseError *)isEnableReplayScreen;

@end

NS_ASSUME_NONNULL_END
