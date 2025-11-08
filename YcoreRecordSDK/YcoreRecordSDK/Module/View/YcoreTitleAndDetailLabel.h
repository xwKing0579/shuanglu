//
//  YcoreTitleAndDetailLabel.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/2.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTitleAndDetailLabel : YcoreBaseView

///标题
@property (nonatomic,strong, readonly) UILabel *titleLab;

///详情
@property (nonatomic,strong, readonly) UILabel *detailLab;

/** titleLab的宽度。默认值：100 */
@property (nonatomic,assign) CGFloat titleWidth;

/** titleLab和detailLab的水平间距。默认值：15 */
@property (nonatomic,assign) CGFloat margin;

@end

NS_ASSUME_NONNULL_END
