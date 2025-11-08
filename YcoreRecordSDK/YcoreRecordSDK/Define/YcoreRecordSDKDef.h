//
//  YcoreRecordSDKDef.h
//  Pods
//
//  Created by glw on 2020/12/22.
//

#ifndef YcoreRecordSDKDef_h
#define YcoreRecordSDKDef_h
#import "YcoreFont.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreDeviceUtil.h"
#import "YcoreApplicationUtil.h"

#define YcoreTransactionIndexNotFound -1

/** 有效字符串判断 */
#define Ycore_ValidString(x) ([x isKindOfClass:[NSString class]] && (x.length > 0))
/** 有效字典判断 */
#define Ycore_ValidDictionary(x) ([x isKindOfClass:[NSDictionary class]])
/** 有效数组判断 */
#define Ycore_ValidArray(x) ([x isKindOfClass:[NSArray class]] && x.count > 0)
/** 数组成员是否存在 */
#define Ycore_ValidArrayCountGreaterNum(x,y) ([x isKindOfClass:[NSArray class]] && x.count>y && y >= 0)

/** 输出x为安全的字符串 */
#define Ycore_SafeString(x) (Ycore_ValidString(x) ? x : @"")

///二目运算
#define Ycore_Ternary(condition,x,y)    ((condition)? (x):(y))

///强弱引用
#define Ycore_WeakSelf(type)  __weak typeof(type) weak##type = type;
#define Ycore_StrongSelf(type) __strong typeof(type) type = weak##type;

//获取屏幕宽高
#define Ycore_ScreenWidth ([[UIScreen mainScreen] bounds].size.width)
#define Ycore_ScreenHeight [[UIScreen mainScreen] bounds].size.height
#define Ycore_Screen_Bounds [UIScreen mainScreen].bounds
#define Ycore_StatusBarHeight [[UIApplication sharedApplication] statusBarFrame].size.height
#define Ycore_NavBarHeight 44.0
#define Ycore_TabBarHeight ([[UIApplication sharedApplication] statusBarFrame].size.height>20?83:49)
#define Ycore_TopHeight (Ycore_StatusBarHeight + Ycore_NavBarHeight)
#define Ycore_BottomHeight   ([[UIApplication sharedApplication] statusBarFrame].size.height>20?34:0)
#define Ycore_Width(x) [YcoreDeviceUtil fitWidth:x]
#define Ycore_Height(x) [YcoreDeviceUtil fitHeight:x]

///颜色
#define Ycore_MainColor ycore_ColorHex(@"#4396D5")/** 主题色 */
#define Ycore_BGColor   ycore_ColorHex(@"#F7F7F7")/** 背景色 */
#define Ycore_TextColor_Title ycore_ColorHex(@"#222222")/** 主标题色 */
#define Ycore_TextColor_SubTitle ycore_ColorHex(@"#333333")/** 次标题色 */
#define Ycore_TextColor_Content ycore_ColorHex(@"#666666")/** 文字描述色 */
#define Ycore_TextColor_SubContent ycore_ColorHex(@"#888888")/** 次级文字描述色 */
#define Ycore_DivColor ycore_ColorHex(@"#DCDCDC")/** 分割线色 */


#pragma - 用户相关
#define YcoreBaseUrlCacheKey  @"YcoreBaseUrlCacheKey"
#define YcoreUserInfoCacheKey  @"YcoreUserInfoCacheKey"
#define YcoreAccountCacheKey  @"YcoreAccountCacheKey"
#define YcoreIsLoginKey  @"YcoreIsLoginKey" /* user default中当前登录状态 */
#define YcoreAccountKey @"YcoreUserAccountKey" /* user default中当前登录用户的姓名 */
#define YcoreUserNameKey @"YcoreUserNameKey" /* user default中当前登录用户的姓名 */
#define YcoreUserIdKey @"YcoreUserIdKey" /* user default中当前登录用户的id */
#define YcoreUserCNNameKey @"YcoreUserCNNameKey" /* user default中当前登录用户的中文姓名 */

#define YcoreVcsTokenKey @"YcoreVcsTokenKey" /* user default中当前登录用户的vcs token */
#define YcoreCmsTokenKey @"YcoreCmsTokenKey" /* user default中当前登录用户的cms token */
#define YcoreChannelIdKey @"YcoreChannelIdKey" /* user default中当前登录用户的channelId */
#define YcoreChannelNameKey @"YcoreChannelNameKey" /* user default中当前登录用户的channelName */
#define YcoreOrgIdKey @"YcoreOrgIdKey" /* user default中当前登录用户的orgId */
#define YcoreOrgNameKey @"YcoreOrgNameKey" /* user default中当前登录用户的orgName */
#define YcoreAgencyNameKey @"YcoreAgencyNameKey" /* user default中当前登录用户的agencyName */
#define YcoreBasicConfigKey @"YcoreBasicConfigKey" /* user default中basicconfig的json */


#define YcoreRiskNameKey @"riskName" /* 险种名称 */
#define YcoreInsuranceNoKey @"insuranceNo" /* 保单号 */
#define YcoreInsuranceWeChatNoKey @"wechatNumber" /* 微投单号 */
#define YcoreAppntNameKey   @"appntName" /* 投保人姓名 */

#pragma mark — 驳回
#define YcoreRejectTypeNormalValue @"normal"//普通的驳回，正常流程
#define YcoreRejectTypeParameterValue @"parameter"//参数被驳回，只用修改下参数，重新提交一下业务单
#define YcoreRejectTypePhotoValue @"photo"//图片被驳回，不用再次录制视频

#pragma mark — 保单状态
#define YcoreTransactionStateReviewValue @"review"
#define YcoreTransactionStateWaitingValue @"waiting"
#define YcoreTransactionStateAuditingValue @"auditing"
#define YcoreTransactionStateGrabbedValue @"grabbed"
#define YcoreTransactionStateRejectValue @"reject"
#define YcoreTransactionStatePassValue @"pass"
#define YcoreTransactionStateExemptionValue @"exemption"
#define YcoreTransactionStateTerminationValue @"termination"
#define YcoreTransactionStateSamplingFailedValue @"samplingFailed"
#define YcoreTransactionStateRejectAuditingValue @"rejectAuditing"
#define YcoreTransactionStateRejectMakeupValue @"rejectMakeup"
#define YcoreTransactionStateRejectReRecordValue @"rejectReRecord"
#define YcoreTransactionStateTodoValue @"todo"
#define YcoreTransactionStateFailValue @"fail"

#pragma mark — url请求header相关的key
#define YcoreHttpHeader_VcsTokenKey @"X-Vcs-Auth-User-Token"//vcs token
#define YcoreHttpHeader_VcsInsuranceNo @"x-vcs-insuranceNo"//vcs insuranceNo
#define YcoreHttpHeader_VcsClientTypeKey @"x-ycore-client-type"//vcs 设备类型
#define YcoreHttpHeader_VcsClientVersionKey @"x-ycore-client-version"//vcs app版本校验码

#define YcoreHttpHeader_CmsObjectMeta_FileId @"x-cms-object-meta-file-id"//文件id
#define YcoreHttpHeader_CmsObjectMeta_InsuranceNo @"x-cms-object-meta-insurance-no"//投保单号
#define YcoreHttpHeader_CmsObjectMeta_TransactionId @"x-cms-object-meta-transaction-id"//业务单id
#define YcoreHttpHeader_CmsObjectMeta_Transaction @"x-cms-object-meta-transaction"//业务单信息,json字符串
#define YcoreHttpHeader_CmsObjectMeta_FileType @"x-cms-object-meta-type"//文件类型
#define YcoreHttpHeader_CmsObjectMeta_VideoType @"x-cms-object-meta-video-type"//视频类型
#define YcoreHttpHeader_CmsObjectMeta_VideoStartTime @"x-cms-object-meta-video-time"//视频录制开始时间
#define YcoreHttpHeader_CmsObjectMeta_VideoLength @"x-cms-object-meta-video-length"//视频时长
#define YcoreHttpHeader_CmsObjectMeta_VideoSize @"x-cms-object-meta-video-size"//视频大小
#define YcoreHttpHeader_CmsObjectMeta_Tips @"x-cms-object-meta-tips"//视频话术,json数组字符串
#define YcoreHttpHeader_CmsObjectMeta_All_Tips @"x-cms-object-meta-all-tips"//视频话术节点的录制信息,json数组字符串
#define YcoreHttpHeader_CmsObjectMeta_CmsLocation @"x-cms-object-meta-cms-location"//basicconfig中cmslocation的json字符串
#define YcoreHttpHeader_CmsObjectMeta_FileList @"x-cms-object-meta-file-list"//所有文件的fileID,逗号分隔
#define YcoreHttpHeader_CmsObjectMeta_TotalFileCount @"x-cms-object-meta-total"//文件总数
#define YcoreHttpHeader_CmsObjectMeta_UserId @"x-cms-object-meta-upload-user-id"//用户id
#define YcoreHttpHeader_CmsObjectMeta_WaitTaskId @"x-cms-object-meta-wait-task-id"//待办任务id
#define YcoreHttpHeader_CmsObjectMeta_CommitUrl @"x-cms-callback"//业务单提交地址
#define YcoreHttpHeader_CmsObjectMeta_ClientInfo @"x-cms-object-meta-client-info"//客户端信息
#define YcoreHttpHeader_CmsObjectMeta_RejectType @"x-cms-object-meta-reject-type"//驳回类型
#define YcoreHttpHeader_CmsObjectMeta_EnableTipsVoice @"x-cms-object-meta-enable-tips-voice"//是否开启了语音播报
#define YcoreHttpHeader_CmsObjectMeta_RemoteRecordId @"x-cms-object-meta-remote-record-id"//远程双录房间号
#define CmsHeader_UserData @"x-cms-object-meta-upload-user-data"
#define YcoreHttpHeader_CmsObjectMeta_InsuranceType @"x-cms-object-meta-insurance-type"
#define YcoreHttpHeader_CmsObjectMeta_BusinessType @"x-cms-object-meta-business-type"
#define YcoreHttpHeader_CmsObjectMeta_PolicyNo @"x-cms-object-meta-policy-no"///投保单
#define YcoreHttpHeader_CmsObjectMeta_remoteRecord @"x-cms-object-meta-remote-record"///是否远程录制0/1
#define YcoreHttpHeader_CmsObjectMeta_ImageFileList @"x-cms-object-meta-image-file-list"///录制过程中的操作文件、快照信息

#pragma mark — url接口
#define YcoreURL_CheckAppVersion @"/api/client/version?type=IOS"
#define YcoreURL_LoginUrl @"/api/user/_login"
#define YcoreURL_GetCmsToken @"/api/client/cmsToken"
#define YcoreURL_GetBasicConfig @"/api/client/config"
#define YcoreURL_GetTips @"/api/tips"
#define YcoreURL_GetTodoTransNum @"/api/wait/_number"
#define YcoreURL_SearchTransaction @"/api/transaction/_search/client"
#define YcoreURL_RegistUrl @"/api/regist"
#define YcoreURL_ChangePwd @"/api/user/%@/_changePassword"
#define YcoreURL_CommitTransaction @"/api/transaction/commit/app"
#define YcoreURL_UpdateWechatTransactionTime @"/api/wechatTransaction/submit"
#define YcoreURL_GetInsurance @"/api/transaction/getInsuranceAppSearchListByUser"

#pragma mark — url请求response相关的key
#define YcoreResponseCodeKey @"code"
#define YcoreResponseMsgKey @"message"
#define YcoreResponseContentKey @"content"
#define YcoreResponseCodeSuccess 0
#define YcoreResponseCodeFailed 1
#define YcoreResponseCodeTokenExpired 401
#define YcoreResponseCodeAppNeedUpdate 402

#endif /* YcoreRecordSDKDef_h */
