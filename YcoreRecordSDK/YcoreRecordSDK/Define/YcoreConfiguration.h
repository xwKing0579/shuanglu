//
//  YcoreConfiguration.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/22.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/** sdk版本类型 */
typedef NS_ENUM(NSUInteger, YcoreRecordSDKVersionType) {
    /** 精简版本（即版本1，包含：话术展示、文档展示、签名、远程双录、视频录制、补录重录、语音识别） */
    YcoreRecordSDKVersionType_Lite,
    /** 完整版本（即版本2：包含：话术展示（录制注意事项与版本1不同）、文档展示、签名、远程双录、视频录制、补录重录、语音识别、同框检测、预检与补录） */
    YcoreRecordSDKVersionType_Integrity,
};

/** 使用sdk的外部系统（IB、iservice、app） */
typedef NS_ENUM(NSUInteger, YcoreUseSDKExternalType) {
    YcoreUseSDKExternalType_App,
    YcoreUseSDKExternalType_IB,
    YcoreUseSDKExternalType_Iservice,
};

/** 运行环境 */
typedef NS_ENUM(NSUInteger, YcoreRecordEvironmentType) {
    /** 原核云内部测试环境 */
    YcoreRecordEvironmentType_Ycore,
    /** uat */
    YcoreRecordEvironmentType_Uat,
    /** 生产 */
    YcoreRecordEvironmentType_Prd,
};

@interface YcoreConfiguration : NSObject

/** 是否为debug开发模式，默认为NO */
@property (nonatomic,assign) BOOL isDebug;

/** 默认值为YcoreRecordEvironmentTypeLite */
@property (nonatomic,assign) YcoreRecordSDKVersionType versionType;
/** 默认值为YcoreRecordEvironmentType_ycore */
@property (nonatomic,assign) YcoreRecordEvironmentType enType;
/** 默认值为YcoreUseSDKExternalTypeApp */
@property (nonatomic,assign) YcoreUseSDKExternalType externalType;

/** 微信分享参数 */
@property (nonatomic,copy) NSString *wxAppId;
@property (nonatomic,copy) NSString *wxAppSecret;
@property (nonatomic,copy) NSString *wxMiniProgramId;
@property (nonatomic,copy) NSString *wxUniversalLink;

/**
    当externalType != YcoreUseSDKExternalType_App时，需外部传入一下参数
 */
@property (nonatomic,copy) NSString *appVerion;///app版本号
@property (nonatomic,copy) NSString *deviceId;///设备id
@property (nonatomic,assign) BOOL previewFlag;///是否为双录流程。默认YES。（暂时未使用到）

+ (instancetype)sharedInstance;

/** db名称 */
- (NSString *)baseDBName;

/** signAPI的渠道号 */
- (NSString *)signApiChannel;

- (NSString *)previewFlagStringValue;

@end

NS_ASSUME_NONNULL_END
