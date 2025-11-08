//
//  YcoreSettingLogic.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/25.
//

#import "YcoreBaseLogic.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreSettingLogic : YcoreBaseLogic

@property (nonatomic,strong, readonly) NSArray *dataSource;
/** 语音播报结束回调 */
@property (nonatomic,copy) YcoreRecordCompletion ttsFinishedBlock;

/** 选择语音角色回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock chooseVoiceRoleBlock;
/** 选择语音播报速度回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock chooseVoiceSpeedBlock;

/** 选择语音角色 */
- (void)chooseTTSVoice;

/** 选择语音速度 */
- (void)chooseTTSSpeed;

/** 试听 */
- (void)tryTTSWithCompletion:(YcoreRecordCompletion)completion;

/** 停止播报 */
- (void)stopTTS;

/** 退出登录 */
- (void)logout;

/** 刷新数据 */
- (void)refreshWithCompletion:(YcoreRecordCompletion)completion;

@end

NS_ASSUME_NONNULL_END
