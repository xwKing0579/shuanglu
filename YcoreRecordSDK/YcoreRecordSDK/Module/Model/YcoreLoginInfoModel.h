//
//  YcoreLoginInfoModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/19.
//

#import "YcoreBaseModel.h"

#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@class ycoreConfigModel;
@class ycoreCMSConfigModel;
@class ycoreCloudConfigModel;

@interface YcoreLoginInfoModel : YcoreBaseModel

/** 用户id */
@property (nonatomic,copy) NSString *Id;
/** 用户账号 */
@property (nonatomic,copy) NSString *account;
/** 渠道ID  */
@property (nonatomic,copy) NSString *channelId;
/** 渠道名称 , */
@property (nonatomic,copy) NSString *channelName;
/** 邮箱地址  */
@property (nonatomic,copy) NSString *emailAddress;
/** 机构 Id   */
@property (nonatomic,copy) NSString *orgId;
/** 机构名称   */
@property (nonatomic,copy) NSString *orgName;
/** 手机号   */
@property (nonatomic,copy) NSString *phone;
/** 中文名称 */
@property (nonatomic,copy) NSString *username;
@property (nonatomic,copy) NSString *vcsToken;

/** 是否仅WIFI上传 */
@property (nonatomic,copy) NSNumber *onlyUploadInWifi;

/** TTS语速 */
@property (nonatomic,copy) NSNumber *ttsSpeed;
/** TTS语音角色 */
@property (nonatomic,copy) NSNumber *ttsVoiceRole;
/** ASR引擎识别类型（语种） */
@property (nonatomic,copy) NSNumber *languageType;

/** 环境地址 */
@property (nonatomic,copy) NSString *baseUrl;

@property (nonatomic,strong) ycoreConfigModel *config;

@end

#pragma mark —---------------------------------------------- 配置参数
@interface ycoreConfigModel : YcoreBaseModel
@property(nonatomic,assign)NSInteger uploadLimit;

@property(nonatomic,copy)NSString *frameSize;
@property(nonatomic,assign)BOOL encrypt;
@property(nonatomic,assign)NSInteger photoLimitCount;
/** 是否允许远程通话;YES:允许；NO:不允许*/
@property (nonatomic,assign) BOOL allowRtc;

@property(nonatomic,strong)ycoreCMSConfigModel *cmsLocation;
@property (nonatomic,strong) ycoreCloudConfigModel *cloud;

/** 录制视频质量等级 */
@property (nonatomic,copy) NSString *videoQualityGrade;
@property (nonatomic,copy) NSString *keyFrame;
@property (nonatomic,copy) NSString *rate;

@property (nonatomic,assign, readonly) NSInteger keyFrameValue;
@property (nonatomic,assign, readonly) CGFloat rateValue;
@property (nonatomic,assign, readonly) YcoreVideoQualityGradeType videoQualityGradeType;

@end

#pragma mark — 第三方云配置参数
@interface ycoreCloudConfigModel : YcoreBaseModel

@property (nonatomic,copy) NSString *appId;
@property (nonatomic,copy) NSString *appKey;
@property (nonatomic,assign) BOOL cloudStatus;
@property (nonatomic,copy) NSString *cloudType;
@property (nonatomic,copy) NSString *secretId;
@property (nonatomic,copy) NSString *secretKey;

@end

#pragma mark — cms配置参数
@interface ycoreCMSConfigModel : YcoreBaseModel

@property(nonatomic,copy)NSString *cmsLocationId;
@property(nonatomic,copy)NSString *accKey;
@property(nonatomic,copy)NSString *secret;
@property(nonatomic,copy)NSString *ipAddr;
@property(nonatomic,copy)NSString *photoBucket;
@property(nonatomic,copy)NSString *videoBucket;
@property(nonatomic,copy)NSString *vcsCommitUrl;

@end


NS_ASSUME_NONNULL_END
