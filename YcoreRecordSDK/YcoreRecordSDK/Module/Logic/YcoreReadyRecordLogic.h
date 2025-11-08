//
//  YcoreReadyRecordLogic.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/4/22.
//

#import "YcoreBaseLogic.h"

///view
#import "YcoreProgressHUD.h"

///model
#import "YcoreReadyRecordFunctionCheckTableViewCell.h"


NS_ASSUME_NONNULL_BEGIN

@interface YcoreReadyRecordLogic : YcoreBaseLogic

#pragma mark —---------------------------------------------- 环境检测
@property (nonatomic,strong, readonly) NSArray<YcoreReadyRecordFunctionCheckResultModel *> *checkResult;

@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock checkProgressUpdatedBlock;

@property (nonatomic,copy) void(^showLoadingHudBlock)(NSString *text, YcoreReadyRecordFunctionCheckType type);
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock hiddenHudBlock;

/** 判断当前电量是否满足要求 */
- (BOOL)isOKOfCurrentBatteryLevel;

/** 判断当前检测的是否全部合格 */
- (BOOL)isOKOfFunctionCheck;

- (void)startFunctionCheck;
- (void)stopFunctionCheck;

/** 跳转系统的权限设置 */
- (void)gotoAuthorSetting;

#pragma mark —---------------------------------------------- 远程双录、地理位置权限校验
@property (nonatomic,copy, nullable) NSString *city;
@property (nonatomic,assign) BOOL isRTC;
@property (nonatomic,assign, readonly) BOOL isCheck;///是否已经完成检测
@property (nonatomic,assign, readonly) BOOL policyRtc;///投保人是否具有远程录制功能
@property (nonatomic,assign, readonly) BOOL insureRtc;///被保人是否具有远程录制功能

/** 定位 */
- (void)getLocationWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

/** 权限校验 */
- (void)checkPrepareInfoOfRecordWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

#pragma mark —---------------------------------------------- other
/** 创建房间号 */
- (NSString *)createtRoomId;


@end

NS_ASSUME_NONNULL_END
