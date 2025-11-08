//
//  YcoreRecordTipListRejectCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/13.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

/** 驳回cell样式 */
typedef NS_ENUM(NSUInteger, YcoreRecordTipListRejectCollectionViewCellType) {
    /** 驳回原因样式 */
    YcoreRecordTipListRejectCollectionViewCellTypeSeason = 0,
    /** 整改意见样式 */
    YcoreRecordTipListRejectCollectionViewCellTypeSuggestion,
};

@interface YcoreRecordTipListRejectCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@end

@interface YcoreRecordTipListRejectCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

@property (nonatomic,assign) YcoreRecordTipListRejectCollectionViewCellType type;
@property (nonatomic,copy) NSString *text;

@end

NS_ASSUME_NONNULL_END
