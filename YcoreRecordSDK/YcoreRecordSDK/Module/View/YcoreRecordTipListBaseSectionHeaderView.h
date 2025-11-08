//
//  YcoreRecordTipListBaseSectionHeaderView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import <UIKit/UIKit.h>

#import "YcoreBaseModel.h"
#import <Masonry/Masonry.h>
#import "UIView+YcoreAdd.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"

///view
#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreRecordTipListBaseSectionHeaderViewModel;

@interface YcoreRecordTipListBaseSectionHeaderView : UICollectionReusableView

- (void)setModel:(YcoreRecordTipListBaseSectionHeaderViewModel *)model;

@end

@interface YcoreRecordTipListBaseSectionHeaderViewModel : YcoreBaseModel

@property (nonatomic,copy) NSString *Id;

/** sectionHeaderView的复用id */
@property (nonatomic,copy) NSString *reuseIdentifier;
/** section的cell数据模型 */
@property (nonatomic,strong) NSArray<YcoreRecordTipListBaseCollectionViewCellModel *> *cellModels;
/** sectionHeaderView的宽度 */
@property (nonatomic,assign) CGFloat width;
/** sectionHeaderView的高度 */
@property (nonatomic,assign) CGFloat height;

- (void)updateHeaderHeight;

@end

NS_ASSUME_NONNULL_END
