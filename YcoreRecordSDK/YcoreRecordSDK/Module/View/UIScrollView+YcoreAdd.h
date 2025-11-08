//
//  UIScrollView+YcoreAdd.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import <UIKit/UIKit.h>
#import "YcoreDefaultPagesView.h"

NS_ASSUME_NONNULL_BEGIN

@interface UIScrollView (YcoreAdd)

#pragma mark — defaultPagesView
/** 缺省页 */
@property (nonatomic,strong) YcoreDefaultPagesView *defaultPagesView;

/** 展示缺省页 */
- (void)showDefaultPages;
/** 隐藏缺省页 */
- (void)dismissDefaultPages;

#pragma mark — MJRefresh
/** scrollView停止加载或刷新动画 */
- (void)stopRefreshAnimating;

@end

NS_ASSUME_NONNULL_END
