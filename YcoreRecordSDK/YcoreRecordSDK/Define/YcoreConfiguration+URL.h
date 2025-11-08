//
//  YcoreConfiguration+URL.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/20.
//

#import "YcoreConfiguration.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreConfiguration (URL)

/** 更新校验码 */
- (NSInteger)appCheckVersionNo;

- (NSString *)baseUrl;

- (NSString *)urlScheme;

/** 登录地址 */
- (NSString *)loginUrl;

/** 保单web页地址 */
- (NSString *)transactionWebUrl;

- (NSString *)transactionbusiPageUrl;
/** 驳回单web页地址 */
- (NSString *)rejectedTransactionWebUrl;

/** 更新内容web页地址 */
- (NSString *)updateContentWebUrl;
/** 双录规则web页地址 */
- (NSString *)recordRuleWebUrl;
/** 常见问题web页地址 */
- (NSString *)commonQuestionWebUrl;
/** 签字画板web页地址 */
- (NSString *)signBoardWebUrl;
/** 隐私策略web页地址 */
- (NSString *)protocolWebUrl;

/** 获取话术内容的地址 */
- (NSString *)tipsUrl;

/** rtc相关url */
- (NSString *)rtcSignUrl;
- (NSString *)rtcLocationUrl;
- (NSString *)rtcLeaveRoomUrl;

/** 业务员执业证下载地址 */
- (NSString *)getAgentLicenseFileUrl;

/** PDF文件下载地址 */
- (NSString *)getPDFFileUrl;

/** 查询免责条款语音播报话术地址 */
- (NSString *)getPDFVoiceContentUrl;

/** 检查签名结果地址 */
- (NSString *)checkSignUrl;

/** 检查app版本的地址 */
- (NSString *)checkAppVersionUrl;

/** 获取banner的地址 */
- (NSString *)getBannerUrl;

/** 删除待办单的地址 */
- (NSString *)deleteToDoTransactionUrl;

/** 获取配置参数的地址 */
- (NSString *)getConfigUrl;

/** 提交业务单到VCS接口地址 */
- (NSString *)commitTransactionToVCSUrl;

/** 获取设置菜单接口地址 */
- (NSString *)getSetMenuListUrl;

/** 身份证识别接口的地址 */
- (NSString *)getDetectIdcardUrl;

/** 印章识别接口的地址 */
- (NSString *)detectSealUrl;

/** 文字识别接口的地址 */
- (NSString *)detectTextUrl;

/** 人脸核验地址 */
- (NSString *)getFaceCheckUrl;

/** 远程双录、地理位置权限接口 */
- (NSString *)checkPrepareInfoOfRecordUrl;

/** 查询业务单详情 */
- (NSString *)getTransactionInfoUrl;

/** 查询已上传的证件图片 */
- (NSString *)downloadCertificatesImageListUrl;

/** 保存用户证件数据接口 */
- (NSString *)saveOrUpdateCertificateInfoUrl;

/** 上传证件图片 */
- (NSString *)uploadcertificatesImageUrl;

/** 身份证验证并裁剪接口 */
- (NSString *)cutOutIdcardUrl;

/** 图片上传接口 */
- (NSString *)uploadImageUrl;

/** 获取同屏互动H5地址的接口 */
- (NSString *)syncScreenH5Url;

- (NSString *)checkToken;

/*
 获取是否显示炉石界面位置信息
 **/

- (NSString *)showAddressUrl;

@end

NS_ASSUME_NONNULL_END
