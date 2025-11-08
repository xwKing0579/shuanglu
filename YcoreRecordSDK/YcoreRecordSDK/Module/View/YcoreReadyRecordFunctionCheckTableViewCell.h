//
//  YcoreReadyRecordFunctionCheckStartTableViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/4/22.
//

#import "YcoreBaseTableViewCell.h"

#import "YCOBaseError.h"
#import "YCOCommonEnum.h"


@class YcoreReadyRecordFunctionCheckResultModel;

typedef NS_ENUM(NSUInteger, YcoreReadyRecordFunctionCheckType) {
    /** 为开始检测 */
    YcoreReadyRecordFunctionCheckType_nil = 0,
    /** 检测网络是否可用 */
    YcoreReadyRecordFunctionCheckType_Network,
    /** 检测摄像头 */
    YcoreReadyRecordFunctionCheckType_video,
    /** 检测麦克风 */
    YcoreReadyRecordFunctionCheckType_audio,
    /** 检测TTS */
    YcoreReadyRecordFunctionCheckType_tts,
    /** 检测ASR */
    YcoreReadyRecordFunctionCheckType_asr,
    /** 检测光线亮度 */
    YcoreReadyRecordFunctionCheckType_brightness,
};

typedef NS_ENUM(NSUInteger, YcoreReadyRecordFunctionCheckState) {
    /** 未检测 */
    YcoreReadyRecordFunctionCheckState_Idle,
    /** 检测中 */
    YcoreReadyRecordFunctionCheckState_doing,
    /** 检测合格 */
    YcoreReadyRecordFunctionCheckState_pass,
    /** 检测不合格 */
    YcoreReadyRecordFunctionCheckState_fail,
};

NS_ASSUME_NONNULL_BEGIN

@interface YcoreReadyRecordFunctionCheckTableViewCell : YcoreBaseTableViewCell

///开始检测回调
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock startBlock;

///跳过检测回调
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock skipBlock;

///查看错误回调
@property (nonatomic,copy) void(^seeErrorBlock)(YcoreReadyRecordFunctionCheckResultModel *model);

/**
 加载检测结果UI
 @param checkResult 检测结果
 */
- (void)reloadWithCheckResult:(NSArray<YcoreReadyRecordFunctionCheckResultModel *> *)checkResult;

@end

@interface YcoreReadyRecordFunctionCheckResultListCollectionViewCell : UICollectionViewCell

@property (nonatomic,strong) YcoreReadyRecordFunctionCheckResultModel *model;

///查看错误回调
@property (nonatomic,copy) void(^seeErrorBlock)(YcoreReadyRecordFunctionCheckResultModel *model);

@end

@interface YcoreReadyRecordFunctionCheckResultModel : NSObject

@property (nonatomic,copy) NSString *title;

@property (nonatomic,assign) YcoreReadyRecordFunctionCheckType type;

@property (nonatomic,assign) YcoreReadyRecordFunctionCheckState state;

/** 检测不合格的错误 */
@property (nonatomic,strong, nullable) YCOBaseError *error;

@end

NS_ASSUME_NONNULL_END
