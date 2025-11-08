//
//  YcoreIdCardCaemeraLogic.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/29.
//

#import "YcoreBaseLogic.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreIdCardCameraSuccess)(NSString *imageBase64Str);
typedef void(^YcoreIdCardCameraFailure)(YCOBaseError *error);


@interface YcoreIdCardCaemeraLogic : YcoreBaseLogic

/**
 开始检测
 
 @param isFront 身份证正反面。YES：识别身份证正面（国徽）；NO：识别身份证反面（人脸）。
 
 @param success 识别成功回调，返回截取后的身份证图片base64字符串。
 
 @param failure 识别失败回调，返回失败原因。
 
 */
- (void)startDetectWithIsFront:(BOOL)isFront success:(YcoreIdCardCameraSuccess)success failure:(YcoreIdCardCameraFailure)failure;

/** 输入检测视频帧 */
- (void)detectIdCardWithPixelBuffer:(CVPixelBufferRef)pixel;

/** 停止检测 */
- (void)stopDetect;

@end

NS_ASSUME_NONNULL_END
