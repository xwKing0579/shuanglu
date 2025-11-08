//
//  YcoreRecordTipsMenuView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreBaseView.h"
#import "YcoreBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

typedef void(^YcoreRecordTipsMenuDidSelectBlock)(NSInteger index);

@class YcoreRecordTipMenuItemCollectionViewCell;

/** 录制页面话术的主菜单 */
@interface YcoreRecordTipsMenuView : YcoreBaseView

/** 话术标题 */
@property (nonatomic,strong) NSArray<NSString *> *titles;

/** 选中标题的索引。默认是0 */
@property (nonatomic,assign) NSInteger currentIndex;

/** 选中回调 */
@property (nonatomic,copy) YcoreRecordTipsMenuDidSelectBlock selectBlock;

- (void)reload;

@end

@interface YcoreRecordTipMenuItemCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,copy) NSString *title;
@property (nonatomic,assign) BOOL yc_selected;

/** cell的高度 */
+ (CGFloat)itemHeight;

/** btn中图片的size */
+ (CGSize)imageSize;

/** btn中图片和文字的间距 */
+ (CGFloat)imageAndTextMargin;

/** btn中文字字体 */
+ (UIFont *)textFont;

@end

NS_ASSUME_NONNULL_END
