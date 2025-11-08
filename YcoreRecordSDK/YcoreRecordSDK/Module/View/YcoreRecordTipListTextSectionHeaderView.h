//
//  YcoreRecordTipListTextSectionHeaderView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListBaseSectionHeaderView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordTipListTextSectionHeaderView : YcoreRecordTipListBaseSectionHeaderView

@property (nonatomic,strong) UIView *line;
@property (nonatomic,strong) UILabel *titleLab;

@end

@interface YcoreRecordTipListTextSectionHeaderViewModel : YcoreRecordTipListBaseSectionHeaderViewModel

@property (nonatomic,copy) NSString *text;
@property (nonatomic,strong) UIFont *textFont;
@property (nonatomic,strong) UIColor *textColor;

@property (nonatomic,copy) NSString *tagText;
@property (nonatomic,strong) UIFont *tagTextFont;
@property (nonatomic,strong) UIColor *tagTextColor;

@property (nonatomic,copy, readonly) NSAttributedString *title;
@property (nonatomic,assign ,readonly) CGFloat textHeight;

/** 需要headerView的布局去计算并实现此方法。 */
- (CGFloat)textWidth;

@end

/** 风险提示语抄录 */
@interface YcoreRecordTipListMarkedWordCopySectionHeaderView : YcoreRecordTipListTextSectionHeaderView

@end

@interface YcoreRecordTipListMarkedWordCopySectionHeaderViewModel : YcoreRecordTipListTextSectionHeaderViewModel

@property (nonatomic,copy) void(^qrcodeBlock)(void);
@property (nonatomic,copy) void(^downloadBlock)(void);

@end

NS_ASSUME_NONNULL_END
