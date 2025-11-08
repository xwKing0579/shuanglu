//
//  YcoreRecordTipPDFCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

/** PDF预览cell */
@interface YcoreRecordTipPDFCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@end

@interface YcoreRecordTipPDFCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

@property (nonatomic,copy) NSString *filePath;

@property (nonatomic,copy) NSString *webUrl;
/** 刷新功能是否可用。默认为NO：不可用*/
@property (nonatomic,assign) BOOL refreshable;
/** 播报功能是否可用。默认为NO：不可用 */
@property (nonatomic,assign) BOOL playable;
/** 是否正在播报 */
@property (nonatomic,assign) BOOL isTTS;

/** 刷新按钮点击回调 */
@property (nonatomic,copy) void(^refreshBlock)(void);
/** 播报按钮点击回调 */
@property (nonatomic,copy) void(^playBlock)(void);
/** 浏览完成回调（pdf滑到底部就视为浏览完成） */
@property (nonatomic,copy) void(^browsedBlock)(BOOL isScrollBottom);
/** 翻页回调 */
@property (nonatomic,copy) void(^pageNoChangeBlock)(NSInteger currentPageNo);

@end

NS_ASSUME_NONNULL_END
