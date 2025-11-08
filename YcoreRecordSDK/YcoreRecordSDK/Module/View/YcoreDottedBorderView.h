//
//  YcoreDottedBorderView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

/** 虚线边框view */
@interface YcoreDottedBorderView : YcoreBaseView

/** 每个虚线的长度。默认值：2 */
@property (nonatomic,assign) CGFloat dottedWidth;
/** 虚线之间的间隔。默认值：2 */
@property (nonatomic,assign) CGFloat dottedMargin;
/** 虚线颜色。默认值：#A3A3A3 */
@property (nonatomic,strong) UIColor *dottedColor;

@end

NS_ASSUME_NONNULL_END
