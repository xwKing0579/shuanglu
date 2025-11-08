//
//  YcoreUserManager.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import <Foundation/Foundation.h>

#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreUserManager : NSObject

#pragma mark — CMS配置参数
@property (nonatomic,copy, readonly) NSString *videoFrameSize;
@property (nonatomic,copy, readonly) NSString *cmsUrl;
@property (nonatomic,assign, readonly) NSInteger uploadLimit;
@property (nonatomic,copy, readonly) NSString *photoBucket;
@property (nonatomic,copy, readonly) NSString *videoBucket;
@property (nonatomic,copy, readonly) NSString *vcsCommitUrl;
@property (nonatomic,copy, readonly) NSString *accKey;
@property (nonatomic,copy, readonly) NSString *secret;
@property (nonatomic,copy, readonly) NSString *cmsLocationJsonStr;
@property (nonatomic,assign, readonly) NSInteger photoLimitCount;
@property (nonatomic,assign, readonly) BOOL encrypt;
@property (nonatomic,assign, readonly) BOOL allowRtc;

#pragma mark — 第三方云配置参数
@property (nonatomic,copy, readonly) NSString *appId;
@property (nonatomic,copy, readonly) NSString *appKey;
@property (nonatomic,copy, readonly) NSString *secretId;
@property (nonatomic,copy, readonly) NSString *secretKey;

#pragma mark — 视频质量配置参数
@property (nonatomic,assign, readonly) NSInteger keyFrameValue;
@property (nonatomic,assign, readonly) CGFloat rateValue;
@property (nonatomic,assign, readonly) YcoreVideoQualityGradeType videoQualityGradeType;


#pragma mark — 用户信息参数
/** 是否已登录 */
@property (nonatomic,assign, readonly, getter=isLogin) BOOL login;
/** 用户id */
@property (nonatomic,copy, readonly) NSString *Id;
/** 用户账号 */
@property (nonatomic,copy, readonly) NSString *account;
/** 平台sessionId */
@property (nonatomic,copy, readonly) NSString *token;
/** 分公司code */
@property (nonatomic,copy, readonly) NSString *co;
/** 营销员code */
@property (nonatomic,copy, readonly) NSString *agentCode;
/** 业务员的姓名（用于CA签名） */
@property (nonatomic,copy, readonly) NSString *agentName;
/** 渠道ID  */
@property (nonatomic,copy, readonly) NSString *channelId;
/** 渠道名称 , */
@property (nonatomic,copy, readonly) NSString *channelName;
/** 机构 Id   */
@property (nonatomic,copy, readonly) NSString *orgId;
/** 机构名称   */
@property (nonatomic,copy, readonly) NSString *orgName;

/** 是否仅WIFI上传 */
@property (nonatomic,assign) BOOL onlyUploadInWifi;
/** TTS语速 */
@property (nonatomic,assign) YcoreTTSSSpeedType ttsSpeed;
/** TTS语音角色 */
@property (nonatomic,assign) YcoreTTSSVoiceType ttsVoiceRole;
/** ASR引擎识别类型（语种） */
@property (nonatomic,assign) YcoreASRLanguageType languageType;

@property (nonatomic,copy) NSString *baseUrl;
/**
 是否显示地址，录制界面
 */
@property (nonatomic,assign) BOOL isShowAddress;
+ (instancetype)sharedInstance;

/**
 更新或保存登录信息
 @param info 登录信息
 */
- (void)saveOrUpdateLoginInfo:(NSDictionary *)info;

/** 删除 */
- (void)deleteLoginInfo;

/** 获取配置参数 */
- (void)getConfigWithCompletion:(nullable void(^)(NSError * _Nullable error))completion;

/** 获取最后一次登录的账号 */
- (NSString *)getAccountOfLastLogined;

@end

NS_ASSUME_NONNULL_END
