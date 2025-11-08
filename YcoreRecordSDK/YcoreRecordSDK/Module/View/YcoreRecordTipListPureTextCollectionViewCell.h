//
//  YcoreRecordTipListPureTextCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreRecordTipListPureTextCollectionViewCellModel;

/** 纯文本cell */
@interface YcoreRecordTipListPureTextCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@end

@interface YcoreRecordTipListPureTextCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

@property (nonatomic,copy) NSString *text;

/** 文字左侧是否和centerView左侧对齐 */
@property (nonatomic,assign) BOOL isLeftEqualToCenterView;

@end

NS_ASSUME_NONNULL_END
