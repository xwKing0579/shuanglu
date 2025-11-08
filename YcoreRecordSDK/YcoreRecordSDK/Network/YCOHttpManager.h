//
//  YcoreHttpManager.h
//  YcoreCapture
//
//  Created by glw on 2020/8/7.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <YcoreRecordSDK/YCOCommonEnum.h>
#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^YBRequestSuccess)(NSDictionary *responseObject);
typedef void(^YBRequestFailure)(YCOBaseError *error);
typedef void(^YBRequestFailureContainResponse)(NSURLResponse * _Nullable response, NSDictionary *_Nullable obj, YCOBaseError *error);
typedef void(^YBRequestGetImage)(UIImage *image);
typedef void(^YBRequestGetImageAndDownloadUrl)(UIImage *image, NSString *downloadUrl);
typedef void(^YBRequestGetPdfAndImgUrls)(NSString *pdfDownloadUrl, NSString *pdfFilePath, NSArray<NSString *> *pdfImgUrls);
typedef void(^YBRequestGetFile)(NSString *filePath);
typedef void(^YBRequestGetText)(NSString *text);
typedef void(^YBRequestGetArray)(NSArray *array);
typedef void(^YBRequestCheckAppVersion)(BOOL isNeedUpdate, NSString *updateContentText, NSString *updateUrl);
typedef void(^YBRequestDetectIdcard)(NSString *cardName, NSString *cardNo, NSString *issuedOrganization, NSString *issuedAt, NSString *expiredAt);

@interface YCOHttpManager : NSObject

+ (instancetype)sharedInstance;

/**
 登录方法
 @param account     账号
 
 @param password       密码
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)loginWithAccount:(NSString *)account
                password:(NSString *)password
                 success:(YBRequestSuccess)success
                 failure:(YBRequestFailure)failure;


/**
 获取话术方法
 @param transactionId     保单id
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getTipsWithTransactionId:(NSString *)transactionId
                         success:(YBRequestSuccess)success
                         failure:(YBRequestFailure)failure;

/**
 获取RTC签名信息
 @param userId      用户在通话过程中的id
 
 @param success     成功回调
 
 @param failure     失败回调
 */
-(void)getSignWithUserId:(NSString *)userId
                 success:(YBRequestSuccess)success
                 failure:(YBRequestFailure)failure;

/**
 获取投保人通话时的定位信息
 @param userId      用户在通话过程中的id
 
 @param roomId      通话房间号
 
 @param success     成功回调
 
 @param failure     失败回调
 */
-(void)getRTCLocationWithUserId:(NSString *)userId
                         roomId:(NSString *)roomId
                        success:(YBRequestSuccess)success
                        failure:(YBRequestFailure)failure;

/**
 业务员离开房间时告知后台
 
 @param roomId      通话房间号
 
 @param success     成功回调
 
 @param failure     失败回调
 */
-(void)leaveRoomWithRoomId:(NSString *)roomId
                   success:(YBRequestSuccess)success
                   failure:(YBRequestFailure)failure;

/**
 获取营销员执业证的方法

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getAgentLicenseWithSuccess:(YBRequestGetImageAndDownloadUrl)success
                           failure:(YBRequestFailure)failure;

/**
 下载PDF文件的方法

 @param objectId     文件id
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getPdfFileWithObjectId:(NSString *)objectId
                       success:(YBRequestGetText)success
                       failure:(YBRequestFailure)failure;

/**
 查询免责条款语音播报话术的方法
 
 @param objectId     文件id
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getVoiceContentOfPDFWithObjectId:(NSString *)objectId
                                 success:(YBRequestGetText)success
                                 failure:(YBRequestFailure)failure;

/**
 查询(下载)签名结果的方法

 @param objectId    签字id

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)checkSignWithObjectId:(NSString *)objectId
                      success:(YBRequestGetImageAndDownloadUrl)success
                      failure:(YBRequestFailure)failure;


/**
 查询更新app版本的方法

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)checkAppVersionWithSuccess:(YBRequestCheckAppVersion)success
                           failure:(YBRequestFailure)failure;

/**
 更新app版本
 */
- (void)updateAppVersion;

/**
 获取首页展示banner内容的方法

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getBannerWithSuccess:(YBRequestGetArray)success
                     failure:(YBRequestFailure)failure;

/**
 删除待办单的方法

 @param businessKey 保单号
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)deleteToDoTransactionWithBusinessKey:(NSString *)businessKey
                                     success:(YBRequestSuccess)success
                                     failure:(YBRequestFailure)failure;

/**
 获取配置参数的方法

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getConfigWithSuccess:(YBRequestSuccess)success
                     failure:(YBRequestFailure)failure;


/**
 提交保单至VCS的方法
 
 @param transactionId   保单id

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)commitTransactionToVCSWithTransactionId:(NSString *)transactionId
                                        success:(YBRequestSuccess)success
                                        failure:(YBRequestFailure)failure;

/**
 获取设置菜单List

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getSetMenuListWithSuccess:(YBRequestGetArray)success
                      failure:(YBRequestFailure)failure;

/**
 身份证识别
 
 @param imageBase64Str  图片base64字符串
 
 @param cardSide  图片是否为身份证正面/反面

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)detectIdCardWithImageBase64Str:(NSString *)imageBase64Str
                              cardSide:(NSString *)cardSide
                               success:(YBRequestDetectIdcard)success
                               failure:(YBRequestFailure)failure;

/**
 印章识别
 
 @param imageBase64Str  图片base64字符串

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)detectSealWithImageBase64Str:(NSString *)imageBase64Str
                               success:(YBRequestGetText)success
                               failure:(YBRequestFailure)failure;

/**
 文字识别
 
 @param imageBase64Str  图片base64字符串

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)detectTextWithImageBase64Str:(NSString *)imageBase64Str
                               success:(YBRequestGetText)success
                               failure:(YBRequestFailure)failure;

/**
 人脸核验
 
 @param imageBase64Str  图片base64字符串
 
 @param idCardNo  身份证号码
 
 @param idCardName  身份证姓名

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)checkFaceWithImageBase64Str:(NSString *)imageBase64Str idCardNo:(NSString *)idCardNo idCardName:(NSString *)idCardName
                               success:(YBRequestSuccess)success
                               failure:(YBRequestFailure)failure;

/**
 下载文件方法
 @param url 下载地址
 @param success 成功回调
 @param failure 失败回调
 */
- (void)downloadFileWithUrl:(NSString *)url
                    success:(YBRequestGetFile)success
                    failure:(YBRequestFailure)failure;

/**
 录制前的信息权限校验（远程录制权限，地理位置校验）
 
 @param isRTC  是否为远程双录。默认为NO：本地录制。
 
 @param locationCity  定位城市（不带’市‘字）
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)checkPrepareInfoOfRecordWithRecordType:(BOOL)isRTC
                                  locationCity:(NSString *)locationCity
                                       success:(YBRequestSuccess)success
                                       failure:(YBRequestFailure)failure;

/**
 查询业务单详情
 
 @param BusinessKey  保单号
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getTransactionInfoWithBusinessKey:(NSString *)BusinessKey
                        success:(YBRequestSuccess)success
                        failure:(YBRequestFailure)failure;
 
 
/** 获取已上传的证件图片 */
/**
 获取已上传的证件图片
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)downloadCertificatesImageListWithSuccess:(YBRequestSuccess)success
                                         failure:(YBRequestFailure)failure;

/** 上传证件图片 */
/**
 上传证件图片
 
 @param image  证件图片。
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)uploadCertificatesImage:(UIImage *)image
                        success:(YBRequestSuccess)success
                        failure:(YBRequestFailure)failure;


/**
 保存用户证件数据
 
 @param objId  证件图片上传后返回的id。
 
 @param type  证件类型
 
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)saveOrUpdateCertificatesInfoWithObjId:(NSString *)objId
                                         type:(YcoreCertificateType)type
                                      success:(YBRequestSuccess)success
                                      failure:(YBRequestFailure)failure;

/**
 身份证图片截取
 
 @param image           图片
 
 @param isFront     图片是否为身份证正面

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)cutOutIdCardImageWithImage:(UIImage *)image
                               isFront:(BOOL)isFront
                               success:(YBRequestGetText)success
                               failure:(YBRequestFailure)failure;

/**
 图片上传
 
 @param imageBase64Str           图片base64字符串
 
 @param objectId     图片唯一标识

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)uploadImageWithBase64Str:(NSString *)imageBase64Str
                        objectId:(NSString *)objectId
                         success:(YBRequestSuccess)success
                         failure:(YBRequestFailure)failure;

/**
 获取同步互动H5地址
 
 @param type           同屏互动类型
 
 @param syncScreen         是否为远程录制。YES：远程录制；NO：本地录制
 
 @param insuranceNo     投保单号

 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getSyncScreenH5UrlWithType:(YcoreSyncSreenH5Type)type
                        syncScreen:(BOOL)syncScreen
                       insuranceNo:(NSString *)insuranceNo
                           success:(YBRequestSuccess)success
                           failure:(YBRequestFailure)failure;


/**
 请求话术播报内容
 @param success     成功回调
 
 @param failure     失败回调
 */
- (void)getTipSpeechContent:(NSString *)url success:(nonnull YBRequestSuccess)success failure:(nonnull YBRequestFailure)failure;

- (void)checkToken:(NSString *)token
                 success:(nonnull YBRequestSuccess)success
           failure:(nonnull YBRequestFailure)failure;

/**
 获取录制界面是否显示位置信息
 
 */
-(void)getIsShowAddres:(NSString *)insuranceNo
                 success:(YBRequestSuccess)success
                          failure:(YBRequestFailure)failure;
@end
NS_ASSUME_NONNULL_END
