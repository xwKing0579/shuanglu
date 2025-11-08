//
//  YcoreImagePickerViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/8/12.
//

#import "YcoreBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

/** 图片来源方式 */
typedef NS_ENUM(NSUInteger, YcoreImagePickerSourceType) {
    /** 照相机 */
    YcoreImagePickerSourceTypeCamera,
    /** 相册 */
    YcoreImagePickerSourceTypePhotoLibrary,
};

typedef void(^YcoreImagePickerBlock)(UIImage *_Nullable image, NSError *_Nullable error);

@interface YcoreImagePickerViewController : NSObject

+ (instancetype)sharedInstance;

/**
 初始化方法
 @param viewContoller   负责推出YcoreBaseViewController的视图控制器
 @param sourceType   图片来源
 @param completion   完成结果回调
 */
- (void)imagePickerWithPresentViewController:(UIViewController *)viewContoller
                                          sourceType:(YcoreImagePickerSourceType)sourceType
                                          completion:(YcoreImagePickerBlock)completion;

@end

NS_ASSUME_NONNULL_END
