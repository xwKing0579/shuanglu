//
//  YcoreRecordSDK.h
//  YcoreCapture
//
//  Created by glw on 2020/7/23.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "YCOBaseError.h"
#import "YCOCommonEnum.h"

#import "YcoreRTCUserManager.h"
#import "YcoreSnapshotManager.h"
#import "YcoreASRManager.h"
#import "YcoreOCRManager.h"

///view
#import "YcoreVideoPreviewLayerView.h"

///model
#import "YcoreNetworkQualityModel.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreRTCRemoteUserVideoAvailableBlock)(NSString *uesrId, BOOL available, UIView *view);

typedef void(^YcoreNetworkQualityBlock)(YcoreNetworkQualityModel *localNetworkQuality, NSArray<YcoreNetworkQualityModel *> * _Nullable remoteNetworkQuality);

/** PS:退出录制时，一定要调用-cancelRcord；或者-finishRecordWithCompletion；方法释放采集和屏幕录制的资源 */

@interface YCORecordSDK : NSObject

@property (nonatomic,assign, readonly) BOOL isRecording;
@property (nonatomic,assign, readonly) NSInteger duration;///录制时长
@property (nonatomic,strong, readonly) YcoreVideoPreviewLayerView *localPreviewView;

///一下为远程录制获取RTC签名信息必传属性
@property (nonatomic,copy) NSString *userId;///用户id
@property (nonatomic,copy) NSString *roomId;///通话房间号
@property (nonatomic,copy) NSString *sdkAppId;///应用标识
@property (nonatomic,copy) NSString *userSig;///用户签名

-(instancetype)init UNAVAILABLE_ATTRIBUTE;

/**
 初始化录制sdk
 
 @param isRTC       录制模式。true:远程录制;NO:本地录制。
 */
-(instancetype)initWithIsRTC:(BOOL)isRTC;

/**
 定位信息更新回调
 
 @note 当成功获取本地或远端用户的定位信息后，会执行此回调;参数为定位信息的json字符串
 
 @param completion 更新回调
 */
-(void)setLocationUpdateWithCompletion:(YcoreRecordStringBlock)completion;


/**
 获取当前用户定位信息
 
 @param compleiton  结果回调
 */
-(void)getLocationWithCompletion:(YcoreRecordCompletion)compleiton;
/** 读取业务员的定位地址 */
- (NSString *)getAgentLocationAddress;
/** 读取投保人的定位地址 */
- (NSString *)getPolicyholderLocationAddress;

/**
 设置录屏视频输出路径
 
 @param replayScreenVideoPath   录屏视频保存地址
 @param keyFrame   录制视频的关键帧
 @param rate   录制视频的码率系数
 */
-(void)setReplayScreenVideoPath:(NSString *)replayScreenVideoPath keyFrame:(NSInteger)keyFrame rate:(CGFloat)rate;

/** 准备录制
 *主要是申请一些采集，录屏的授权
 */
-(void)prepareRecordWithRecordDurationDidChanged:(YcoreRecordStringBlock)durationBlock completion:(YcoreRecordCompletion)completion;
/** 开启录制 */
- (void)startRecord;

/** 取消录制*/
-(void)cancelRcord;

/** 结束录制 */
-(void)finishRecordWithCompletion:(void (^)(YCOBaseError * _Nullable error))completion;

/** 采集分贝更新回调 */
- (void)volumeUpdateBlock:(void(^)(double volume))block;

/** 切换摄像头 */
-(void)switchCamera;
/** 当前摄像头位置是否为前置摄像头 */
- (BOOL)isPositionFront;

#pragma mark — RTC
/** 用户执行进入房间方法的回调。主要为了优化UI */
- (void)startEnterRoomBlock:(YcoreRecordNoReturnNoParamBlock)block;
/** 远端用户进入房间回调 */
- (void)remoteUserEnterRoomBlock:(YcoreRecordStringBlock)block;
/** 远端用户离开房间回调 */
-(void)remoteUserLeaveRoomBlock:(YcoreRecordStringBlock)block;
- (void)remoteUserVideoAvailable:(YcoreRTCRemoteUserVideoAvailableBlock)block;

#pragma mark — 人脸检测

/** 开始人脸数量检测 */
- (void)startFaceNumDetect;
/** 停止人脸数量检测 */
- (void)stopFaceNumDetect;
/** 人脸检测结果回调 */
- (void)faceNumResultBlock:(YcoreRTCUpdateFaceNumResultBlock)block;

#pragma mark — TTS(语音合成)
- (void)startTTSWithText:(NSString *)text;
- (void)pauseTTS;
- (void)resumeTTS;
- (void)stopTTS;
- (void)setTTSProgressBlock:(YcoreTTSProgressBlock)progressBlock;
- (void)setTTSFinishedBlock:(void(^)(YCOBaseError *))finishedBlock;
- (YcoreTTSStatus)ttsStatus;

#pragma mark — ASR(语音识别)
/**
 开启语音识别
 @param keywords    语音识别的关键字
 @param roleType 识别端的身份类型
 @param completion  结果回调
 */
- (void)startASRWithKeywords:(NSArray<NSString *> *)keywords
                    roleType:(YcoreRTCIdentityType)roleType
                  completion:(YcoreASRBlock)completion;
/** 关闭语音识别 */
- (void)stopASR;

- (BOOL)isASR;

#pragma mark — OCR(文字识别)
/**
 开启文字识别
 @param roleType 识别端的身份类型
 @param completion  结果回调
 */
- (void)startOCRWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreOCRBlock)completion;
/** 关闭识别 */
- (void)stopOCR;

- (BOOL)isOCR;

#pragma mark — Idcard Recognize(身份证识别)
/**
 开启身份证识别
 @param roleType 识别端的身份类型
 @param completion  结果回调
 */
- (void)startIdcardRecognizeWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreIdCardRecognizeBlock)completion;
/** 关闭识别 */
- (void)stopIdcardRecognize;

- (BOOL)isIdcardRecognize;

#pragma mark — QRCode Recognize(二维码识别)
/**
 开启身份证识别
 @param roleType 识别端的身份类型
 @param completion  结果回调
 */
- (void)startQRCodeRecognizeWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreOCRBlock)completion;
/** 关闭识别 */
- (void)stopQRCodeRecognize;

- (BOOL)isQRCodeRecognize;

#pragma mark — 截图
/**
 截取某一端的预览图片
 @param roleType 指定端的类型
 @param completion  结果回调
 */
- (void)snapshotWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreSnapshotBlock)completion;

/**
 截取某一端包含人脸的预览图片
 @param roleType 指定端的类型
 @param completion  结果回调
 */
- (void)snapshotFaceWithRoleType:(YcoreRTCIdentityType)roleType completion:(YcoreSnapshotBlock)completion;
/** 停止人脸截图 */
- (void)stopSnapshotFace;

#pragma mark — 网络状况
- (void)setNeworkQualityUpdateBlock:(YcoreNetworkQualityBlock)block;

#pragma mark — 开启音视频采集数据异常检测
- (void)openAudioCaptureCheck;

@end

NS_ASSUME_NONNULL_END
