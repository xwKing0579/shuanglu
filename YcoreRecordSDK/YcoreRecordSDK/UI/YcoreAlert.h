//
//  YcoreAlert.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/8.
//

#import <UIKit/UIKit.h>
#import <Masonry/Masonry.h>
#import "YcoreRecordSDKDef.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreResourcesBundleUtil.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreAlert : UIView

/** YcoreAlert的父视图。如果不设置此值，YcoreAlert将会在ycore_window上 */
@property (nonatomic,weak) UIView *yc_superView;

/** 展示时间。默认值为2s */
@property (nonatomic,assign) double duration;
/** 背景 */
@property (nonatomic,strong) UIView *backgroundView;

/** 更新子视图布局 */
- (void)setupView;

/** 展示弹框。显示时间为2秒*/
- (void)show;

/**
 展示弹框
 @param duration    展示时间。如果duration > 0，展示成功后，到达时间自动隐藏；如果duration <= 0，则不隐藏。
 */
- (void)showWithDuration:(double)duration;

/**
 显示提示框
 @param superView   指定提示框的父视图。如果为nil，父视图默认为ycore_window。
 */
- (void)showWithSuperView:(UIView *)superView;
- (void)showWithDuration:(double)duration superView:(UIView * _Nullable)superView;

- (void)dismiss;

@end

NS_ASSUME_NONNULL_END
