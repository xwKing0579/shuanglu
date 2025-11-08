//
//  YcoreRTCUserManager.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/10/16.
//  Copyright © 2020 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <CoreLocation/CoreLocation.h>
#import "YcoreVideoPreviewView.h"
#import "YCOVideoFrame.h"
#import "YCOCommonEnum.h"


///tool
#import "YcoreDetectFaceManager.h"

NS_ASSUME_NONNULL_BEGIN

/** 远端录制时，各端userId的前缀 */
static NSString * const Ycore_RTC_Identity_Policyholder = @"policyholder";
static NSString * const Ycore_RTC_Identity_Insured = @"insured";
static NSString * const Ycore_RTC_Identity_Agent = @"salesman";

typedef BOOL(^YcoreRTCUserPreviewShouldTapBlock)(NSString *userId);
typedef void(^YcoreRTCUserPreviewTapBlock)(NSString *userId);
typedef void(^YcoreRTCUpdateFaceNumResultBlock)(NSInteger localFaceNumber, NSInteger rtcLocalFaceNumber, NSInteger rtcDistalFaceNumber);

@interface YcoreRTCUserModel : NSObject
@property (nonatomic,assign) YcoreRTCIdentityType clientType;///端的类型，每个端的类型是唯一的
@property (nonatomic,assign) YcoreRTCIdentityType roleType;///包含的角色类型。多个角色可能在一端
@property (nonatomic,strong) YcoreVideoPreviewView *preview;///预览
@property (nonatomic,copy) NSString *userId;///用户id
@property (nonatomic,assign) BOOL isRemote;///YES:远端预览；NO:本地预览。默认值为NO
@property (nonatomic,assign) BOOL available;///视频是否可用，默认值为NO
@property (nonatomic,assign) BOOL isRecord;///是否开始录制，默认值为NO
@property (nonatomic,assign) BOOL isEnterRoom;///是否进入房间，默认值为NO

@property (nonatomic,strong, readonly) YcoreDetectFaceManager *faceManager;///人脸检测工具
@property (nonatomic,copy) YcoreFaceRectsBlock faceRectsBlock;///人脸数量检测结果回调

- (void)updateFaceRects:(NSArray<NSString *> * _Nullable)faceRects;

@end

@interface YcoreRTCUserManager : NSObject

@property (nonatomic,assign) NSTimeInterval updateFaceNumReusltInterval;///更新人脸识别结果的间隔， 默认为1s
@property (nonatomic,copy) YcoreRTCUpdateFaceNumResultBlock faceNumResultBlock;///更新人脸识别结果的回调
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock shouldReloadPreViewBlock;///需要重新加载预览的回调
@property (nonatomic,copy) void(^zoomBlock)(YcoreRTCUserModel *user, BOOL isBig);

@property (nonatomic,assign, readonly) YcoreRecordSceneType sceneType;///录制场景类型
@property (nonatomic,strong, readonly) NSMutableArray<YcoreRTCUserModel *> *userList;///参与录制的视频端集合


+ (NSString *)roleFromType:(YcoreRTCIdentityType)type;
+ (NSString *)roleDescFromType:(YcoreRTCIdentityType)type;

+ (instancetype)sharedInstance;

- (BOOL)isRTC;

/**
 根据选择的场景，更新参与的用户信息
 @param scene   选中的场景类型
 @param localUserId 本端用户id
 */
- (void)updateUserWithScene:(YcoreRecordSceneType)scene localUserId:(NSString *)localUserId;

- (void)onRemoteUserEnterRoom:(NSString *)userId;

- (void)onRemoteUserLeaveRoom:(NSString *)userId;

-(void)onLocation:(CLLocation *)location address:(NSString *)address userId:(NSString *)userId;

- (void)onUserVideoAvailable:(NSString *)userId available:(BOOL)available view:(UIView * _Nullable)view;

- (void)onRenderVideoFrame:(YCOVideoFrame *)frame userId:(NSString *)userId;

- (void)startFaceNumDetect;

- (void)stopFaceNumDetect;

/** 设置本地采集的预览 */
- (void)setLocalUserVideoPreviewLayerView:(YcoreVideoPreviewLayerView *)videoPreviewLayerView;

/**
 根据userId查找用户模型
 @param userId  用户id
 */
- (YcoreRTCUserModel *)getUserById:(NSString *)userId;

/**
 根据clientType查找用户模型
 @param clientType  用户所在端的类型
 */
- (YcoreRTCUserModel *)getUserByClientType:(YcoreRTCIdentityType)clientType;

/**
 根据角色查找用户模型
 @param roleType   被包含角色的类型
 */
- (YcoreRTCUserModel *)getUserContainRoleType:(YcoreRTCIdentityType)roleType;
- (YcoreRTCUserModel *)getLocalUser;

@end

NS_ASSUME_NONNULL_END
