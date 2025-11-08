//
//  YcoreProgressHUD.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/24.
//

#import "YcoreAlert.h"
#import "YcoreButton.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreProgressBaseContainerView;

/** 弹框样式 */
typedef NS_ENUM(NSUInteger, YcoreProgressHUDMode) {
    /** 加载中样式 */
    YcoreProgressHUDMode_loading,
    /** 成功样式 */
    YcoreProgressHUDMode_Success,
    /** 警告样式 */
    YcoreProgressHUDMode_Warning,
    /** 自定义内容样式 */
    YcoreProgressHUDMode_CustomView,
    /** 仅文字 */
    YcoreProgressHUDMode_Text,
    /** gif */
    YcoreProgressHUDMode_Gif,
};

typedef void(^YcoreProgressHUDBlock)(void);

@interface YcoreProgressHUD : YcoreAlert

/** 样式。默认值为YcoreProgressHUDMode_Text */
@property (nonatomic,assign) YcoreProgressHUDMode mode;
@property (nonatomic,strong) YcoreProgressBaseContainerView *containerView;

+ (void)loadingWithMessage:(NSString *)message;
+ (void)warningWithMessaege:(NSString *)message;
+ (void)successWithMessage:(NSString *)message;
+ (void)gifName:(NSString *)gifName message:(NSString *)message;

+ (void)loadingWithMessage:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock;
+ (void)warningWithMessaege:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock;
+ (void)successWithMessage:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock;

- (void)loadingWithMessage:(NSString *)message;
- (void)warningWithMessaege:(NSString *)message;
- (void)successWithMessage:(NSString *)message;
- (void)gifName:(NSString *)gifName message:(NSString *)message;

- (void)loadingWithMessage:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock;
- (void)warningWithMessaege:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock;
- (void)successWithMessage:(NSString *)message dismissBlock:(nullable YcoreProgressHUDBlock)dismissBlock;

@end

@interface YcoreProgressBaseContainerView : UIView

/** 弹框样式 */
@property (nonatomic,assign) YcoreProgressHUDMode mode;
/** 弹框的最大宽度，默认值为0（即不限制最大宽度）。 */
@property (nonatomic,assign) CGFloat maxWidth;
/** 弹框内边距。上下内边距以textLab的为准 */
@property (nonatomic,assign) UIEdgeInsets insets;
/** textLab和view的间距 */
@property (nonatomic,assign) CGFloat margin;
/** 自定义view */
@property (nonatomic,strong, nullable) UIView *customView;
@property (nonatomic,strong, readonly) UITextView *textLab;
/** 右上角的关闭按钮 */
@property (nonatomic,strong, readonly) YcoreButton *closeBtn;

@property (nonatomic,copy) NSString *gifName;

/** 刷新布局 */
- (void)setupView;

@end

NS_ASSUME_NONNULL_END
