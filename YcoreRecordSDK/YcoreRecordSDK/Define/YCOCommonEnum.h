//
//  YcoreCommonEnum.h
//  YcoreCapture
//
//  Created by glw on 2020/8/7.
//  Copyright © 2020 yuancore. All rights reserved.
//

#ifndef YCOCommonEnum_h
#define YCOCommonEnum_h
#import "YCOBaseError.h"

typedef enum : NSUInteger {
    YcoreTransactionViewModelTypeHome,///首页
    YcoreTransactionViewModelTypeUploaded,///已上传
    YcoreTransactionViewModelTypeReject///驳回单
} YcoreTransactionViewModelType;

/** 录制模式 */
typedef NS_ENUM(NSInteger, YcoreRecordType) {
    /** 本地录制 */
    YcoreRecordTypeLocal = 0,
    
    /** 远程通话双录*/
    YcoreRecordTypeRTC
};

typedef enum : NSUInteger {
    YcoreDataStateValid,
    YcoreDataStateInvalid
} YcoreDataState;

/** 文件上传状态 */
typedef enum : NSUInteger {
    /** 空状态 */
    YcoreUploadStateNull,
    /** 未上传 */
    YcoreUploadStateNotUpload,
    /** 等待上传 */
    YcoreUploadStateWaitingUpload,
    /** 上传中 */
    YcoreUploadStateInUploading,
    /** 上传失败 */
    YcoreUploadStateFailedUpload,
    /** 已上传 */
    YcoreUploadStateUploaded,
    /** 合并中 */
    YcoreUploadStateInMerging,
    /** 提交中 */
    YcoreUploadStateCommiting,
    /** 提交失败 */
    YcoreUploadStateFailedCommit,
} YcoreUploadState;

typedef enum : NSUInteger {
    YcoreTransactionCheckResultCanUpload,
    YcoreTransactionCheckResultHasNoVideoFile,
    YcoreTransactionCheckResultFileNotExist,
    YcoreTransactionCheckResultOtherError,
    YcoreTransactionCheckResultNoPhotoFile//对于只驳回图片的，至少需要一个图片
} YcoreTransactionCheckResult;

typedef NS_ENUM(NSUInteger, YcoreRejectType) {
    YcoreRejectTypeNull,//没有驳回
    YcoreRejectTypeNormal,//普通的驳回，正常流程
    YcoreRejectTypeParameter,//参数被驳回，只用修改下参数，重新提交一下业务单
    YcoreRejectTypePhoto,//图片被驳回，不用再次录制视频
};

/** 保单状态 */
typedef NS_ENUM(NSInteger, YcoreTransactionState) {
    YcoreTransactionStateNull = 0,
    
    /** 待人工复核 */
    YcoreTransactionStateReview,
    
    /** 等待抽检 */
    YcoreTransactionStateWaiting,
    
    /** 待质检 */
    YcoreTransactionStateAuditing,
    
    /** 被抓取 */
    YcoreTransactionStateGrabbed,
    
    /** 驳回 */
    YcoreTransactionStateReject,
    
    /** 通过 */
    YcoreTransactionStatePass,
    
    /** 免检 */
    YcoreTransactionStateExemption,
    
    /** 终止 */
    YcoreTransactionStateTermination,
    
    /** 抽检失败 */
    YcoreTransactionStateSamplingFailed,
    
    /** 驳回待质检 */
    YcoreTransactionStateRejectAuditing,
    
    /** 驳回重录 */
    YcoreTransactionStateRejectMakeup,
    
    /** 驳回补录 */
    YcoreTransactionStateRejectReRecord,
    
    /** app新建 */
    YcoreTransactionStateTodo,
    
    /** 不通过 */
    YcoreTransactionStateFail,
    
    /** 处理中（上传成功，但是以上传的接口还没返回，本地缓存数据的一个中间状态） */
    YcoreTransactionStateDealing,
};

/** 识别状态 */
typedef NS_ENUM(NSUInteger, YcoreRecognitionState) {
    /** 未识别 */
    YcoreRecognitionStateNull,
    /** 识别中 */
    YcoreRecognitionStateDoing,
    /** 识别成功 */
    YcoreRecognitionStateSuccess,
    /** 识别失败 */
    YcoreRecognitionStateFail,
};

/** 签名类型 */
typedef NS_ENUM(NSUInteger, YcoreSignBizType) {
    YcoreSignBizTypeNull = 0,
    /** 投保单及其他签名 */
    YcoreSignBizTypePolicyFlag,
    /** 投保提示书签名 */
    YcoreSignBizTypeSignProFlag,
    /** 38字抄录语签名 */
    YcoreSignBizTypeSign38Flag
};
//
///** 签名渠道 */
//typedef NS_ENUM(NSUInteger, YcoreSignBizType) {
//    /** 投保单及其他签名 */
//    YcoreSignBizTypePolicyFlag,
//    /** 投保提示书签名 */
//    YcoreSignBizTypeSignProFlag,
//    /** 38字抄录语签名 */
//    YcoreSignBizTypeSign38Flag
//};

/** 录制过程中话术预览页面上弹出页(popView)面展示的内容类型 */
typedef NS_ENUM(NSUInteger, YcoreRecordPopContentType) {
    /** 未知类型 */
    YcoreRecordPopContentTypeUnkown = 0,
    /** PDF+签字 */
    YcoreRecordPopContentTypePDFAndSign,
    /** PDF */
    YcoreRecordPopContentTypePDF,
    /** 执业证 */
    YcoreRecordPopContentTypeLicensed,
    /** CA签字画板 */
    YcoreRecordPopContentTypeCASign,
    /** 风险问答 */
    YcoreRecordPopContentTypeRiskAssessment,
    /** 下载图片并展示 */
    YcoreRecordPopContentTypeDownloadImage,
};

/** 录制中TTS播报内容类型 */
typedef NS_ENUM(NSUInteger, YcoreRecordTTSTextType) {
    YcoreRecordTTSTextTypeNull = 0,
    /** 话术播报文本 */
    YcoreRecordTTSTextTypeVoiceContent,
    /** 签字成功后的语音识别播报文本 */
    YcoreRecordTTSTextTypeSignVoiceContent,
    /** PDF播报文本 */
    YcoreRecordTTSTextTypePDFVoiceContent,
};

/** 录制前的录制场景类型 */
typedef NS_ENUM(NSInteger, YcoreRecordSceneType) {
    /** 本地录制 */
    YcoreRecordSceneType_Local = 0,
    
    /** 本人（即业务员）与投保人在一起 */
    YcoreRecordSceneType_AgentAndPolicyholderAreTogether,
    
    /** 本人（即业务员）与被保人在一起 */
    YcoreRecordSceneType_AgentAndInsuredAreTogether,
    
    /** 投保人与被保人在一起（或为同一人） */
    YcoreRecordSceneType_PolicyholderAndInsuredAreTogether,
    
    /** 三者均不在一起  */
    YcoreRecordSceneType_AllNotTogether,
};

/** 录制时，各预览端的身份类型 */
typedef NS_OPTIONS(NSInteger, YcoreRTCIdentityType) {
    /** 空 */
    YcoreRTCIdentityType_None           = 0,
    
    /** 投保人 */
    YcoreRTCIdentityType_Policyholder   = 1 << 0,
    
    /** 被保人 */
    YcoreRTCIdentityType_Insured        = 1 << 1,
    
    /** 业务员  */
    YcoreRTCIdentityType_Agent          = 1 << 2,
};


/** 网络状态 */
typedef NS_ENUM(NSUInteger, YcoreNetPingState) {
    /** 良好 */
    YcoreNetPingState_Good = 0,
    /** 一般 */
    YcoreNetPingState_Common,
    /** 差 */
    YcoreNetPingState_Bad,
    /** 不可用 */
    YcoreNetPingState_Unreachable,
};

/** 保单的创建方式 */
typedef NS_ENUM(NSUInteger, YcoreInsuranceType) {
    /** 手工单 */
    YcoreInsuranceType_Manual = 0,
    /** 系统单 */
    YcoreInsuranceType_System,
};

/** 保单类型 */
typedef NS_ENUM(NSUInteger, YcorebusinessType) {
    /** 新单 */
    YcorebusinessType_New = 0,
    /** 保全 */
    YcorebusinessType_Bq,
};

/** 证件类型 */
typedef NS_ENUM(NSUInteger, YcoreCertificateType) {
    /** 身份证正面，人脸 */
    YcoreCertificateType_IdCardFront = 0,
    /** 身份证反面，国徽 */
    YcoreCertificateType_IdCardBack,
    /** 展业证件 */
    YcoreCertificateType_AcquisitionCard,
};

/** 视频质量等级类型 */
typedef NS_ENUM(NSUInteger, YcoreVideoQualityGradeType) {
    /** 低清晰度 */
    YcoreVideoQualityGradeType_Low = 0,
    /** 中清晰度 */
    YcoreVideoQualityGradeType_Mid,
    /** 高清晰度 */
    YcoreVideoQualityGradeType_high,
    /** 自定义清晰度 */
    YcoreVideoQualityGradeType_custom,
};

/** 语音合成语速 */
typedef NS_ENUM(NSInteger, YcoreTTSSSpeedType){
    YcoreTTSSSpeedType_VerySlow,//非常慢
    YcoreTTSSSpeedType_Slow,//慢
    YcoreTTSSSpeedType_Normal,//正常语速
    YcoreTTSSSpeedType_Fast,//快
    YcoreTTSSSpeedType_VeryFast,//非常快
};

/** 语音合成音色 */
typedef NS_ENUM(NSInteger, YcoreTTSSVoiceType){
    YcoreTTSSVoiceType_Default,//默认音色
    YcoreTTSSVoiceType_1,//角色1
    YcoreTTSSVoiceType_2,//角色2
    YcoreTTSSVoiceType_3,//角色3
    YcoreTTSSVoiceType_4,//角色4
};

typedef NS_ENUM(NSInteger, YcoreTTSStatus){
    YcoreTTSStatusDefault,//未开始
    YcoreTTSStatusStart,//开始
    YcoreTTSStatusPause,//暂停
    YcoreTTSStatusResume,//继续
    YcoreTTSStatusFinish,//结束
};

/** 语音识别语种类型 */
typedef NS_ENUM(NSInteger, YcoreASRLanguageType){
    YcoreASRLanguageType_Mandarin = 0,//普通话
    YcoreASRLanguageType_YueYu,//粤语
    YcoreASRLanguageType_English,//英语
};

/** 同屏互动类型 */
typedef NS_ENUM(NSInteger, YcoreSyncSreenH5Type){
    YcoreSyncSreenH5Type_PDF = 0,//PDF
    YcoreSyncSreenH5Type_Sign,//签字
    YcoreSyncSreenH5Type_Copy,//抄录
};

/** 录制结束后，预检页面的检查项类型 */
typedef NS_ENUM(NSInteger, YcorePreCheckItemType){
    YcorePreCheckItemType_TTS = 0,//话术播报
    YcorePreCheckItemType_FaceLocation,//人脸同框
    YcorePreCheckItemType_PDF,//pdf展示
    YcorePreCheckItemType_RiskAssessment,//风险问答
    YcorePreCheckItemType_AuthorizationAndDeclaration,//授权声明
    YcorePreCheckItemType_AgentLicense,//证件展示
    YcorePreCheckItemType_Sign,//签名
    YcorePreCheckItemType_ASR,//语音识别
    YcorePreCheckItemType_OCR,//文字识别
    YcorePreCheckItemType_IdCardRecognize,//身份证识别
    YcorePreCheckItemType_SealRecognize,//印章识别
    YcorePreCheckItemType_FaceCheck,//人脸识别
};

/**
 完成回调
 @note  如果error为nil，表示任务执行成功
 */
typedef void(^YcoreRecordCompletion)(YCOBaseError * _Nullable error);

typedef void(^YcoreRecordStringBlock)(NSString * _Nullable string);
typedef void(^YcoreRecordNoReturnNoParamBlock)(void);

/**
 TTS完成回调
 @param mp3filePath 语音合成并转换MP3后的音频文件地址
 @param error 错误信息，如果为nil，表示成功
 */
typedef void(^YcoreTTSCompletion)(NSString * _Nullable mp3filePath, YCOBaseError * _Nullable error);

typedef void(^YcoreTTSProgressBlock)(CGFloat progress);

#endif /* YcoreCommonEnum_h */
