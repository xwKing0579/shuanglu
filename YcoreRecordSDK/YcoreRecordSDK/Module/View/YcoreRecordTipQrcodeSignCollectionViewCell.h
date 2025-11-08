//
//  YcoreRecordTipQrcodeSignCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

/** 二维码签字cell */
@interface YcoreRecordTipQrcodeSignCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@end

@interface YcoreRecordTipQrcodeSignCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

///投保人签名（伊柳茹）
@property (nonatomic,copy) NSString *title;
@property (nonatomic,strong) UIImage *signImage;
/** 是否隐藏虚线边框。默认值NO:不隐藏 */
@property (nonatomic,assign) BOOL shouldHiddenDotted;

/** 展示二维码回调 */
@property (nonatomic,copy) void(^qrcodeBlock)(void);
/** 获取签字图片回调 */
@property (nonatomic,copy) void(^downloadSignImageBlock)(void);

@end

NS_ASSUME_NONNULL_END
