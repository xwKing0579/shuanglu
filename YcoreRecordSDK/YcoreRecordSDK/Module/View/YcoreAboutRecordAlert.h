//
//  YcoreAboutRecordAlert.h
//  YcoreVideoCapture
//
//  Created by glw on 2021/3/9.
//  Copyright © 2021 苟欣. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YcoreBaseView.h"
#import "YCOCommonEnum.h"
#import "YcoreAlert.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreShareAlertAction;
@class YcoreBeforeRecordQuestionTableViewCell;
@class YcoreBeforeRecordQuestionTableViewCellModel;

typedef void(^YcoreBeforeRecordQuestionAlertCompletionBlock)(YcoreRecordSceneType type);

typedef enum : NSUInteger {
    YcoreShareAlertActionStyleValue1,///橙红色描边
    YcoreShareAlertActionStyleValue2,///主题色描边
    YcoreShareAlertActionStyleValue3,///主题色背景
} YcoreShareAlertActionStyle;

@interface YcoreAboutRecordAlert : YcoreAlert

@property (nonatomic,strong) UIView *contentView;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UIButton *closeBtn;
@property (nonatomic,strong) UIView *line;

- (void)setTitle:(NSString *)title;

@end

#pragma mark —---------------------------------------------- RTC分享弹框
@interface YcoreShareAlert : YcoreAboutRecordAlert
- (void)setMessage:(NSString *)message;
- (void)addAction:(YcoreShareAlertAction *)action;

@end

@interface YcoreShareAlertAction : NSObject

@property (nonatomic,assign) YcoreShareAlertActionStyle style;
@property (nonatomic,copy) NSString *title;
@property (nonatomic,assign) UIEdgeInsets insets;
@property (nonatomic,assign) BOOL autoDismiss;///点击后是否自动dismiss提示框
@property (nonatomic,copy) void(^actionBlock)(void);

- (CGFloat)getActionWidth;

@end

#pragma mark —---------------------------------------------- 开始录制前的问题弹框
@interface YcoreQuestionAlert : YcoreAboutRecordAlert

@property (nonatomic,copy) YcoreBeforeRecordQuestionAlertCompletionBlock sureBlock;

- (void)setQuestions:(NSArray<YcoreBeforeRecordQuestionTableViewCellModel *> *)questions;

@end
@interface YcoreBeforeRecordQuestionTableViewCell : UITableViewCell

- (void)setModel:(YcoreBeforeRecordQuestionTableViewCellModel *)model;

@end

@interface YcoreBeforeRecordQuestionTableViewCellModel : NSObject

@property (nonatomic,assign) BOOL selected;
@property (nonatomic,assign) YcoreRecordSceneType type;

- (NSString *)title;

@end

NS_ASSUME_NONNULL_END
