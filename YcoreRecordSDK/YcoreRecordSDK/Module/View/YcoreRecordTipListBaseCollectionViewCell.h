//
//  YcoreRecordTipListBaseCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import "YcoreBaseCollectionViewCell.h"
#import "YcoreBaseView.h"

///model
#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

#define YcoreRecordTipListBaseCollectionViewCell_CenterView_Left ([YcoreDeviceUtil isPad] ? 65 : 40)
#define YcoreRecordTipListBaseCollectionViewCell_CenterView_Right ([YcoreDeviceUtil isPad] ? 60 : 35)

@class YcoreRecordTipListBaseCollectionViewCellModel;

@interface YcoreRecordTipListBaseCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,strong) YcoreBaseView *centerView;

- (void)setModel:(YcoreRecordTipListBaseCollectionViewCellModel *)model;

@end

@interface YcoreRecordTipListBaseCollectionViewCellModel : YcoreBaseModel

@property (nonatomic,copy) NSString *Id;

/** cell的复用id */
@property (nonatomic,copy) NSString *cellReuseIdentifier;
/** cell的宽度 */
@property (nonatomic,assign) CGFloat cellWidth;
/** cell的最终高度 */
@property (nonatomic,assign) CGFloat cellHeight;

/** 更新cell的最终高度 */
- (void)updateCellHeight;

- (CGFloat)centerViewWidth;

@end

NS_ASSUME_NONNULL_END
