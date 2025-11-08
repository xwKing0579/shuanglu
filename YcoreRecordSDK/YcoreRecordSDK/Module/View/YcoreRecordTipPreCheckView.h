//
//  YcoreRecordTipPreCheckView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/7.
//

#import "YcoreBaseView.h"
#import "YcoreBaseTableViewCell.h"
#import "YcoreBaseTableViewHeaderFooterView.h"

///model
#import "YcoreTipRecordInfoModel.h"

NS_ASSUME_NONNULL_BEGIN

/** 重录回调 */
typedef void(^YcoreRecordTipPreViewRerecordBlock)(NSInteger section, NSInteger row);

@class YcorePercentScoreProgressView;
@class YcoreRecordTipPreCheckHeaderView;
@class YcoreRecordTipPreCheckTableViewCell;
@class YcoreRecordTipPreCheckSectionHeaderView;
@class YcoreRecordTipprecheckItemScoreAndStateView;

/** 预检页面 */
@interface YcoreRecordTipPreCheckView : YcoreBaseView

@property (nonatomic,strong) NSArray<NSArray *> *dataSource;
@property (nonatomic,copy) YcoreRecordTipPreViewRerecordBlock rerecordBlock;

- (void)reload;

@end

@interface YcoreRecordTipPreCheckHeaderView : YcoreBaseView

- (void)updateScore:(CGFloat)score;

@end

@interface YcoreRecordTipPreCheckSectionHeaderView : YcoreBaseTableViewHeaderFooterView

@property (nonatomic,assign) BOOL hiddenTopLine;
@property (nonatomic,assign) BOOL hiddenBottomLine;
@property (nonatomic,copy) NSString *title;

@end

@interface YcoreRecordTipPreCheckTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,assign) BOOL hiddenLine;
@property (nonatomic,assign) CGFloat bottomOffset;
@property (nonatomic,copy) void(^rerecordBlock)(void);

- (void)setModel:(YcoreTipRecordInfoModel *)model;

@end

/** 环形分数view */
@interface YcorePercentScoreProgressView : YcoreBaseView

/** 取值范围0-1 */
@property (nonatomic,assign) CGFloat progress;

/** 文字背景和圆弧边框的颜色 */
@property (nonatomic,strong) UIColor *themeColor;

@end

/** 每个节点的分数和识别结果状态view */
@interface YcoreRecordTipprecheckItemScoreAndStateView : YcoreBaseView

/**
 更新评分
 @param score 分值。
 @param shouldHidden    是否隐藏scoreLab。YES:隐藏。
 */
- (void)updateScore:(CGFloat)score shouldHidden:(BOOL)shouldHidden;

/**
 更新检测结果
 @param items 预检页面检查项。
 */
- (void)updatePreCheckItems:(NSArray<YcoreTipRecordPreCheckItemModel *> *)items;

- (void)reload;

@end

NS_ASSUME_NONNULL_END
