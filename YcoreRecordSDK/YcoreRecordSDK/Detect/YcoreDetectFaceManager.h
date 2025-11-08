//
//  YcoreDetectFaceManager.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/12/7.
//

#import <Foundation/Foundation.h>
#import <AVFoundation/AVFoundation.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreFaceRectsBlock)(NSArray<NSString *> * _Nullable faceRects);
typedef void(^YcoreFaceCaptureBlock)(UIImage *faceImage);


/** 人脸检测工具 */
@interface YcoreDetectFaceManager : NSObject

/**
 远端两次识别的最小时间间隔
 默认是0
 */
@property (nonatomic,assign) NSTimeInterval detectInterval;
@property (nonatomic,assign) CGSize preViewSize;

@property (nonatomic,copy) YcoreFaceRectsBlock faceRectsBlock;///人脸数量检测结果回调
@property (nonatomic,copy) YcoreFaceCaptureBlock faceCaptureBlock;///人脸捕捉结果回调

#pragma mark — 连续检测
/** 开始人间检测 */
- (void)startDetect;

/** 停止人脸检测 */
- (void)stopDetect;

- (void)setPixelBufferAvailable:(BOOL)bufferAvailable;

/** 检测视频帧的人脸数量 */
- (void)detectFaceNumWithPixelBuffer:(CVPixelBufferRef)pixel;

#pragma mark — 单次检测
/**
 单次检测某一帧的人脸
 @param pixelBuffer 图片帧
 @param completion  结果回调；result：是否识别成功；faceRects：识别成功时的人脸集合
 */
- (void)beginDetectFaceNumWithPixelBuffer:(CVPixelBufferRef)pixelBuffer completion:(void(^)(BOOL result, NSArray *faceRects))completion;

@end

NS_ASSUME_NONNULL_END

