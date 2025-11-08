//
//  YcoreTipModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/13.
//

#import "YcoreBaseModel.h"
#import "YCOCommonEnum.h"
#import "YcoreStringUtil.h"
#import "YcoreRTCUserManager.h"

#import "YcoreTipRecordPreCheckItemModel.h"

NS_ASSUME_NONNULL_BEGIN

///语音识别失败次数达到该值后，子话术内容可手动勾选
static NSInteger Ycore_ChouldManualChose_ASRFail_Number = 2;

/** 话术展示UI模板 */
typedef NS_ENUM(NSUInteger, YcoreTipTemplateType) {
    /** 纯文本（话术文本） */
    YcoreTipTemplateTypeText              = 1,
    /** 纯文本+语音识别 */
    YcoreTipTemplateTypeText_ASR          = 2,
    /** 纯文本+pdf */
    YcoreTipTemplateTypeText_PDF          = 3,
    /** 纯文本+签字 */
    YcoreTipTemplateTypeText_Sign         = 4,
    /** 纯文本+签字+语音识别 */
    YcoreTipTemplateTypeText_Sign_ASR     = 5,
    /** 纯文本+pdf+语音识别 */
    YcoreTipTemplateTypeText_PDF_ASR      = 6,
    /** 纯文本+pdf+签字 */
    YcoreTipTemplateTypeText_PDF_Sign     = 7,
    /** 纯文本+pdf+风险提示语抄录（抄录属于签字类型） */
    YcoreTipTemplateTypeText_PDF_RiskMarkCopySign = 8,
    /** 纯文本+执业证展示 */
    YcoreTipTemplateTypeText_AgentLicense = 9,
    /** 纯文本+身份证识别 */
    YcoreTipTemplateTypeText_IdCard_Recognize = 10,
    /** 纯文本+风险问答 */
    YcoreTipTemplateTypeText_RiskAssessment = 11,
    /** 纯文本+人脸认证 */
    YcoreTipTemplateTypeText_FaceCheck = 12,
    /** 纯文本+授权声明 */
    YcoreTipTemplateTypeText_AuthorizationAndDeclaration = 13,
    /** 纯文本+印章识别 */
    YcoreTipTemplateTypeText_Seal_Recognize = 16,
    /** 纯文本+文字识别 */
    YcoreTipTemplateTypeText_OCR = 17,
    /** 根据返回的riskUrl二次请求得到话术内容(语音识别类型) */
    YcoreTipTemplateTypeText_IsUrl = 18,
};

@class YcoreSubTipModel;
@class YcoreTipTemplateModel;
@class YcoreTipFaceLocationModel;
@class YcoreTipTextLinkModel;
@class YcoreExcuteRoleModel;

#pragma mark — 话术模型
/** 话术模型 */
@interface YcoreTipModel : YcoreBaseModel

@property (nonatomic,copy) NSString *mainTitle;
/** 节点名称。如：节点一 */
@property (nonatomic,copy) NSString *mainNode;
@property (nonatomic,copy) NSString *mainName;
/** 子环节 */
@property (nonatomic,strong) NSArray<YcoreSubTipModel *> *tipsList;

@property (nonatomic,assign) NSTimeInterval startTime;
@property (nonatomic,assign) NSTimeInterval endTime;

@end

#pragma mark — 话术子环节模型
/** 话术子环节模型 */
@interface YcoreSubTipModel : YcoreBaseModel

@property (nonatomic,copy) NSString *groupInfo;
/** 话术子环节标题 */
@property (nonatomic,copy) NSString *subTitle;
/** 是否语音播报 */
@property (nonatomic,assign) BOOL canPlayVoice;
/** 是否在播报完成后自动勾选 */
@property (nonatomic,assign) BOOL isAutoChoose;
/** 是否可以跳过 */
@property (nonatomic,assign) BOOL canSkip;
/** 驳回原因 */
@property (nonatomic,copy) NSString *auditCausePreset;
/** 整改建议 */
@property (nonatomic,copy) NSString *amendmentCausePreset;
/** 模板类型 */
@property (nonatomic,assign) YcoreTipTemplateType templateType;
/** 模板类型描述 */
@property (nonatomic,copy) NSString *templateDesc;
/** 识别参数 */
@property (nonatomic,strong) YcoreTipTemplateModel *templateContent;
/** 同框检测参数 */
@property (nonatomic,strong) YcoreTipFaceLocationModel *faceLocation;

/** 该环节开始的录制时间 */
@property (nonatomic,assign) NSTimeInterval startTime;
/** 该环节完成的录制时间 */
@property (nonatomic,assign) NSTimeInterval endTime;

/* <---------------以下属性只是在录制过程中关联的、只在录制过程中使用的临时数据-----------------> */
/** 是否可已在录制过程选择（或者说表示该子话术是否可录制）。
 NO：不可选，表示录制过程中不能展示节点具体内容 */
@property (nonatomic,assign) BOOL selectable;
/** 总的扣分值 */
@property (nonatomic,assign, readonly) double totalBuckleScore;

/** 话术文本是否已播报 */
@property (nonatomic,assign) BOOL voiceContentPlayed;
/** 话术文本是否已勾选 */
@property (nonatomic,assign) BOOL speechContentChoosed;
/** 签字后的语音识别播报文本是否已播报 */
@property (nonatomic,assign) BOOL signVoiceContentPlayed;
/** 签字后的语音识别展示文本是否勾选 */
@property (nonatomic,assign) BOOL signSpeechContentChoosed;

/*-----执业证-----*/
/** 执业证图片 */
@property (nonatomic,strong, nullable) UIImage *agentLicenseImage;
/** 执业证图片的地址 */
@property (nonatomic,copy) NSString *agentLicenseImageUrl;

/*-----风险问答-----*/
/** 风险问答是否完成 */
@property (nonatomic,assign) BOOL isRiskAssessment;

/*-----授权声明-----*/
/** 授权声明是否完成 */
@property (nonatomic,assign) BOOL isAuthorizationAndDeclaration;

/*-----签名-----*/
/** 签字id */
@property (nonatomic,copy, nullable) NSString *signId;
@property (nonatomic,copy, nullable) NSString *signObjectId;
/** 签名结果图片 */
@property (nonatomic,strong, nullable) UIImage *signImage;
/** 签名结果图片的地址 */
@property (nonatomic,copy) NSString *signImageUrl;
/** 是否正在远端签字 */
@property (nonatomic,assign) BOOL isRemoteSigning;

/*-----语音识别-----*/
/** 语音识别失败次数 */
@property (nonatomic,assign) NSInteger asrFailureCount;
/** 识别到的关键字 */
@property (nonatomic,copy) NSString *keyword;

/*-----身份证识别-----*/
/** 是否开启采集。只针对本地识别（本地身份证识别、印章识别，需要先点击采集按钮，才可开始识别） */
@property (nonatomic,assign) BOOL isOpenCapture;
/** 识别到的姓名 */
@property (nonatomic,copy) NSString *recognizeCardName;
/** 识别到的号码 */
@property (nonatomic,copy) NSString *recognizeCardNum;
/** 识别到的签发机关 */
@property (nonatomic,copy) NSString *recognizeIssuedOrganization;
/** 识别到的签发日期 */
@property (nonatomic,copy) NSString *recognizeIssuedAt;
/** 识别到的失效日期 */
@property (nonatomic,copy) NSString *recognizeExpiredAt;

/** 印章识别 */
/** 识别到的印章 */
@property (nonatomic,copy) NSString *recognizeSealContent;

/** 文字识别 */
/** 识别到的文字 */
@property (nonatomic,copy) NSString *recognizeTextContent;

/*-----人脸认证-----*/
/** 人脸图片base64字符串 */
@property (nonatomic,copy) NSString *faceImageBase64String;
/** 人脸采集状态 */
@property (nonatomic,assign) YcoreRecognitionState captureState;

/*-----PDF-----*/
/** pdf下载地址 */
@property (nonatomic,copy, nullable) NSString *pdfDownloadUrl;
/** pdf播报文本 */
@property (nonatomic,copy, nullable) NSString *PDFVoiceContent;
/** pdf是否强制播报 */
@property (nonatomic,assign) BOOL isPDFBroadcast;
/** pdf是否浏览完成 */
@property (nonatomic,assign) BOOL isPDFBrowsed;
/** pdf播报文本是否已播报 */
@property (nonatomic,assign) BOOL PDFVoiceContentPlayed;
/** 当前页数 */
@property (nonatomic,assign) NSInteger currentPage;
/** 同屏互动的app使用的H5地址 */
@property (nonatomic,copy, nullable) NSString *agent_syncScreenUrl;
/** 同屏互动的远端使用的H5地址 */
@property (nonatomic,copy, nullable) NSString *remote_syncScreenUrl;


/*-----驳回-----*/
/** 驳回原因 */
@property (nonatomic,copy) NSString *auditCause;
/** 整改建议 */
@property (nonatomic,copy) NSString *amendmentCause;

/** 是否需要人脸检测 */
- (BOOL)shouldFaceLocation;

/** 是否有pdf展示 */
- (BOOL)shouldShowPDF;

/** 是否有风险问答 */
- (BOOL)shouldShowRiskAssessment;

/** 是否有授权声明 */
- (BOOL)shouldShowAuthorizationAndDeclaration;

/** 是否有证件展示 */
- (BOOL)shouldShowAgentLicense;

/** 是否需要签名 */
- (BOOL)shouldSign;

/** 是否有语音识别 */
- (BOOL)shouldASR;
/** 是否有文字识别 */
- (BOOL)shouldOCR;
/** 是否有身份证识别 */
- (BOOL)shouldIdCardRecognize;
/** 是否有印章识别 */
- (BOOL)shouldSealRecognize;
/** 是否有人脸识别 */
- (BOOL)shouldFaceCheck;
/** 是否自动展示第一个超链 */
- (BOOL)shouldAutoShowFirstLink;

/** 是否为话术中的ASR */
- (BOOL)isASROfSpeechContent;
/** 是否为签名后的ASR */
- (BOOL)isASROfSignSpeechContent;

/** 是否为画板签字 */
-(BOOL)isDrawingBoardSign;
/** 是否为二维码签字 */
- (BOOL)isQrcodeSign;

/** 识别身份证正面 */
- (BOOL)isFrontOfIdCardRecognize;
/** 身份证识别的结果展示内容 */
- (NSString *)recognizeResultOfIdCardRecognize;

/** 话术文本(voiceContent)是否已播报。
  @return  YES：不需要播报或播报已完成；NO：需要播报，但是未播报。
 */
- (BOOL)isCompletedVoiceContentPlay;

/** 话术文本(signVoiceContent)是否已播报。
  @return  YES：不需要播报或播报已完成；NO：需要播报，但是未播报。
 */
- (BOOL)isCompletedSignVoiceContentPlay;

/** 是否完成执业证的展示。
  @return  YES：不需要展示或展示完成；NO：需要展示，但是未展示
 */
- (BOOL)isCompletedAgentLicense;

/** 是否完成人脸检测。
  @return  YES：完成；NO：未完成
 */
- (BOOL)isCompletedFaceLocation;

/** 是否完成PDF的展示。
  @return  YES：不需要展示或展示完成；NO：需要展示，但是未展示
 */
- (BOOL)isCompletedPDF;

/** 是否完成风险问答。
  @return  YES：不需要展示或展示完成；NO：需要展示，但是未展示
 */
- (BOOL)isCompletedRiskAssessment;

/** 是否完成授权声明。
  @return  YES：不需要展示或展示完成；NO：需要展示，但是未展示
 */
- (BOOL)isCompletedAuthorizationAndDeclaration;

/** 是否完成签名。
  @return  YES：不需要签名或签名完成；NO：需要签名，但是没有签名结果图片
 */
- (BOOL)isCompletedSign;

/** 是否完成语音识别。
  @return  YES：不需要ASR或ASR完成；NO：需要ASR，但是没有ASR没有成功
 */
- (BOOL)isCompletedASR;

/** 是否完成文字识别。
  @return  YES：不需要OCR或OCR完成；NO：需要OCR，但是没有OCR没有成功
 */
- (BOOL)isCompletedOCR;

/** 是否完成身份证识别。
  @return  YES：不需要身份证识别或身份证识别完成；NO：需要身份证识别，但是没有成功
 */
- (BOOL)isCompletedIdCardRecognize;

/** 是否完成身印章识别。
  @return  YES：不需要印章识别或身份证识别完成；NO：需要印章识别，但是没有成功
 */
- (BOOL)isCompletedSealRecognize;

/** 是否完成人脸识别。
  @return  YES：不需要人脸识别或识别完成；NO：需要人脸识别，但是没有成功
 */
- (BOOL)isCompletedFaceCheck;


/** 肯定的语音识别关键字内容 */
- (NSString *)positiveVoiceParam;
/** 否定的语音识别关键字内容 */
- (NSString *)negativeVoiceParam;

- (NSArray<YcoreTipRecordPreCheckItemModel *> *)preCheckItemList;

@end

#pragma mark — 话术模板
@interface YcoreTipTemplateModel : YcoreBaseModel

/** 语音播报文本 */
@property (nonatomic,copy) NSString *voiceContent;
/** 展示文本 */
@property (nonatomic,copy) NSString *speechContent;
/** 签字后语音识别的语音播报文本 */
@property (nonatomic,copy) NSString *signVoiceContent;
/** 签字后语音识别的展示文本 */
@property (nonatomic,copy) NSString *signSpeechContent;
/** 印章识别匹配内容 */
@property (nonatomic,copy) NSString *sealContent;
/** 语音识别肯定期望值 */
@property (nonatomic,copy) NSString *voiceParam;
/** 获取话术内容的url */
@property (nonatomic,copy) NSString *riskUrl;
/** 语音识别否定期望值 */
@property (nonatomic,copy) NSString *notVoiceParam;
/** 识别失败扣除的分值 */
@property (nonatomic,assign) double buckleScore;
/** 最终被扣的分值 */
@property (nonatomic,assign, readonly) double finalBuckScore;
/** pdf标题 */
@property (nonatomic,copy) NSString *pdfTitle;
/** 风险提示语抄录注意事项 */
@property (nonatomic,copy) NSString *riskCare;
/** 执行对象 */
@property (nonatomic,strong) YcoreExcuteRoleModel *executer;
/** 执行角色：投保人、被保人、业务员 */
@property (nonatomic,copy, readonly) NSString *executeRole;
/** 执行类型 */
@property (nonatomic,assign, readonly) YcoreRTCIdentityType executeRoleType;
/** 执行角色的姓名 */
@property (nonatomic,copy) NSString *executeName;
/** 身份证识别时的姓名 */
@property (nonatomic,copy) NSString *cardName;
/** 身份证识别时的身份证号 */
@property (nonatomic,copy) NSString *cardId;
/** 身份证识别时的正反面 */
@property (nonatomic,copy) NSString *cardSide;
/** 签字类型。kanban:看板签字；qrcode：二维码签字 */
@property (nonatomic,copy) NSString *signType;

/** 文字识别时的识别内容 */
@property (nonatomic,copy) NSString *textContent;

/** 识别开始的录制时间 */
@property (nonatomic,assign) NSTimeInterval startTime;
/** 识别结束的录制时间 */
@property (nonatomic,assign) NSTimeInterval endTime;
/** 识别状态 */
@property (nonatomic,assign) YcoreRecognitionState state;
/** 识别失败的原因 */
@property (nonatomic,copy) NSString *errorMsg;

/** speechContent中第一个超链模型 */
@property (nonatomic,strong) YcoreTipTextLinkModel *firstLinkModel;

@end

#pragma mark — 同框检测参数模型
@interface YcoreTipFaceLocationModel : YcoreBaseModel

/** 是否同框检测检测 */
@property (nonatomic,assign) BOOL isOpen;
/** 本地录制时的同框人脸数量要求个数 */
@property (nonatomic,assign) NSInteger localFaceNumber;
/** 远程录制时本地人脸数量要求个数 */
@property (nonatomic,assign) NSInteger rtcLocalFaceNumber;
/** 远程录制时远端人脸数量要求个数 */
@property (nonatomic,assign) NSInteger rtcDistalFaceNumber;
/** 如果同框检测失败扣除的分值 */
@property (nonatomic,assign) double buckleScore;
/** 最终被扣的分值 */
@property (nonatomic,assign, readonly) double finalBuckScore;
@property (nonatomic,assign) YcoreRecognitionState state;

@end

/** 话术文本中超链接的参数模型 */
@interface YcoreTipTextLinkModel : YcoreBaseModel

/** 文件code */
@property (nonatomic,copy) NSString *fileCode;
/** 文件名称 */
@property (nonatomic,copy) NSString *fileName;
@property (nonatomic,copy) NSString *barCode;
@property (nonatomic,copy) NSString *custRole;
/** 是否强制播报 */
@property (nonatomic,copy) NSString *broadcast;
/** 后台返回的，表示展示类型的值 */
@property (nonatomic,copy) NSString *typeStringValue;
/** 倒计时秒数 */
@property (nonatomic,assign) NSInteger cutdown;
@property (nonatomic,assign) YcoreRecordPopContentType type;

@property (nonatomic,strong) NSData *fileData;

/** 是否强制播报 */
- (BOOL)shouldBroadcast;

@end

@interface YcoreExcuteRoleModel : YcoreBaseModel

@property (nonatomic,copy) NSString *clientSign;
@property (nonatomic,copy) NSString *roleDesc;
/** 执行类型 */
@property (nonatomic,assign, readonly) YcoreRTCIdentityType type;


@end

NS_ASSUME_NONNULL_END
