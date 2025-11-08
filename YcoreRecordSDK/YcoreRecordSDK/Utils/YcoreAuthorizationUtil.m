//
//  YcoreAuthorizationUtil.m
//  TestModule
//
//  Created by glw on 2020/12/18.
//

#import "YcoreAuthorizationUtil.h"

@interface YcoreAuthorizationUtil ()

@end

@implementation YcoreAuthorizationUtil

#pragma mark — 视频
/** 摄像头采集是否可用 */
+ (BOOL)isAvailableVideo {
    return [self videoStatus] == AVAuthorizationStatusAuthorized;
}
/** 当前设备的摄像头授权状态 */
+ (YcoreAuthorizationStatus)currentVideoStatus {
    return [self getYcStatusFromAVStatus:[self videoStatus]];
}
/** 处理（若尚未授权，发起授权申请）摄像头的授权 */
+ (void)handleVideoAuthorizationWithCompletion:(YcoreAuthorizationBlock)completion {
    if ([self videoStatus] == AVAuthorizationStatusNotDetermined) {
        ///如果用户尚未授权，那么弹出权限请求框，让用户选择。
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeVideo completionHandler:^(BOOL granted) {
            [self performBlock:completion status:granted ? YcoreAuthorizationStatus_Yes : YcoreAuthorizationStatus_No];
        }];
    } else {
        [self performBlock:completion status:[self currentVideoStatus]];
    }
}

#pragma mark — 音频
/** 麦克风采集是否可用 */
+ (BOOL)isAvailableAudio {
    return [self audioStatus] == AVAuthorizationStatusAuthorized;
}
/** 当前设备的麦克风授权状态 */
+ (YcoreAuthorizationStatus)currentAudioStatus {
    return [self getYcStatusFromAVStatus:[self audioStatus]];
}
/** 处理（若尚未授权，发起授权申请）麦克风的授权 */
+ (void)handleAudioAuthorizationWithCompletion:(YcoreAuthorizationBlock)completion {
    if ([self audioStatus] == AVAuthorizationStatusNotDetermined) {
        ///如果用户尚未授权，那么弹出权限请求框，让用户选择。
        [AVCaptureDevice requestAccessForMediaType:AVMediaTypeAudio completionHandler:^(BOOL granted) {
            [self performBlock:completion status:granted ? YcoreAuthorizationStatus_Yes : YcoreAuthorizationStatus_No];
        }];
    } else {
        [self performBlock:completion status:[self currentAudioStatus]];
    }
}

#pragma mark — 音视频
/** 摄像头和麦克风采集是否可用 */
+ (BOOL)isAvailableAudioAndVideo {
    return ([self isAvailableVideo] && [self isAvailableAudio]);
}
/** 处理（若尚未授权，发起授权申请）摄像头和麦克风的授权 */
+ (void)handleAudioAndVideoAuthorizationWithCompletion:(YcoreAuthorizationBlock)completion {
    ///相机和麦克风都已被拒绝授权，执行completion回调，并返回YcoreAuthorizationStatus_No
   if ([self currentAudioStatus] == YcoreAuthorizationStatus_No ||
       [self currentVideoStatus] == YcoreAuthorizationStatus_No) {
        [self performBlock:completion status:YcoreAuthorizationStatus_No];
    }
    ///相机未申请过授权，弹出提示框，申请授权。授权之后，再执行此方法查询相机和麦克风的状态
    else if ([self currentVideoStatus] == YcoreAuthorizationStatus_Null) {
        [self handleVideoAuthorizationWithCompletion:^(YcoreAuthorizationStatus status) {
            [self handleAudioAndVideoAuthorizationWithCompletion:completion];
        }];
    }
    ///麦克风未申请过授权，弹出提示框，申请授权。授权之后，再执行此方法查询相机和麦克风的状态
    else if ([self currentAudioStatus] == YcoreAuthorizationStatus_Null) {
        [self handleAudioAuthorizationWithCompletion:^(YcoreAuthorizationStatus status) {
            [self handleAudioAndVideoAuthorizationWithCompletion:completion];
        }];
    }
    ///麦克风和相机均以授权，执行completion回调，并返回YcoreAuthorizationStatus_Yes
    else {
        [self performBlock:completion status:YcoreAuthorizationStatus_Yes];
    }
}

#pragma mark — Private
+ (AVAuthorizationStatus)videoStatus {
    return [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeVideo];
}

+ (AVAuthorizationStatus)audioStatus {
    return [AVCaptureDevice authorizationStatusForMediaType:AVMediaTypeAudio];
}

+ (YcoreAuthorizationStatus)getYcStatusFromAVStatus:(AVAuthorizationStatus)status {
    YcoreAuthorizationStatus yc_status;
    switch (status) {
        case AVAuthorizationStatusAuthorized:
            yc_status = YcoreAuthorizationStatus_Yes;
            break;
        case AVAuthorizationStatusRestricted:
        case AVAuthorizationStatusDenied:
            yc_status = YcoreAuthorizationStatus_No;
            break;
            
        default:
            yc_status = YcoreAuthorizationStatus_Null;
            break;
    }
    return yc_status;
}

+ (void)performBlock:(YcoreAuthorizationBlock)block status:(YcoreAuthorizationStatus)status {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (block) block(status);
    });
}

@end
