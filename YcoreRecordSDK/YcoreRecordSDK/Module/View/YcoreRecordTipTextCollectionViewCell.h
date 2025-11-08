//
//  YcoreRecordTipTextCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/6.
//

#import "YcoreBaseView.h"
#import "YcoreRecordTipListBaseCollectionViewCell.h"
#import "YCOCommonEnum.h"
#import "YcoreNotificationConfig.h"

NS_ASSUME_NONNULL_BEGIN

/** 话术中文字超链接事件回调 */
typedef void(^YcoreRecordTipTextLinkBlock)(NSString *urlString);

@class YcoreRecordTipTextContainView;
@class YcoreRecordTipTextCollectionViewCellModel;

/** 用于录制时话术内容的展示 */
@interface YcoreRecordTipTextCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell
@end

/** 话术内容 */
@interface YcoreRecordTipTextContainView : YcoreBaseView

/** 话术内容 */
@property (nonatomic,copy) NSAttributedString *tipText;
/** 备注提示内容 */
@property (nonatomic,copy) NSAttributedString *remarkText;
/** 话术文本超链接回调 */
@property (nonatomic,copy) YcoreRecordTipTextLinkBlock linkBlock;

/**
 设置话术的展示内容
 @param tipText 话术文字内容
 @param remarkText  备注
 */
- (void)setTipText:(NSAttributedString *)tipText remarkText:(NSAttributedString *)remarkText;

@end

@interface YcoreRecordTipTextCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

/** YES表示text为speechContent；NO表示text为signSpeechContent */
@property (nonatomic,assign) BOOL isSpeechContent;

/** 话术文本是否已播报 */
@property (nonatomic,assign) BOOL voiceContentPlayed;

/** 是否可播报。如果不可播报，播报按钮都不显示。默认值为NO（不可播报） */
@property (nonatomic,assign) BOOL canPlayVoice;
/** 是否可已勾选。默认值为NO（未勾选） */
@property (nonatomic,assign) BOOL choosed;
/** 是否自动勾选。YES:播报完成后，勾选按钮自动勾选（图标为蓝色)；NO:需手动勾选（图标为红色）。默认值为NO */
@property (nonatomic,assign) BOOL isAutoChoose;
/** 是否正在播报文本内容 */
@property (nonatomic,assign) BOOL isTTS;
/** 话术内容 */
@property (nonatomic,copy) NSAttributedString *tipText;
/** 备注提示内容 */
@property (nonatomic,copy) NSAttributedString *remarkText;
/**
 是否可以改变播报按钮的选中状态。返回如果是YES，表示可以改变选中状态
 @param toValue 播报按钮修改后的选中状态
 */
@property (nonatomic,copy) BOOL(^chouldVoicePlayBlock)(BOOL toValue);
/** 点击语音播报按钮回调 */
@property (nonatomic,copy) void(^voicePlayBlock)(void);
/**
 是否可以改变勾选按钮的选中状态。返回如果是YES，表示可以改变选中状态
 @param toValue 勾选按钮修改后的选中状态
 */
@property (nonatomic,copy) BOOL(^chouldchooseBlock)(BOOL toValue);
/** 点击勾选按钮回调 */
@property (nonatomic,copy) void(^chooseBlock)(void);
/** 话术文本超链接回调 */
@property (nonatomic,copy) YcoreRecordTipTextLinkBlock linkBlock;

/** 已播报的文本高度发生变化时的回调 */
@property (nonatomic,copy) YcoreTTSProgressBlock ttsHeightChangedBlock;


+ (CGFloat)getHeightOfTipText:(NSAttributedString *)tipText cellWidth:(CGFloat)cellWidth;

@end

NS_ASSUME_NONNULL_END
