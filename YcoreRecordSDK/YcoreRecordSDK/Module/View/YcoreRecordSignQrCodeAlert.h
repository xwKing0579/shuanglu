//
//  YcoreRecordSignQrCodeAlert.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreAlert.h"
#import "YcoreButton.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreRecordSignQrCodeView;

/** 签字二维码提示弹框 */
@interface YcoreRecordSignQrCodeAlert : YcoreAlert
@property (nonatomic,strong) UIImage *qrcodeImage;

/** 有效时间。单位是s */
@property (nonatomic,assign) NSTimeInterval expiredInterval;

/** 底部备注信息 */
@property (nonatomic,copy) NSAttributedString *remark;

@end

@interface YcoreRecordSignQrCodeView : UIView

@property (nonatomic,strong) UIImageView *qrcodeImageView;
@property (nonatomic,strong) UILabel *topLab;
@property (nonatomic,strong) UILabel *bottomLab;
@property (nonatomic,strong) YcoreButton *closeBtn;

@property (nonatomic,copy) void(^closeBlock)(void);

@end

NS_ASSUME_NONNULL_END
