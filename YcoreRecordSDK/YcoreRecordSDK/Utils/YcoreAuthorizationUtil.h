//
//  YcoreAuthorizationUtil.h
//  TestModule
//
//  Created by glw on 2020/12/18.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

typedef NS_ENUM(NSUInteger, YcoreAuthorizationStatus) {
    /** 未申请授权 */
    YcoreAuthorizationStatus_Null,
    /** 已授权 */
    YcoreAuthorizationStatus_Yes,
    /** 已拒绝或无法授权 */
    YcoreAuthorizationStatus_No,
};

typedef void(^YcoreAuthorizationBlock)(YcoreAuthorizationStatus status);

NS_ASSUME_NONNULL_BEGIN

/**
 设备授权相关的工具
 */
@interface YcoreAuthorizationUtil : NSObject

#pragma mark — 视频
/** 摄像头采集是否可用 */
+ (BOOL)isAvailableVideo;
/** 当前设备的摄像头授权状态 */
+ (YcoreAuthorizationStatus)currentVideoStatus;
/** 处理（若尚未授权，发起授权申请）摄像头的授权 */
+ (void)handleVideoAuthorizationWithCompletion:(YcoreAuthorizationBlock)completion;

#pragma mark — 音频
/** 麦克风采集是否可用 */
+ (BOOL)isAvailableAudio;
/** 当前设备的麦克风授权状态 */
+ (YcoreAuthorizationStatus)currentAudioStatus;
/** 处理（若尚未授权，发起授权申请）麦克风的授权 */
+ (void)handleAudioAuthorizationWithCompletion:(YcoreAuthorizationBlock)completion;

#pragma mark — 音视频
/** 摄像头和麦克风采集是否可用 */
+ (BOOL)isAvailableAudioAndVideo;
/** 处理（若尚未授权，发起授权申请）摄像头和麦克风的授权 */
+ (void)handleAudioAndVideoAuthorizationWithCompletion:(YcoreAuthorizationBlock)completion;

@end

NS_ASSUME_NONNULL_END
