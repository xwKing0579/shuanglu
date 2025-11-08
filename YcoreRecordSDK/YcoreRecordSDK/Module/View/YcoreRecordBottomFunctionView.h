//
//  YcoreRecordBottomFunctionView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreBaseView.h"

#import "YcoreNetworkStateView.h"

NS_ASSUME_NONNULL_BEGIN

/** 录制界面的底部功能(上一步、下一步等)view */
@interface YcoreRecordBottomFunctionView : YcoreBaseView

/** 摄像头按钮点击回调 */
@property (nonatomic,copy) void(^cameraBlock)(void);
/** 语音播报按钮点击回调 */
@property (nonatomic,copy) void(^voiceBlock)(void);
/** 上一步按钮点击回调 */
@property (nonatomic,copy) void(^backBlock)(void);
/** 下一步按钮点击回调 */
@property (nonatomic,copy) void(^nextBlock)(void);
/** 保存视频按钮点击回调 */
@property (nonatomic,copy) void(^saveBlock)(void);
/** 退出按钮点击回调 */
@property (nonatomic,copy) void(^exitBlock)(void);
/** 开始录制按钮点击回调 */
@property (nonatomic,copy) BOOL(^startBlock)(void);

/** 语音播报按钮状态：YES:已关闭；NO:已开启，默认为NO。 */
@property (nonatomic,assign) BOOL voiceState;

/** 是否展示保存视频按钮。默认为NO：不显示 */
@property (nonatomic,assign) BOOL shouldShowSaveBtn;

- (void)updateVolume:(CGFloat)volume;

- (void)updateDate:(NSString *)date;

/** 隐藏或显示下一步、上一步、保存等操作按钮 */
- (void)hiddenActionBtns:(BOOL)hidden;

- (void)setNeworkState:(YcoreNetPingState)networkState;

@end

NS_ASSUME_NONNULL_END
