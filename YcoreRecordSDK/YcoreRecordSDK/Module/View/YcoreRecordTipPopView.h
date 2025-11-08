//
//  YcoreRecordTipPopView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreBaseView.h"
#import "YcoreRecordTipListView.h"

///model
#import "YcoreTipModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordTipPopView : YcoreBaseView

/** 展示内容类型 */
@property (nonatomic,assign) YcoreRecordPopContentType type;

@property (nonatomic,copy) NSString *title;
@property (nonatomic,copy) NSString *alertMessage;

@property (nonatomic,strong) NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *dataSource;

/** 倒计时时间。如果 > 0,表示countdown秒后才能展示关闭按钮 */
@property (nonatomic,assign) NSInteger countdown;

@property (nonatomic,copy) void(^closeBlock)(void);

- (void)reload;

@end

@interface YcoreRecordTipPopHeaderView : YcoreBaseView

/** 倒计时时间 */
@property (nonatomic,assign) NSInteger countdown;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,copy) void(^closeBlock)(void);

/** 开始倒计时 */
- (void)startTimer;
/** 停止倒计时 */
- (void)stopTimer;

@end

@interface YcoreRecordTipPopAlertView : YcoreBaseView

@property (nonatomic,copy) NSString *message;

@end

NS_ASSUME_NONNULL_END
