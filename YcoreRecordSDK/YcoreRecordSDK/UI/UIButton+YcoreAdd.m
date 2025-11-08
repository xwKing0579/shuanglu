//
//  UIButton+YcoreAdd.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "UIButton+YcoreAdd.h"
#import <objc/runtime.h>
#import <Masonry/Masonry.h>

const char *Ycore_UIButton_Enable_MaskView_Key = "Ycore_UIButton_Enable_MaskView_Key";

@implementation UIButton (YcoreAdd)

@dynamic yc_enable;
- (void)setYc_enable:(BOOL)yc_enable {
    self.enabled = yc_enable;
    self.enableMaskView.hidden = yc_enable;
}

- (BOOL)yc_enable {
    return self.enabled;
}

- (UIView *)enableMaskView {
    UIView *enbleMaskView = objc_getAssociatedObject(self, Ycore_UIButton_Enable_MaskView_Key);
    if (!enbleMaskView) {
        enbleMaskView = [[UIView alloc] init];
        enbleMaskView.hidden = YES;
        enbleMaskView.backgroundColor = [UIColor whiteColor];
        enbleMaskView.alpha = 0.5;
        [self addSubview:enbleMaskView];
        [self bringSubviewToFront:enbleMaskView];
        objc_setAssociatedObject(self, Ycore_UIButton_Enable_MaskView_Key, enbleMaskView, OBJC_ASSOCIATION_RETAIN);
        
        [enbleMaskView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return objc_getAssociatedObject(self, Ycore_UIButton_Enable_MaskView_Key);
}

- (void)setEnableMaskView:(UIView *)enableMaskView {
    objc_setAssociatedObject(self, Ycore_UIButton_Enable_MaskView_Key, enableMaskView, OBJC_ASSOCIATION_RETAIN);
}

@end
