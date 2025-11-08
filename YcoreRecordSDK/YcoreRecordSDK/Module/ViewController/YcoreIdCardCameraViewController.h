//
//  YcoreIdCardCameraViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/29.
//

#import "YcoreBaseViewController.h"

#import "YcoreIdCardCaemeraLogic.h"

NS_ASSUME_NONNULL_BEGIN

/** 身份证自动捕获相机 */

@interface YcoreIdCardCameraViewController : YcoreBaseViewController

/** 身份证正反面 */
@property (nonatomic,assign) BOOL isFront;

/** 识别并截取到身份证图片后的回调 */
@property (nonatomic,copy) YcoreIdCardCameraSuccess cutIdCardBlock;

@end

NS_ASSUME_NONNULL_END
