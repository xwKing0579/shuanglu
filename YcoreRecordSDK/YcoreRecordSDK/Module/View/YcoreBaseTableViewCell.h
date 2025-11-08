//
//  YcoreBaseTableViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import <UIKit/UIKit.h>
#import <Masonry/Masonry.h>
#import "UIView+YcoreAdd.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreBaseTableViewCell : UITableViewCell

/** 自定义的分割线。默认隐藏 */
@property (nonatomic,strong, readonly) UIView *divLine;
/** 分割线高度。默认为1 */
@property (nonatomic,assign) CGFloat divHeight;
/** 分割线内部边距。默认为(0, 0, 0, 0) */
@property (nonatomic,assign) UIEdgeInsets divInsets;

@end

NS_ASSUME_NONNULL_END
