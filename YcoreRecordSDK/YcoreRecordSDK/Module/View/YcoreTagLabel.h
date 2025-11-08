//
//  YcoreTagLabel.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

/** 标签样式view */
@interface YcoreTagLabel : YcoreBaseView

/** 标签文字 */
@property (nonatomic,copy) NSString *text;
/** 文字大小 */
@property (nonatomic,strong) UIFont *font;
/** 文字颜色 */
@property (nonatomic,strong) UIColor *textColor;
@property (nonatomic,assign) NSTextAlignment textAlignment;
/** 文字内边距 */
@property (nonatomic,assign) UIEdgeInsets insets;

@property (nonatomic,assign) NSInteger numberOfLines;

@property (nonatomic,strong) UIImageView *bgImageView;

@property (nonatomic,strong) UILabel *lab;

- (void)setupView;
@end

NS_ASSUME_NONNULL_END
