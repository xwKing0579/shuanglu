//
//  YcoreMessageAlert.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/14.
//

#import "YcoreAlert.h"

/**
 自定义提示框
 使用方法如下：
 [YcoreMessageAlert alert].title(@"提示").message(@"请确认是否要退出双录，退出后视频 将重新录制").confirmAction(@"确认", ^{
     YcoreProgressHUD *hud = [[YcoreProgressHUD alloc] init];
     hud.containerView.textLab.text = @"确定";
     [hud show];
 }).cancelAction(@"取消", ^{
     YcoreProgressHUD *hud = [[YcoreProgressHUD alloc] init];
     hud.containerView.textLab.text = @"cancel";
     [hud show];
 }).showAction();
 */

NS_ASSUME_NONNULL_BEGIN

@class YcoreMessageAlert;
@class YcoreMessageAlertActionModel;
typedef YcoreMessageAlert *_Nonnull(^YcoreMessageAlertString)(NSString *string);
typedef YcoreMessageAlert *_Nonnull(^YcoreMessageAlertAttributeString)(NSAttributedString *string);
typedef YcoreMessageAlert *_Nonnull(^YcoreMessageAlertAlignment)(NSTextAlignment alignment);
typedef YcoreMessageAlert * _Nonnull(^YcoreMessageAlertAction)(NSString * _Nullable actionTitle, void(^_Nullable action)(void));
/**
 自定义提示框点击按钮回调
 @param actionTitle 按钮标题
 @param actionTitleColor   按钮标题颜色
 @param actionBackgroundColor   按钮背景色
 @param actionBorderColor   按钮描边颜色
 @param actionborderRadius 按钮的圆角
 @param dismissAfterClick   点击后是否自动关闭alert
 @param action 按钮事件回调。返回值表示执行事件时是否自动关闭alert
 
 */
typedef YcoreMessageAlert * _Nonnull(^YcoreMessageCustomAlertAction)(NSString * _Nullable actionTitle, UIColor * _Nullable actionTitleColor, UIColor * _Nullable actionBackgroundColor, UIColor * _Nullable actionBorderColor, CGFloat actionborderRadius, BOOL dismissAfterClick, void(^_Nullable action)(void));

@interface YcoreMessageAlert : YcoreAlert

/** 标题 */
@property (nonatomic,copy, readonly) YcoreMessageAlertString title;
/** 标题文字的对齐方式（默认是居中对齐：NSTextAlignmentCenter） */
@property (nonatomic,copy, readonly) YcoreMessageAlertAlignment titleAlignment;
/** 内容 */
@property (nonatomic,copy, readonly) YcoreMessageAlertString message;
@property (nonatomic,copy, readonly) YcoreMessageAlertAttributeString attributeMessage;
/** 内容文字的对齐方式（默认是左对齐：NSTextAlignmentCenter） */
@property (nonatomic,copy, readonly) YcoreMessageAlertAlignment messageAlignment;
/** 确定类型的按钮 */
@property (nonatomic,copy, readonly) YcoreMessageAlertAction confirmAction;
/** 取消类型的按钮 */
@property (nonatomic,copy, readonly) YcoreMessageAlertAction cancelAction;
/** 分享类型的按钮 */
@property (nonatomic,copy, readonly) YcoreMessageAlertAction shareAction;
/** 自定义类型的按钮 */
@property (nonatomic,copy, readonly) YcoreMessageCustomAlertAction customAction;

@property (nonatomic,copy, readonly) void(^showAction)(void);

+ (instancetype)alert;


@end

@interface YcoreMessageAlertActionModel : NSObject

@property (nonatomic,copy) void(^action)(void);
@property (nonatomic,assign) BOOL dismissAfterClick;

@end

NS_ASSUME_NONNULL_END
