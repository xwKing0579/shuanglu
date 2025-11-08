//
//  YcoreTransactionListCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreBaseCollectionViewCell.h"
#import "YcoreBaseTableViewCell.h"
#import "YcoreBaseView.h"

///model
#import "YcoreTransactionListCellModel.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreTransactionListBtnItemActionBlock)(YcoreTransactionListBtnItemActionType type);

@class YcoreTransactionDetailLabel;

/** 保单列表cell*/
@interface YcoreTransactionListCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,strong) YcoreTransactionListCellModel *model;

@property (nonatomic,copy) YcoreTransactionListBtnItemActionBlock block;

@end

/** 保险名称cell */
@interface YcoreTransactionMainRiskNameTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,strong) YcoreTransactionListRiskNameCellModel *model;

@end

/** 保险详情cell */
@interface YcoreTransactionDetailInfoTableViewCell : YcoreBaseTableViewCell
@property (nonatomic,strong) YcoreTransactionListCellModel *model;
@end

/** 保单的底部状态标签和按钮cell */
@interface YcoreTransactionTagAndButtonTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,strong) YcoreTransactionListCellModel *model;

@property (nonatomic,copy) YcoreTransactionListBtnItemActionBlock block;

@end

/** 上传进度 */
@interface YcoreTransactionUploadProgressTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,assign) float progress;

@end

@interface ycoreTransactionTagItemCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,strong) YcoreTransactionListTagItemCellModel *model;

@end

@interface YcoreTransactionButtonItemCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,strong) YcoreTransactionListBtnItemCellModel *model;

@end



NS_ASSUME_NONNULL_END
