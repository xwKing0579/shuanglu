//
//  YcorePresentationLabel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcorePresentationLabel : YcoreBaseView

@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *detailLab;

/** titlelab的宽度。默认值为70 */
@property (nonatomic,assign) CGFloat titleWidth;

@end

NS_ASSUME_NONNULL_END
