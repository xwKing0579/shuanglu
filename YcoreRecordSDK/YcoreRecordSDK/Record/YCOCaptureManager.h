//
//  YcoreCaptureManager.h
//  YcoreCapture
//
//  Created by glw on 2020/7/21.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>
#import <UIKit/UIKit.h>
#import "YCOBaseError.h"
#import "YCOAudioFrame.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@protocol YcoreCaptureManagerDelegate <NSObject>

@optional

/** 相机或麦克风的权限不可用回调 */
-(void)ycoreCaptureAuthorizationError:(YCOBaseError *)error;

-(void)ycoreCaptureFail:(YCOBaseError *)error;

/** 视频buffer输出回调 */
-(void)ycoreCaptureDidOutputVideoSampleBuffer:(CMSampleBufferRef)videoSampleBuffer;
/** 音频buffer输出回调 */
-(void)ycoreCaptureDidOutputAudioframe:(YCOAudioFrame *)audioFrame;
/** 检测到人脸回调 */
-(void)ycoreCaptureDidDetectFaceWithRects:(NSArray<NSString *> *)faceRects;
@end

@interface YCOCaptureManager : NSObject

@property (nonatomic,weak) id<YcoreCaptureManagerDelegate> delegate;

@property (nonatomic,copy) YcoreRecordCompletion completion;
/** 摄像头拍摄到的画面光线亮度回调 */
@property (nonatomic,copy) void(^brightnessBlock)(CGFloat brightnessValue);

/** 是否默认开启前置摄像头。默认为NO：即默认开启后置摄像头 */
@property (nonatomic,assign) BOOL isDefaultFront;

-(instancetype)init UNAVAILABLE_ATTRIBUTE;
/**
 创建自采集管理对象
 @param previewView 预览view
 */
-(instancetype)initWithPreviewView:(UIView * _Nullable)previewView;

/** 查询摄像头和麦克风权限 */
-(void)checkAuthorization;

#pragma mark — 视频相关
- (void)setupVideoCapture;
-(void)startCaptureVideo;
-(void)stopCaptureVideo;

#pragma mark — 音频相关
- (void)setupAudioCapture;
-(void)startCaptureAudio;
-(void)stopCaptureAudio;

/** 切换前后摄像头 */
-(void)switchCamera;

/** 当前摄像头位置是否为前置摄像头 */
- (BOOL)isPositionFront;

-(void)stopCapture;

#pragma mark — 人脸检测
- (void)startFaceLocation;
- (void)stopFaceLocation;

@end

NS_ASSUME_NONNULL_END
