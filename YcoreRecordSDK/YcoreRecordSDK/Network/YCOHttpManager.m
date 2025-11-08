//
//  YcoreHttpManager.m
//  YcoreCapture
//
//  Created by glw on 2020/8/7.
//  Copyright © 2020 yuancore. All rights reserved.
//

#import "YCOHttpManager.h"
#import "YcoreConfiguration+URL.h"

#import "YcoreRecordSDKDef.h"
#import "YcoreNotificationConfig.h"
#import "YcoreUserManager.h"
#import "YcoreDateUtil.h"
#import "YcoreCacheUtil.h"
#import "YcoreStringUtil.h"
#import "YcoreEncryptUtil.h"
#import "YcoreResourcesBundleUtil.h"
#import "YcoreHttpManager.h"
#import "YcoreCmsConst.h"
#import "NSDictionary+YcoreAdd.h"
#import "YcLogTool.h"

///db
#import "YcoreTransactionDAO.h"

///view
#import "UIImage+YcoreAdd.h"
#import "YcoreProgressHUD.h"
#import "YcoreMessageAlert.h"

///model
#import "YcoreBannerModel.h"
#import "YcoreRequestHeaderModel.h"

@implementation YCOHttpManager

/// 单例对象
+ (instancetype)sharedInstance {
    static YCOHttpManager *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

// 防止外部调用alloc 或者 new
+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    return [YCOHttpManager sharedInstance];
}

// 防止外部调用copy
- (id)copyWithZone:(nullable NSZone *)zone {
    return [YCOHttpManager sharedInstance];
}

// 防止外部调用mutableCopy
- (id)mutableCopyWithZone:(nullable NSZone *)zone {
    return [YCOHttpManager sharedInstance];
}

- (void)loginWithAccount:(NSString *)account
                password:(nonnull NSString *)password
                 success:(nonnull YBRequestSuccess)success
                 failure:(nonnull YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].loginUrl;
    NSString *saltStr = [self currentDateStr];
    NSString *encryptPwd = [self encryptAtPassword:password salt:saltStr];
    NSDictionary *param = @{
        @"account"      : Ycore_SafeString(account),
        @"clientType"   : @"IOS",
        @"password"     : Ycore_SafeString(encryptPwd),
        @"salt"         : Ycore_SafeString(saltStr)
    };
    
    NSURLRequest *request = [self createHttpRequestWith:url method:YcoreHTTPMethodPost parameters:param encoding:ParameterEncodingJSONBody headers:nil];
    NSURLSessionTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        [self dealResponse:response data:data error:error success:^(NSDictionary * _Nonnull responseObject) {
            NSMutableDictionary *info = [NSMutableDictionary dictionaryWithDictionary:responseObject[@"content"]];
            NSString *vcsToken = ((NSHTTPURLResponse *)response).allHeaderFields[YcoreHttpHeader_VcsTokenKey];
            if (Ycore_ValidString(vcsToken)) {
                [info setObject:vcsToken forKey:@"vcsToken"];
            }
            if (success) success(info);
        } failure:failure];
    }];
    [task resume];
}

- (void)checkToken:(NSString *)token
                 success:(nonnull YBRequestSuccess)success
                 failure:(nonnull YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].checkToken;
    NSDictionary *header = @{
        @"token": token
    };
    
    NSURLRequest *request = [self createHttpRequestWith:url method:YcoreHTTPMethodGet parameters:nil encoding:ParameterEncodingURL headers:header];
    NSURLSessionTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        [self dealResponse:response data:data error:error success:^(NSDictionary * _Nonnull responseObject) {
            NSMutableDictionary *info = [NSMutableDictionary dictionaryWithDictionary:responseObject[@"content"]];
            NSString *vcsToken = ((NSHTTPURLResponse *)response).allHeaderFields[YcoreHttpHeader_VcsTokenKey];
            if (Ycore_ValidString(vcsToken)) {
                [info setObject:vcsToken forKey:@"vcsToken"];
            }
            if (success) success(info);
        } failure:failure];
    }];
    [task resume];
}

- (void)getTipsWithTransactionId:(NSString *)transactionId
                         success:(YBRequestSuccess)success
                         failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].tipsUrl;
    YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:transactionId];
    NSString *transactionMeta = transaction.transactionMeta;
    NSDictionary *param = @{
        @"transactionData":Ycore_SafeString(transactionMeta)
    };
    [self requestWithUrl:url method:YcoreHTTPMethodPost parameters:param encoding:ParameterEncodingJSONBody headers:nil success:success failure:failure];
}

-(void)getSignWithUserId:(NSString *)userId
                 success:(YBRequestSuccess)success
                 failure:(YBRequestFailure)failure
{
    NSDictionary *param = @{
        @"userId"       : Ycore_SafeString(userId)
    };
    
    [self requestWithUrl:[[YcoreConfiguration sharedInstance] rtcSignUrl]
                  method:YcoreHTTPMethodGet
              parameters:param
                encoding:ParameterEncodingURL
                 headers:@{}
                 success:success
                 failure:failure];
}

-(void)getIsShowAddres:(NSString *)insuranceNo
                 success:(YBRequestSuccess)success
                          failure:(YBRequestFailure)failure {
    NSDictionary *param = @{
        @"insuranceNo"       : Ycore_SafeString(insuranceNo)
    };
    
    [self requestWithUrl:[[YcoreConfiguration sharedInstance] showAddressUrl]
                  method:YcoreHTTPMethodGet
              parameters:param
                encoding:ParameterEncodingURL
                 headers:@{}
                 success:success
                 failure:failure];
}

-(void)getRTCLocationWithUserId:(NSString *)userId roomId:(NSString *)roomId success:(YBRequestSuccess)success failure:(YBRequestFailure)failure
{
    NSDictionary *param = @{
        @"userId" : Ycore_SafeString(userId),
        @"roomId" : Ycore_SafeString(roomId)
    };
    [self requestWithUrl:[[YcoreConfiguration sharedInstance] rtcLocationUrl]
                  method:YcoreHTTPMethodGet
              parameters:param
                encoding:ParameterEncodingURL
                 headers:@{}
                 success:success
                 failure:failure];
}

-(void)leaveRoomWithRoomId:(NSString *)roomId success:(YBRequestSuccess)success failure:(YBRequestFailure)failure
{
    NSDictionary *param = @{
        @"roomId" : Ycore_SafeString(roomId),
    };
    [self requestWithUrl:[[YcoreConfiguration sharedInstance] rtcLeaveRoomUrl]
                  method:YcoreHTTPMethodGet
              parameters:param
                encoding:ParameterEncodingURL
                 headers:@{}
                 success:success
                 failure:failure];
}

- (void)getAgentLicenseWithSuccess:(YBRequestGetImageAndDownloadUrl)success
                           failure:(YBRequestFailure)failure{
    NSString *url = [[YcoreConfiguration sharedInstance] getAgentLicenseFileUrl];
    Ycore_WeakSelf(self)
    [self requestWithUrl:url
                  method:YcoreHTTPMethodGet
              parameters:nil
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSString *downloadUrl = responseObject[YcoreResponseContentKey];
        [weakself downloadFileWithUrl:downloadUrl success:^(NSString * _Nonnull filePath) {
            UIImage *agentLicenseImage = nil;
            agentLicenseImage = [UIImage imageWithContentsOfFile:filePath];
            if (agentLicenseImage) {
                if (success) success(agentLicenseImage, downloadUrl);
            }
            else if (failure) failure([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetAgentImageError]);
        } failure:failure];
    }
                 failure:failure];
}

- (void)getPdfFileWithObjectId:(NSString *)objectId
                       success:(YBRequestGetText)success
                       failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] getPDFFileUrl];
    url = [url stringByAppendingString:Ycore_SafeString(objectId)];
    Ycore_WeakSelf(self)
    [self requestWithUrl:url method:YcoreHTTPMethodPost parameters:nil encoding:ParameterEncodingURL headers:nil success:^(NSDictionary * _Nonnull responseObject) {
        NSString *errorMsg = nil;
        NSDictionary *content = responseObject[YcoreResponseContentKey];;
        if (Ycore_ValidDictionary(content)) {
            NSString *downloadUrl = content[@"pdfUrl"];
            if (Ycore_ValidString(downloadUrl)) {
                if (success) success(downloadUrl);;
            }
            else {
                errorMsg = @"没有查询到PDF内容";
            }
        }
        else {
            errorMsg = @"返回数据格式错误";
        }
        
        if (errorMsg && failure) failure([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetPDFFileError localizedDesc:errorMsg]);
    } failure:failure];
}

- (void)getVoiceContentOfPDFWithObjectId:(NSString *)objectId
                                 success:(YBRequestGetText)success
                                 failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] getPDFVoiceContentUrl];
    url = [url stringByAppendingString:Ycore_SafeString(objectId)];
    [self requestWithUrl:url
                  method:YcoreHTTPMethodPost
              parameters:nil
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSString *voiceContent = responseObject[YcoreResponseContentKey];
        if (Ycore_ValidString(voiceContent)) {
            if (success) success(voiceContent);
        }
        else if (failure) {
            YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetPDFFileVoiceContentError];
            failure(err);
        }
    }
                 failure:failure];
}

- (void)checkSignWithObjectId:(NSString *)objectId
                      success:(YBRequestGetImageAndDownloadUrl)success
                      failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] checkSignUrl];
    url = [url stringByAppendingString:Ycore_SafeString(objectId)];
    
    Ycore_WeakSelf(self)
    [self requestWithUrl:url
                  method:YcoreHTTPMethodPost
              parameters:nil
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSString *downloadUrl = responseObject[YcoreResponseContentKey];
        [weakself downloadFileWithUrl:downloadUrl success:^(NSString * _Nonnull filePath) {
            UIImage *image = nil;
            image = [UIImage imageWithContentsOfFile:filePath];
            if (image) {
                if (success) success(image, downloadUrl);
            }
            else if (failure) failure([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetAgentImageError]);
        } failure:failure];
    }
                 failure:failure];
}

- (void)checkAppVersionWithSuccess:(YBRequestCheckAppVersion)success
                           failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].checkAppVersionUrl;
    [self requestWithUrl:url
                  method:YcoreHTTPMethodGet
              parameters:nil
                encoding:ParameterEncodingURL
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSDictionary *contentDic = responseObject[YcoreResponseContentKey];
        BOOL isNeedUpdate = NO;
        NSString *updateContent = nil;
        NSString *updateUrl = nil;
        if (Ycore_ValidDictionary(contentDic)) {
            NSInteger verionNo = [contentDic[@"checkVersion"] integerValue];
            updateContent = contentDic[@"updateDetails"];
            updateUrl = contentDic[@"fullFile"];
            isNeedUpdate = verionNo > [YcoreConfiguration sharedInstance].appCheckVersionNo;
        }
        isNeedUpdate = (isNeedUpdate && Ycore_ValidString(updateContent) && Ycore_ValidString(updateUrl));
        if (success) success(isNeedUpdate, updateContent, updateUrl);
        
    } failure:failure];
}

- (void)updateAppVersion {
    dispatch_async(dispatch_get_main_queue(), ^{
        YcoreProgressHUD *hud = [[YcoreProgressHUD alloc] init];
        [hud loadingWithMessage:@"校验app版本中..."];
        [self checkAppVersionWithSuccess:^(BOOL isNeedUpdate, NSString * _Nonnull updateContentText, NSString * _Nonnull updateUrl) {
            [hud dismiss];
            [YcoreMessageAlert alert].title(@"温馨提示").message([NSString stringWithFormat:@"更新内容：\n%@", updateContentText]).confirmAction(@"更新app", ^{
                NSURL *url = [NSURL URLWithString:updateUrl];
                if ([[UIApplication sharedApplication] canOpenURL:url]) {
                    [[UIApplication sharedApplication] openURL:url];
                }
                else {
                    [hud warningWithMessaege:@"打开更新地址失败"];
                }
            }).showAction();
            
        } failure:^(YCOBaseError * _Nonnull error) {
            [hud warningWithMessaege:error.localizedDescription];
        }];
    });
}

- (void)getBannerWithSuccess:(YBRequestGetArray)success failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].getBannerUrl;
    [self requestWithUrl:url
                  method:YcoreHTTPMethodGet
              parameters:nil
                encoding:ParameterEncodingURL
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSArray *arr = nil;
        NSArray *content = responseObject[@"content"];
        if (Ycore_ValidArray(content)) {
            arr = [NSArray yy_modelArrayWithClass:[YcoreBannerModel class] json:content];
        }
        if (success) success(arr);
    }
                 failure:failure];
}

- (void)deleteToDoTransactionWithBusinessKey:(NSString *)businessKey success:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].deleteToDoTransactionUrl;
    url = [NSString stringWithFormat:@"%@%@", url, businessKey];
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:nil encoding:ParameterEncodingURL headers:nil success:success failure:failure];
}

- (void)getConfigWithSuccess:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].getConfigUrl;
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:nil encoding:ParameterEncodingURL headers:nil success:success failure:failure];
}

- (void)commitTransactionToVCSWithTransactionId:(NSString *)transactionId success:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].commitTransactionToVCSUrl;
    NSString *msg = nil;
    YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:transactionId];
    NSDictionary *dic = [transaction getCommitParam];
    if (!transaction) {
        msg = @"保单为空，无法提交至VCS。";
    }
    else if (!Ycore_ValidDictionary(dic)) {
        msg = @"参数为空，无法提交至VCS。";
    }
    
    if (msg) {
        if (failure) failure([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_System localizedDesc:msg]);
    }
    else {
        NSMutableDictionary *param = [NSMutableDictionary dictionaryWithDictionary:dic];
        NSString *second = [NSString stringWithFormat:@"%.lf", [[YcoreDateUtil sharedInstance] timeStampFromDate:[NSDate date]]];
        [param setObject:second forKey:CmsHeader_FileUploadTime];
        [self requestWithUrl:url method:YcoreHTTPMethodPost parameters:param encoding:ParameterEncodingJSONBody headers:nil success:success failure:failure];
    }
}

- (void)getSetMenuListWithSuccess:(YBRequestGetArray)success failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].getSetMenuListUrl;
    [self requestWithUrl:url
                  method:YcoreHTTPMethodGet
              parameters:nil
                encoding:ParameterEncodingURL
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSArray *content = responseObject[@"content"];
        NSMutableArray *result = [NSMutableArray array];
        if (Ycore_ValidArray(content)) {
            [result addObjectsFromArray:content];
        }
        if (success) success(result);
    }
                 failure:failure];
}

- (void)detectIdCardWithImageBase64Str:(NSString *)imageBase64Str
                              cardSide:(NSString *)cardSide
                               success:(YBRequestDetectIdcard)success
                               failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].getDetectIdcardUrl;
    
    NSDictionary *param = @{
        @"idCardSide"   :   Ycore_SafeString(cardSide),
        @"imgbase64"    :   Ycore_SafeString(imageBase64Str),
    };
    
    [self requestWithUrl:url
                  method:YcoreHTTPMethodPost
              parameters:param
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        NSString *content = responseObject[@"content"];
        NSDictionary *dic = nil;
        if (Ycore_ValidString(content))
            dic = [NSDictionary yc_dictionaryWithJsonString:content];
        
        NSString *cardName = nil;// 姓名
        NSString *cardNo = nil;// 身份证号
        NSString *issuedOrganization = nil;// 签发机关
        NSString *issuedAt = nil;// 签发日期
        NSString *expiredAt = nil;// 失效日期
        if (Ycore_ValidDictionary(dic)) {
            cardName = dic[@"name"];
            cardNo = dic[@"idNumber"];
            issuedOrganization = dic[@"issuedOrganization"];
            issuedAt = dic[@"issuedAt"];
            expiredAt = dic[@"expiredAt"];
        }
        
        if (success) success(cardName, cardNo, issuedOrganization, issuedAt, expiredAt);
    }
                 failure:failure];
}

- (void)detectSealWithImageBase64Str:(NSString *)imageBase64Str
                             success:(YBRequestGetText)success
                             failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].detectSealUrl;
    
    NSDictionary *param = @{
        @"imgBase64"    :   Ycore_SafeString(imageBase64Str),
    };
    
    [self requestWithUrl:url
                  method:YcoreHTTPMethodPost
              parameters:param
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        
        NSString *sealContent = responseObject[@"content"];
        if (Ycore_ValidString(sealContent)) {
            if (success) success(sealContent);
        }
        else if (failure) {
            YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"印章识别失败"];
            failure(error);
        }
        
    }
                 failure:failure];
}

- (void)detectTextWithImageBase64Str:(NSString *)imageBase64Str
                             success:(YBRequestGetText)success
                             failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].detectTextUrl;
    
    NSDictionary *param = @{
        @"imgBase64"    :   Ycore_SafeString(imageBase64Str),
    };
    
    [self requestWithUrl:url
                  method:YcoreHTTPMethodPost
              parameters:param
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:^(NSDictionary * _Nonnull responseObject) {
        
        NSString *sealContent = responseObject[@"content"];
        if (Ycore_ValidString(sealContent)) {
            if (success) success(sealContent);
        }
        else if (failure) {
            YCOBaseError *error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Null localizedDesc:@"文字识别失败"];
            failure(error);
        }
        
    }
                 failure:failure];
}

- (void)checkFaceWithImageBase64Str:(NSString *)imageBase64Str idCardNo:(NSString *)idCardNo idCardName:(NSString *)idCardName success:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].getFaceCheckUrl;
    
    NSDictionary *param = @{
        @"idCard"       :   Ycore_SafeString(idCardNo),
        @"name"         :   Ycore_SafeString(idCardName),
        @"imageBase64"    :   Ycore_SafeString(imageBase64Str),
    };
    
    [self requestWithUrl:url
                  method:YcoreHTTPMethodPost
              parameters:param
                encoding:ParameterEncodingJSONBody
                 headers:nil
                 success:success
                 failure:failure];
}

/**
 下载文件方法
 @param url 下载地址
 @param success 成功回调
 @param failure 失败回调
 */
- (void)downloadFileWithUrl:(NSString *)url
                    success:(YBRequestGetFile)success
                    failure:(YBRequestFailure)failure {
    if (!Ycore_ValidString(url)) {
        if (failure) failure([[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetFileError localizedDesc:@"下载地址为空"]);
        return;
    }
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDownloadTask *task = [session downloadTaskWithURL:[NSURL URLWithString:url] completionHandler:^(NSURL * _Nullable location, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            NSString *filePath = nil;
            YCOBaseError *err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetFileError];
            if (error) {
                err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetFileError localizedDesc:error.localizedDescription];;
            }
            if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
                NSHTTPURLResponse *res = (NSHTTPURLResponse *)response;
                if (res.statusCode == 200) {
                    
                    if (location) {
                        //拼接文件全路径
                        filePath = [YcoreCacheUtil getCacheFilePathWithUUID:[YcoreStringUtil uuidStr]];
                        
                        NSURL *toUrl = [NSURL fileURLWithPath:filePath];
                        if (toUrl) {
                            err = nil;
                            //迁移文件
                            NSError *moveError = nil;
                            [[NSFileManager defaultManager] moveItemAtURL:location toURL:[NSURL fileURLWithPath:filePath] error:&moveError];
                            if (moveError) err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetFileError localizedDesc:moveError.localizedDescription];
                        }
                        else {
                            error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetFileError localizedDesc:@"创建文件缓存地址失败"];
                        }
                    }
                    else {
                        err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_GetFileIsNullError];
                    }
                }
            }
            
            dispatch_async(dispatch_get_main_queue(), ^{
                if (err) {
                    if (failure) failure(err);
                }
                else if (success) {
                    success(filePath);
                }
            });
        }];
        [task resume];
    });
}

- (void)checkPrepareInfoOfRecordWithRecordType:(BOOL)isRTC
                                  locationCity:(NSString *)locationCity
                                       success:(YBRequestSuccess)success
                                       failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] checkPrepareInfoOfRecordUrl];
    NSString *recordTypeStr = (isRTC ? @"remote" : @"local");
    locationCity = [YcoreEncryptUtil urlEncodeForStr:locationCity];
    NSDictionary *param = @{
        @"city"         :   Ycore_SafeString(locationCity),
        @"recordTag"    :   Ycore_SafeString(recordTypeStr)
    };
    
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:param encoding:ParameterEncodingURL headers:nil success:success failure:failure];
}

- (void)getTransactionInfoWithBusinessKey:(NSString *)BusinessKey
                                  success:(YBRequestSuccess)success
                                  failure:(YBRequestFailure)failure {
    NSString *url = [YcoreConfiguration sharedInstance].getTransactionInfoUrl;
    url = [url stringByAppendingPathComponent:BusinessKey];
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:nil encoding:ParameterEncodingURL headers:nil success:success failure:failure];
}

- (void)downloadCertificatesImageListWithSuccess:(YBRequestSuccess)success
                                         failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] downloadCertificatesImageListUrl];
    url = [url stringByAppendingPathComponent:[YcoreUserManager sharedInstance].account];
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:nil encoding:ParameterEncodingURL headers:nil success:success failure:failure];
}

- (void)uploadCertificatesImage:(UIImage *)image
                        success:(YBRequestSuccess)success
                        failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] uploadcertificatesImageUrl];
    
    // 压缩图片，限制上传图片大小不超过4M
    [self uploadData:[image yc_compressToByte:4 * 1024 * 1024] url:url name:@"file" fileName:[YcoreStringUtil uuidStr] parameters:nil headrs:nil success:success failure:failure];
}

- (void)saveOrUpdateCertificatesInfoWithObjId:(NSString *)objId type:(YcoreCertificateType)type success:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] saveOrUpdateCertificateInfoUrl];
    NSString *account = [YcoreUserManager sharedInstance].account;
    NSString *typeStr = nil;
    switch (type) {
        case YcoreCertificateType_IdCardBack:
            typeStr = @"idCardBack";
            break;
        case YcoreCertificateType_IdCardFront:
            typeStr = @"idCardFront";
            break;
            
        default:
            typeStr = @"acquisitionCard";
            break;
    }
    
    url = [url stringByAppendingPathComponent:account];
    url = [url stringByAppendingPathComponent:typeStr];
    url = [url stringByAppendingPathComponent:objId];
    
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:nil encoding:ParameterEncodingURL headers:nil success:success failure:failure];
}

- (void)cutOutIdCardImageWithImage:(UIImage *)image isFront:(BOOL)isFront success:(YBRequestGetText)success failure:(YBRequestFailure)failure {
    // 压缩图片，限制识别图片大小不超过5M
    NSData *data = [image yc_compressToByte:5 * 1024 * 1024];
    NSLog(@"----- length OCR data == %ld", data.length);
    NSString *imageBase64Str = [data base64EncodedStringWithOptions:NSDataBase64EncodingEndLineWithLineFeed];
    NSLog(@"----- length base64 == %ld", imageBase64Str.length);
    NSString *url = [[YcoreConfiguration sharedInstance] cutOutIdcardUrl];
    NSDictionary *param = @{
        @"idCardSide" : isFront ? @"front" : @"back",
        @"imgbase64" : Ycore_SafeString(imageBase64Str),
    };
    [self requestWithUrl:url method:YcoreHTTPMethodPost parameters:param encoding:ParameterEncodingJSONBody headers:nil success:^(NSDictionary * _Nonnull responseObject) {
        if (success) success(responseObject[YcoreResponseContentKey]);
    } failure:failure];
}

- (void)uploadImageWithBase64Str:(NSString *)imageBase64Str objectId:(nonnull NSString *)objectId success:(nonnull YBRequestSuccess)success failure:(nonnull YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] uploadImageUrl];
    NSDictionary *param = @{
        @"fileBase" :  Ycore_SafeString(imageBase64Str),
        @"roomId"   :   Ycore_SafeString(objectId)
    };
    [self requestWithUrl:url method:YcoreHTTPMethodPost parameters:param encoding:ParameterEncodingJSONBody headers:nil success:success failure:failure];
}

- (void)getTipSpeechContent:(NSString *)url success:(nonnull YBRequestSuccess)success failure:(nonnull YBRequestFailure)failure {
    [self requestWithUrl:url method:YcoreHTTPMethodGet parameters:@{} encoding:ParameterEncodingJSONBody headers:nil success:success failure:failure];
}


- (void)getSyncScreenH5UrlWithType:(YcoreSyncSreenH5Type)type syncScreen:(BOOL)syncScreen insuranceNo:(NSString *)insuranceNo success:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    NSString *url = [[YcoreConfiguration sharedInstance] syncScreenH5Url];
    
    NSString *typeValue = nil;
    switch (type) {
        case YcoreSyncSreenH5Type_PDF:
            typeValue = @"pdf";
            break;
        case YcoreSyncSreenH5Type_Sign:
            typeValue = @"sign";
            break;
            
        default:
            break;
    }
    
    NSDictionary *param = @{
        @"type"             : Ycore_SafeString(typeValue),
        @"insuranceNo"      : Ycore_SafeString(insuranceNo),
        @"syncScreen"       : syncScreen ? @"true" : @"false",
    };
    
    [self requestWithUrl:url
                  method:YcoreHTTPMethodGet
              parameters:param
                encoding:ParameterEncodingURL
                 headers:nil
                 success:success
                 failure:failure];
}

#pragma mark — Private
/**
 上传文件方法
 @param data 上传文件
 @param url 上传地址
 @param parameters  请求参数
 @param headers 请求header参数
 @param success 成功回调
 @param failure 失败回调
 */
- (void)uploadData:(NSData *)data url:(NSString *)url name:(NSString *)name fileName:(NSString *)fileName parameters:(NSDictionary *)parameters headrs:(NSDictionary *)headers success:(YBRequestSuccess)success failure:(YBRequestFailure)failure {
    YcoreMultiPartFileHolder *fileHolder = [[YcoreMultiPartFileHolder alloc] initWithName:name fileName:fileName contentType:@"application/octet-stream" fileData:data];
    
    NSURLRequest *request = [self createMultipartRequestWith:url parameters:parameters fileHolder:fileHolder headers:headers];
    
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        [self dealResponse:response successCode:nil data:data error:error success:success failure:failure];
    }];
    
    [dataTask resume];
}


/**
 发起请求方法
 @param url 请求地址
 @param method  请求方法（post、get）
 @param parameters  请求参数
 @param encoding    参数编码方式
 @param headers 请求header参数
 @param success 成功回调
 @param failure 失败回调
 */
-(void)requestWithUrl:(NSString *)url
               method:(YcoreHTTPMethod)method
           parameters:(NSDictionary *)parameters
             encoding:(ParameterEncoding)encoding
              headers:(NSDictionary *)headers
              success:(YBRequestSuccess)success
              failure:(YBRequestFailure)failure {
    [self requestWithUrl:url method:method parameters:parameters encoding:encoding headers:headers successCode:nil success:success failure:failure];
}

/**
 发起请求方法
 @param url 请求地址
 @param method  请求方法（post、get）
 @param parameters  请求参数
 @param encoding    参数编码方式
 @param headers 请求header参数
 @param successCode 请求返回参数表示成功的code码
 @param success 成功回调
 @param failure 失败回调
 */
-(void)requestWithUrl:(NSString *)url
               method:(YcoreHTTPMethod)method
           parameters:(NSDictionary *)parameters
             encoding:(ParameterEncoding)encoding
              headers:(NSDictionary *)headers
          successCode:(NSDictionary *)successCode
              success:(YBRequestSuccess)success
              failure:(YBRequestFailure)failure {
    [self requestWithUrl:url method:method parameters:parameters encoding:encoding headers:headers successCode:successCode success:success failureContainResponse:^(NSURLResponse * _Nullable response, NSDictionary * _Nullable obj, YCOBaseError * _Nonnull error) {
        if (failure) failure(error);
    }];
}

/**
 发起请求方法
 @param url 请求地址
 @param method  请求方法（post、get）
 @param parameters  请求参数
 @param encoding    参数编码方式
 @param headers 请求header参数
 @param successCode 请求返回参数表示成功的code码，例如：@{@"code" : @[@"0", @"200"], @"result" : @"1"}
 @param success 成功回调
 @param failure 失败回调
 */
-(void)requestWithUrl:(NSString *)url
               method:(YcoreHTTPMethod)method
           parameters:(NSDictionary *)parameters
             encoding:(ParameterEncoding)encoding
              headers:(NSDictionary *)headers
          successCode:(NSDictionary *)successCode
              success:(YBRequestSuccess)success
failureContainResponse:(YBRequestFailureContainResponse)failure {
    NSURLRequest *request = [self createHttpRequestWith:url method:method parameters:parameters encoding:encoding headers:headers];
    NSURLSession *session = [NSURLSession sharedSession];
    NSURLSessionTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        [self dealResponse:response successCode:successCode data:data error:error success:success failureContainResponse:failure];
    }];
    
    [dataTask resume];
}

-(NSMutableURLRequest *)createHttpRequestWith:(NSString *)url
                                       method:(YcoreHTTPMethod)method
                                   parameters:(NSDictionary *)parameters
                                     encoding:(ParameterEncoding)encoding
                                      headers:(NSDictionary *)headers {
    NSURL *fullUrl = [self buildRequestUrlWithUrlStr:url andType:encoding andParam:parameters];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:fullUrl];
    request.cachePolicy = NSURLRequestReloadIgnoringCacheData;
    request.timeoutInterval = 30;
    ///处理http method
    switch (method) {
        case YcoreHTTPMethodGet:request.HTTPMethod = @"GET";break;
        case YcoreHTTPMethodPost:request.HTTPMethod = @"POST";break;
        case YcoreHTTPMethodPut:request.HTTPMethod = @"PUT";break;
        default:
            break;
    }
    
    ///处理header
    NSMutableDictionary *mHeaders = [NSMutableDictionary dictionaryWithDictionary:headers];
    if (Ycore_ValidString([YcoreUserManager sharedInstance].token)) {
        [mHeaders setObject:[YcoreUserManager sharedInstance].token forKey:YcoreHttpHeader_VcsTokenKey];
    }
    
    NSString *insureNo = [[NSUserDefaults standardUserDefaults] valueForKey:YcoreInsuranceNoKey];
    if (Ycore_ValidString(insureNo)) {
        [mHeaders setObject:insureNo forKey:YcoreHttpHeader_VcsInsuranceNo];
     }

    NSString *checkVersionUrl = [YcoreConfiguration sharedInstance].checkAppVersionUrl;
    if (![url containsString:checkVersionUrl]) {
        ///验证app版本的参数
        [mHeaders setObject:@"Ios" forKey:YcoreHttpHeader_VcsClientTypeKey];
        NSString *no = [NSString stringWithFormat:@"%@", @([YcoreConfiguration sharedInstance].appCheckVersionNo)];
        [mHeaders setObject:no forKey:YcoreHttpHeader_VcsClientVersionKey];
    }
    
    for (NSString *key in mHeaders) {
        [request setValue:mHeaders[key] forHTTPHeaderField:key];
    }
    
    ///处理parameters
    if(parameters != nil && parameters.count > 0){
        switch (encoding) {
            case ParameterEncodingURL:
                //将param拼接到url后面,前面已处理
                break;
            case ParameterEncodingJSONBody:{
                //将param转为json，放到body里
                NSData *data = [NSJSONSerialization dataWithJSONObject:parameters options:kNilOptions error:nil];
                request.HTTPBody = data;
                [request setValue:@"application/json" forHTTPHeaderField:@"Content-Type"];
                break;
            }
            case ParameterEncodingURLBody:{
                //将param转为url query的格式字符串，放到body里
                NSString *paramUrl = [self buildUrlParamWith:parameters];
                request.HTTPBody = [paramUrl dataUsingEncoding:NSUTF8StringEncoding];
                break;
            }
        }
    }
    return request;
}

- (NSMutableURLRequest *)createMultipartRequestWith:(NSString *)urlStr
                                        parameters:(NSDictionary *)parameters
                                         fileHolder:(YcoreMultiPartFileHolder *)fileHolder
                                           headers:(NSDictionary *)headers {
    NSURL *url = [NSURL URLWithString:urlStr];
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] initWithURL:url];
    request.HTTPMethod = @"POST";
    /** 设置http header */
    NSString *boundryStr = [YCOHttpManager generateBundaryStr];
    NSString *headerContentTypeStr = [NSString stringWithFormat:@"multipart/form-data; boundary=%@; charset=utf-8",boundryStr];
    [request setValue:headerContentTypeStr forHTTPHeaderField:@"Content-Type"];
    for (NSString *key in headers.allKeys) {
        [request setValue:headers[key] forHTTPHeaderField:key];
    }
    /** 根据multipart的规则构造body */
    NSMutableData *finalBodyData = [[NSMutableData alloc] init];
    NSMutableString *bodyStr = [[NSMutableString alloc] initWithFormat:@"--%@\r\n",boundryStr];
    for (NSString *key in parameters.allKeys) {
        [bodyStr appendString:[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"\r\n\r\n",key]];
        [bodyStr appendString:parameters[key]];
        [bodyStr appendString:[NSString stringWithFormat:@"\r\n--%@\r\n",boundryStr]];
    }
    
    [bodyStr appendString:[NSString stringWithFormat:@"Content-Disposition: form-data; name=\"%@\"; filename=\"%@\"\r\n",fileHolder.name,fileHolder.fileName]];
    [bodyStr appendString:[NSString stringWithFormat:@"Content-Type: %@\r\n\r\n",fileHolder.contentType]];
    
    [finalBodyData appendData: [bodyStr dataUsingEncoding:NSUTF8StringEncoding]];
    [finalBodyData appendData:fileHolder.fileData];
    NSString *endStr = [NSString stringWithFormat:@"\r\n--%@--\r\n",boundryStr];
    [finalBodyData appendData: [endStr dataUsingEncoding:NSUTF8StringEncoding]];
    request.HTTPBody = finalBodyData;
    return request;
}

-(NSURL *)buildRequestUrlWithUrlStr:(NSString *)urlStr andType:(ParameterEncoding)paramEncodingType andParam:(NSDictionary *)param {
    if(param == nil || param.count == 0){
        return [NSURL URLWithString:urlStr];
    }
    switch (paramEncodingType) {
        case ParameterEncodingURL:{
            NSString *paramUrl = [self buildUrlParamWith:param];
            NSString *fullStr = [NSString stringWithFormat:@"%@?%@",urlStr,paramUrl];
            return [NSURL URLWithString:fullStr];
        }
        default:
            return [NSURL URLWithString:urlStr];
    }
    return nil;
}

-(NSString *)buildUrlParamWith:(NSDictionary *)param {
    if(param.count == 0){ return @""; }
    NSMutableArray *keyValueArray = [[NSMutableArray alloc] init];
    for (NSString *key in param.allKeys) {
        if(key.length == 0){ continue; }
        [keyValueArray addObject:[NSString stringWithFormat:@"%@=%@",key,param[key]]];
    }
    return [keyValueArray componentsJoinedByString:@"&"];
}

- (void)dealResponse:(NSURLResponse *)response
                data:(NSData *)data
               error:(NSError *)error
             success:(YBRequestSuccess)success
             failure:(YBRequestFailure)failure {
    [self dealResponse:response successCode:nil data:data error:error success:success failure:failure];
}

- (void)dealResponse:(NSURLResponse *)response
         successCode:(NSDictionary *)successCode
                data:(NSData *)data
               error:(NSError *)error
             success:(YBRequestSuccess)success
             failure:(YBRequestFailure)failure {
    [self dealResponse:response successCode:successCode data:data error:error success:success failureContainResponse:^(NSURLResponse * _Nullable response, NSDictionary * _Nullable obj, YCOBaseError * error) {
        if (failure) failure(error);
    }];
}

- (void)dealResponse:(NSURLResponse *)response
         successCode:(NSDictionary *)successCode
                data:(NSData *)data
               error:(NSError *)error
             success:(YBRequestSuccess)success
failureContainResponse:(YBRequestFailureContainResponse)failure {
    BOOL needUpdate = NO;
    NSDictionary *responseObj = nil;
    if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
        NSHTTPURLResponse *res = (NSHTTPURLResponse *)response;
        if (res.statusCode != 200 && failure) {
            dispatch_async(dispatch_get_main_queue(), ^{
                NSString *desc = [NSString stringWithFormat:@"请求失败（code=%ld）", res.statusCode];
                YcLogError(@"1接口调用失败：url == %@，code == %ld， desc == %@", res.URL.absoluteString, res.statusCode, desc);
                failure(response, nil, [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_RequestEstablishmentError localizedDesc:desc]);
            });
            return;
        }
    }
    if (error == nil) {
        NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingMutableLeaves error:&error];
        if (error == nil) {
            responseObj = dic;
            if ([self isRequestSuccessWithResponseOjbect:dic successCode:successCode]) {
                YcLogInfo(@"接口调用成功：url == %@，content == %@", response.URL.absoluteString, [dic yy_modelToJSONString]);
                if (success){
                    dispatch_async(dispatch_get_main_queue(), ^{
                        success(dic);
                    });
                }
            }
            else {
                YcLogError(@"2接口调用失败：url == %@，content == %@", response.URL.absoluteString, [dic yy_modelToJSONString]);
                NSString *message = [self getRequestMessageWithResponseOjbect:dic];
                if([dic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeTokenExpired){
                    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreNeedReLoginNotification object:nil];
                }
                else if([dic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeAppNeedUpdate){
                    needUpdate = YES;
                }
                error = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_ResponseNoSuccessError localizedDesc:message];
            }
        }
    }
    
    if (error != nil && failure) {
         YCOBaseError *err = nil;
        if (![error isKindOfClass:[YCOBaseError class]]) {
            err = [[YCOBaseError alloc] initWithErrorType:YcoreBaseErrorType_Http_ResponseSerializationError localizedDesc:error.localizedDescription];
        }
        else {
            err = (YCOBaseError *)error;
        }
        dispatch_async(dispatch_get_main_queue(), ^{
            failure(response, responseObj, err);
            if (needUpdate) {
                [self updateAppVersion];
            }
        });
    }
}

/**
 根据返回结果判断请求是否成功
 @param responseOjbect  请求返回结果
 @param successCode 请求成功的参数key及对应的成功code码
 */
- (BOOL)isRequestSuccessWithResponseOjbect:(NSDictionary *)responseOjbect successCode:(NSDictionary *)successCode {
    __block BOOL result = NO;
    if ([responseOjbect isKindOfClass:[NSDictionary class]]) {
        ///请求成功的参数key及对应的成功code码
        if (!Ycore_ValidDictionary(successCode)) {
            successCode = @{
                @"code":@"0",
                @"result":@"01",
                @"success":@"true"
            };
        }
        
        [[successCode allKeys] enumerateObjectsUsingBlock:^(NSString * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            NSString *value = [NSString stringWithFormat:@"%@", responseOjbect[obj]];
            if (Ycore_ValidString(value)) {
                id standard = successCode[obj];
                if (([standard isKindOfClass:[NSString class]] && [value isEqualToString:standard]) ||
                    ([standard isKindOfClass:[NSArray class]] && [standard containsObject:value])) {
                    result = YES;
                    *stop = YES;
                }
            }
            
        }];
    }
    return result;
}

/**
 获取请求结果中的信息
 @param responseOjbect  请求返回结果
 */
- (NSString *)getRequestMessageWithResponseOjbect:(NSDictionary *)responseOjbect {
    __block NSString *message = @"网络请求失败";
    if ([responseOjbect isKindOfClass:[NSDictionary class]]) {
        NSArray *keys = @[@"message",
                          @"msg"];
        [keys enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            NSString *msg = responseOjbect[obj];
            if (Ycore_ValidString(msg)) {
                message = responseOjbect[obj];
                *stop = YES;
            }
        }];
    }
    else {
        message = @"返回数据格式错误";
    }
    return message;
}

-(NSString *)encryptAtPassword:(NSString *)passwd salt:(NSString *)saltStr {
    if (passwd == nil) { return @""; }
    NSString *md5PwdStr = [YcoreEncryptUtil strMD5String:passwd];
    NSString *saltPlusMd5Str  = [saltStr stringByAppendingString:md5PwdStr];
    NSString *finalStr = [YcoreEncryptUtil strMD5String:saltPlusMd5Str];
    return finalStr;
}

- (NSString *)currentDateStr{
    NSDate *currentDate = [NSDate date];//获取当前时间，日期
    NSDateFormatter *dateFormatter = [[NSDateFormatter alloc] init];// 创建一个时间格式化对象
    [dateFormatter setDateFormat:@"yyyy-MM-dd HH:mm"];//设定时间格式,这里可以设置成自己需要的格式
    NSString *dateString = [dateFormatter stringFromDate:currentDate];//将时间转化成字符串
    return dateString;
}



+ (NSString *)generateBundaryStr {
    return [NSString stringWithFormat:@"Boundary+%08X%08X", arc4random(), arc4random()];
}

@end
