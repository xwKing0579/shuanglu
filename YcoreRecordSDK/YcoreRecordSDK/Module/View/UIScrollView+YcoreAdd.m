//
//  UIScrollView+YcoreAdd.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "UIScrollView+YcoreAdd.h"
#import <Masonry/Masonry.h>
#import <objc/runtime.h>
#import <MJRefresh/MJRefresh.h>

@implementation UIScrollView (YcoreAdd)

#pragma mark — defaultPagesView
const char * Ycore_Default_Pages_View_Key = "Ycore_Default_Pages_View_Key";
- (void)showDefaultPages {
    self.defaultPagesView.hidden = NO;
}

- (void)dismissDefaultPages {
    self.defaultPagesView.hidden = YES;
}

- (YcoreDefaultPagesView *)defaultPagesView {
    YcoreDefaultPagesView *defaultPagesView = objc_getAssociatedObject(self, Ycore_Default_Pages_View_Key);
    if (!defaultPagesView) {
        defaultPagesView = [[YcoreDefaultPagesView alloc] init];
        defaultPagesView.hidden = YES;
        defaultPagesView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_default_page"];
        [self addSubview:defaultPagesView];
        [defaultPagesView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.and.width.and.height.equalTo(self);
        }];
        objc_setAssociatedObject(self, Ycore_Default_Pages_View_Key, defaultPagesView, OBJC_ASSOCIATION_RETAIN);
    }
    return objc_getAssociatedObject(self, Ycore_Default_Pages_View_Key);
}

- (void)setDefaultPagesView:(YcoreDefaultPagesView *)defaultPagesView {
    objc_setAssociatedObject(self, Ycore_Default_Pages_View_Key, defaultPagesView, OBJC_ASSOCIATION_RETAIN);
}

#pragma mark — MJRefresh
/** scrollView停止加载或刷新动画 */
- (void)stopRefreshAnimating {
    if (self.mj_header) {
        [self.mj_header endRefreshing];
    }
    if (self.mj_footer) {
        [self.mj_footer endRefreshing];
    }
}

@end
