//
//  YcoreRecordTipDrawingBoardSignCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

/** 画板签字cell */
@interface YcoreRecordTipDrawingBoardSignCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell


@end

@interface YcoreRecordTipDrawingBoardSignCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

///请投保人签名（伊柳茹）：
@property (nonatomic,copy) NSString *title;
/** 签名图片 */
@property (nonatomic,strong) UIImage *signImage;
/** 是否隐藏虚线边框。默认值NO:不隐藏 */
@property (nonatomic,assign) BOOL shouldHiddenDotted;

/** 签字回调 */
@property (nonatomic,copy) void(^toSignBlock)(void);

@end

NS_ASSUME_NONNULL_END
