//
//  YcoreRecordLogic.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/6.
//

#import "YcoreBaseLogic.h"
#import "YCOCommonEnum.h"

///util
#import "YcoreIMManager.h"
#import "YcoreTipManager.h"

///model
#import "YcoreTipRecordInfoModel.h"
#import "YcoreRecordSnapShotInfoModel.h"

///view
#import "YcoreRecordTipPDFCollectionViewCell.h"
#import "YcoreRecordTipTextCollectionViewCell.h"
#import "YcoreRecordTipListImageCollectionViewCell.h"
#import "YcoreRecordTipQrcodeSignCollectionViewCell.h"
#import "YcoreRecordTipListRejectCollectionViewCell.h"
#import "YcoreFaceCheckRecognitionCollectionViewCell.h"
#import "YcoreRecordTipListWebSignCollectionViewCell.h"
#import "YcoreRecordTipListPureTextCollectionViewCell.h"
#import "YcoreRecordSealRecognitionCollectionViewCell.h"
#import "YcoreRecordSpeechRecognitionCollectionViewCell.h"
#import "YcoreRecordIDCardRecognitionCollectionViewCell.h"
#import "YcoreRecordTipDrawingBoardSignCollectionViewCell.h"
#import "YcoreRecordTipListDrawingBoardCollectionViewCell.h"
#import "YcoreRecordTipListFaceCheckResultCollectionViewCell.h"
#import "YcoreRecordTipListWebRiskAssessmentCollectionViewCell.h"
#import "YcoreRecordTipListBaseSectionHeaderView.h"
#import "YcoreRecordTipListTextSectionHeaderView.h"
#import "YcoreRecordTipListSignSectionHeaderView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordLogic : YcoreBaseLogic

#pragma mark — 外部赋值
/** 是否开始录制 */
@property (nonatomic,assign) BOOL isStartRecord;
/** 是否为视频通话 */
@property (nonatomic,assign) BOOL isRTC;
/** 话术 */
@property (nonatomic,strong) NSArray<YcoreTipModel *> *tipList;
/** 保单号 */
@property (nonatomic,copy) NSString *transactionId;
/** 录制时长 */
@property (nonatomic,assign, readonly) NSInteger duration;
/** 开始录制时的起始时长。默认值是0，当续录时，此值即为上次录制的视频时长 */
@property (nonatomic,assign) NSInteger startDuration;
/** 当前录制的时长 */
@property (nonatomic,assign) NSInteger currentDuration;

/** 是否所有节点均以录制 */
@property (nonatomic,assign, readonly) BOOL isAllTipRecorded;


/** 节点开始和结束时间的集合 */
@property (nonatomic,strong) NSMutableArray *recordTimeList;
/** 话术模型管理对象 */
@property (nonatomic,strong, readonly) YcoreTipManager *tipManager;

@property (nonatomic,copy) YcoreTTSProgressBlock ttsProgressBlock;

/** 刷新当前节点的相关页面 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock reloadCurrentNodeViewBlock;
/** 刷新listView */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock reloadListViewBlock;
/** 刷新popView */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock reloadPoPViewBlock;

/** 重播回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock replayBlock;
/** 取消录制 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock cancelRecordBlock;
/** 最后一个《下一步》回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock lastNextActionBlock;
/** 取消重录 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock cancelRerecordBlock;
/** 完成重录 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock finishRerecordBlock;
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock ttsPlayOrPauseBlock;
/** 执行《下一步》方法的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock todoNextActionBlock;
/** 关闭当前popView的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock closePopViewBlock;

///语音播报回调
@property (nonatomic,copy) YcoreRecordStringBlock ttsBlock;
///语音识别回调
@property (nonatomic,copy) void(^asrBlock)(YcoreRTCIdentityType roleType, NSArray<NSString *> * keywords, YcoreSubTipModel *subTipModel);
///文字识别回调
@property (nonatomic,copy) void(^ocrBlock)(YcoreRTCIdentityType roleType, NSString *keyword, YcoreSubTipModel *subTipModel);

///准备身份证识别回调
@property (nonatomic,copy) void(^prepareIdCardRecognizeBlock)(YcoreRTCIdentityType roleType, YcoreSubTipModel *subTipModel);
///身份证识别回调
@property (nonatomic,copy) void(^idCardRecognizeBlock)(YcoreRTCIdentityType roleType, NSString *cardName, NSString *cardNumber, YcoreSubTipModel *subTipModel);
///印章识别回调
@property (nonatomic,copy) void(^sealRecognizeBlock)(YcoreRTCIdentityType roleType, NSString *sealContent, YcoreSubTipModel *subTipModel);

///准备人脸核验回调
@property (nonatomic,copy) void(^prepareFaceCheckBlock)(YcoreRTCIdentityType roleType, YcoreSubTipModel *subTipModel);
///人脸核验回调
@property (nonatomic,copy) void(^faceCheckBlock)(YcoreRTCIdentityType roleType, NSString *cardName, NSString *cardNumber, YcoreSubTipModel *subTipModel);
///错误警告提示信息回调
@property (nonatomic,copy) YcoreRecordStringBlock alertMessageBlock;
@property (nonatomic,copy) YcoreRecordStringBlock loadingAlertMessageBlock;
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock dismissAlertMessageBlock;

/** 下载签名二维码前的回调 */
@property (nonatomic,copy) YcoreRecordStringBlock willDownloadSignQrcodeBlock;
/** 下载签名图片前的回调 */
@property (nonatomic,copy) YcoreRecordStringBlock willDownloadSignImageBlock;
///初始化CA签字sdk结果回调
@property (nonatomic,copy) void(^configSignApiBlock)(YCOBaseError * _Nullable error);
/** 下载PDF文件前的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock willDownloadPDFFileBlock;
/** 上传签名图片前的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock willUploadSignImageBlock;
/** 下载业务员执业证前的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock willDownloadAgentLicenseBlock;
/** 下载图片前的回调 */
@property (nonatomic,copy) YcoreRecordStringBlock willDownloadImageBlock;
/** 开始人脸同框检测的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock startFaceLocationBlock;
/** 停止人脸同框检测的回调 */
@property (nonatomic,copy) YcoreRecordNoReturnNoParamBlock stopFaceLocationBlock;

/** 发送消息的回调 */
@property (nonatomic,copy) YcoreIMReceiveMessageBlock sendMessageBlock;

#pragma mark — 传入话术和驳回信息
/**
 传入话术内容和驳回内容
 @param tips    话术内容json字符串
 */
- (void)setTips:(NSString *)tips;

/**
 写入Tip数据库的保单完整原始的话术数据
 */
- (NSString *)tipJsonString;

/**
 获取当前话术节点的录制注意事项
 */
- (NSAttributedString *)getNotice;

/** 节点标题 */
- (NSArray<NSString *> *)getMenuTitles;

/** 获取预检的展示数据 */
- (NSArray<YcoreTipRecordInfoModel *> *)getDataSourceOfPreView;

/** 获取listView的展示数据 */
- (NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *)getDataSourceOfListView;

/** 获取popView的展示数据 */
- (NSArray<YcoreRecordTipListBaseSectionHeaderViewModel *> *)getDataSourceOfPopView;
/** 获取popView的展示标题 */
- (NSString *)getTitleOfPopView;
/** 获取popView的提示文本 */
- (NSString *)getAlertMessageOfPopView;
/** 获取popView的倒计时 */
- (NSInteger)getCountdownOfPopView;
- (YcoreRecordPopContentType)getConntentTypeOfPopView;

/** popView关闭的后续处理 */
- (void)popViewCloseHandler;

- (void)saveVideoHandler;

/** 暂停或恢复语音播报
 @param isPause 是否暂停；YES：暂停播报，NO：恢复播报；
 */
- (void)ttsPlayOrPause:(BOOL)isPause;

/**
 语音播报停止后的后续处理
 @param finished   是否播报完成
 */
- (void)ttsFinishedHandler:(BOOL)finished;
/**
 语音识别完成后的后续处理
 @param state 识别结果
 */
- (void)asrFinishedWithResult:(YcoreRecognitionState)state keyword:(nullable NSString *)keyword errorMsg:(nullable NSString *)errorMsg;

/**
 文字识别完成后的后续处理
 @param state 识别结果
 */
- (void)ocrFinishedWithResult:(YcoreRecognitionState)state;

/**
 身份证识别完成后的后续处理
 @param state 识别结果
 @param recognizeCardName   识别到的身份证姓名
 @param recognizeCardNum   识别到的身份证号码
 @param recognizeIssuedOrganization   识别到的签发机关
 @param recognizeIssuedAt   识别到的签发日期
 @param recognizeExpiredAt   识别到的失效日期
 @param errorMsg   识别失败的原因
 */
- (void)idCardRecognizeFinishedWithResult:(YcoreRecognitionState)state
                        recognizeCardName:(NSString * _Nullable)recognizeCardName
                         recognizeCardNum:(NSString * _Nullable)recognizeCardNum
              recognizeIssuedOrganization:(NSString * _Nullable)recognizeIssuedOrganization
                        recognizeIssuedAt:(NSString * _Nullable)recognizeIssuedAt
                       recognizeExpiredAt:(NSString * _Nullable)recognizeExpiredAt
                                 errorMsg:(NSString * _Nullable)errorMsg;

/**
 印章识别完成后的后续处理
 @param state 识别结果
 @param recognizeSealContent   识别到的印章内容
 */
- (void)sealRecognizeFinishedWithResult:(YcoreRecognitionState)state
                   recognizeSealContent:(NSString * _Nullable)recognizeSealContent;

/**
 人脸识别完成后的后续处理
 @param state 识别结果
 @param recognizeCardNum   识别失败的原因
 */
- (void)faceCehckFinishedWithResult:(YcoreRecognitionState)state errorMsg:(NSString * _Nullable)errorMsg;

/**
 二维码识别完成后的后续处理
 @param state 识别结果
 */
- (void)qrcodeRecognizeFinishedWithResult:(YcoreRecognitionState)state;

/**
 同框检测完成后的后续处理
 @param localFaceNumber 业务员端人脸数量
 @param rtcLocalFaceNumber  投保人端人脸数量
 @param rtcDistalFaceNumber 被保人端人脸数量
 */
- (void)faceLocationFinishedWithLocalFaceNumber:(NSInteger)localFaceNumber
                             rtcLocalFaceNumber:(NSInteger)rtcLocalFaceNumber
                            rtcDistalFaceNumber:(NSInteger)rtcDistalFaceNumber;

/** 重录某一节点 */
- (void)rerecordSubTipAtTipIndex:(NSInteger)index subTipIndex:(NSInteger)subTipIndex;

/** 选中某一节点 */
- (BOOL)selectNodeAtIndex:(NSInteger)index;

/** 执行当前话术的动作 */
- (void)doCurrentTipAction;

/** 跳过当前环节 */
- (void)skipCurrentTip;

/** 上一步*/
- (void)backAction;
/** 下一步*/
- (void)nextAction;

/** 话术文本是否已播报 */
- (BOOL)voiceContentPlayed;

/** 是否正在播报PDF */
- (BOOL)isTTSOfPDFVoiceContent;

/** 是否正在人脸检测 */
- (BOOL)isFaceLocation;
- (void)stopFaceLocation;

/** 是否正在是身份证识别 */
- (BOOL)isIdCardRecognize;

/** 是否正在是印章识别 */
- (BOOL)isSealRecognize;

/** 是否正在人脸认证 */
- (BOOL)isFaceCheck;

/** 当前子话术是否完成 */
- (BOOL)isCompletedOfCurrentSubTipModel;
/** 当前子话术是否可以跳过 */
- (BOOL)canSkip;

/**
 判断subTipModel是否为当前录制的环节
 @param subTipModel 待判断的环节模型
 */
- (BOOL)isCurrentSubTipModel:(YcoreSubTipModel *)subTipModel;

/** 如果继续执行返回，将要执行取消录制 */
- (BOOL)willCancelRecordIfToDoBackAction;

/** 是否所有远端用户均以进入房间 */
- (BOOL)isAllRemoteEnterRoom;

#pragma mark — Http(数据请求)
/**
 获取图片文件的方法
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)getImageFileWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 获取营销员执业证的方法
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)getAgentLicenseWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 获取PDF文件的方法
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)getPDFFileWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 获取PDF播报文本的方法
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)getPDFVoiceContentWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 获取签名（包括投保提示书签名、保单签名、风险提示语抄录）二维码的方法。
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)getSignQrcodeWithCompletion:(void(^)(NSAttributedString * _Nullable remark, NSTimeInterval expiredInterval, UIImage * _Nullable qrcodeImage, YCOBaseError * _Nullable error))completion;

/**
 查询签名结果的方法
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)getSignImageWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;


/**
 上传签名图片的方法
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)uploadSignImageWithCompletion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 身份证识别的方法
 @param subTipModel 身份证识别所在的子话术
 @param image  身份证图片
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)detectIdCardOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 印章识别的方法
 @param subTipModel 印章识别所在的子话术
 @param image  印章图片
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)detectSealOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 文字识别的方法
 @param subTipModel 印章识别所在的子话术
 @param image  印章图片
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)detectTextOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void(^)(YCOBaseError * _Nullable error))completion;

/**
 人脸核验的方法
 @param subTipModel 身份证识别所在的子话术
 @param image  身份证图片
 @param completion  结果回调。如果成功，error为nil。
 */
- (void)checkFaceOfSubTipModel:(YcoreSubTipModel *)subTipModel image:(UIImage *)image completion:(void(^)(YCOBaseError * _Nullable error))completion;

#pragma mark — IM(消息)
/** 初始化IM */
- (void)configIMWithSDKAppID:(NSString *)SDKAppID
                      userId:(NSString *)userId
                     suerSig:(NSString *)userSig
                  completion:(nonnull YcoreIMBlock)completion;

/**
 发送消息的方法
 @param messageType 消息类型
 */
- (void)sendMessageWithType:(YcoreIMMessageType)messageType;

/**
 当远端用户重新进入房间后，重新发送该节点已消息的方法
 @param userId 远端用户id
 */
- (void)resendMessageToUserId:(NSString *)userId;

#pragma mark — 录制产生的快照信息
///截图回调
@property (nonatomic,copy) void(^snapShotBlock)(YcoreRTCIdentityType roleType);
/** 截图完成的后续处理 */
- (void)snapshotHandler:(UIImage *)image;

/** 录制完成后，需要保存的快照文件信息 */
- (NSString *)getAllSnapshotInfoJsonString;

#pragma mark — 异常中断
/** 当发生异常，大致录制中断时，是否可以保存当前录制进度。 */
- (BOOL)chouldSaveVideoInfoWhenRecordIsInterrputed;

/** app推至后台时，为了完成视频的保存。创建的后台任务id */
@property (nonatomic,assign) UIBackgroundTaskIdentifier backgroundTask;

/** 开始后台任务 */
- (void)startBackgroundTask;

/** 停止后台任务 */
- (void)stopBackgroundTaskIfNeed;

#pragma mark — 清理缓存
- (void)deleteCache;

@end

NS_ASSUME_NONNULL_END
