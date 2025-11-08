//
//  YcoreRecordTipsViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreBaseViewController.h"
#import "YcoreRecordTipsMenuView.h"
#import "YcoreRecordTipPopView.h"

NS_ASSUME_NONNULL_BEGIN

/** 负责录制时的话术展示功能 */
@interface YcoreRecordTipsViewController : YcoreBaseViewController

@property (nonatomic,assign) NSInteger currentIndex;

@property (nonatomic,copy) YcoreRecordTipsMenuDidSelectBlock selectBlock;
@property (nonatomic,copy) void(^popCloseBlock)(void);
/** 重录回调 */
@property (nonatomic,copy) void(^rerecordBlock)(NSInteger tipIndex, NSInteger subTipIndex);

/** 刷新话术节点 */
- (void)reloadMenuWithTitles:(NSArray *)titles;

/**
 刷新话术展示内容（即tipView）
 @param dataSource  数据参数
 @param userInteractionEnabled  是否允许点击交互
 @param voiceContentPlayed  话术文本是否已播报
 */
- (void)reloadTipListViewWithDataSource:(NSArray *)dataSource
                 userInteractionEnabled:(BOOL)userInteractionEnabled voiceContentPlayed:(BOOL)voiceContentPlayed;

/**
 刷新弹出内容（即popView）
 @param dataSource  数据参数
 @param title   popView的标题
 @param alertMessage    提示内容
 @param countDown 倒计时时间
 @param contentType 显示内容类型
 */
- (void)reloadTipPopViewWithDataSource:(NSArray *)dataSource
                                 title:(NSString *)title
                          alertMessage:(NSString *)alertMessage
                             countDown:(NSInteger)countDown
                           contentType:(YcoreRecordPopContentType)contentType;
/**
 关闭popView
 */
- (void)closeTipPopView;

/**
 展示签字或风险提示语抄录维码
 @param qrcodeImage 二维码图片
 @param remark   展示界面中底部关于二维码的备注信息
 @param expiredInterval 失效倒计时时间
 */
- (void)showQrcodeWithImage:(UIImage *)qrcodeImage
                     remark:(NSAttributedString *)remark
            expiredInterval:(double)expiredInterval;

/**
 刷新并显示预检页面
 */
- (void)showPreCheckViewWithDataSource:(NSArray *)dataSource;
/** 隐藏预检页面 */
- (void)hiddenPreCheckView;

@end

NS_ASSUME_NONNULL_END
