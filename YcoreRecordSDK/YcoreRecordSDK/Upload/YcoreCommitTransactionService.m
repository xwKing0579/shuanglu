//
//  YcoreCommitTransactionService.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/6/15.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreCommitTransactionService.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreUserManager.h"
#import <YYModel/YYModel.h>
#import "YcoreHttpManager.h"
#import "YcoreStringUtil.h"
#import "YcoreNotificationConfig.h"
#import "YcoreEncryptUtil.h"
#import "YCOCommonEnum.h"
#import "YcoreFileDAO.h"
#import "YcoreUserModel.h"
#import "YcoreConfiguration+URL.h"
#import "YCOHttpManager.h"

@implementation YcoreCommitTransactionService



-(void)commitTransaction:(YcoreTransactionBean *)transaction {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        NSString *baseUrl = [YcoreConfiguration sharedInstance].baseUrl;
        NSString *requestURLStr = [baseUrl stringByAppendingString:YcoreURL_CommitTransaction];
        NSString *vcsToken = [YcoreUserManager sharedInstance].token;
        NSDictionary *transactionInfo = [weakSelf getUploadObjectInfoWithTransaction:transaction];
        NSMutableURLRequest *request = [YcoreHttpManager createHttpRequestWith:requestURLStr
                                                                        method:YcoreHTTPMethodPost
                                                                    parameters:transactionInfo
                                                                      encoding:ParameterEncodingJSONBody
                                                                       headers:@{YcoreHttpHeader_VcsTokenKey:vcsToken}];
        request.timeoutInterval = 120;
        NSURLSession *session = [YcoreHttpManager shareInstance].vcsSession;
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if(error != nil){
                [weakSelf handleErrWithMsg:error.localizedDescription];
            }else{
                NSError *err = nil;
                NSDictionary *responseDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&err];
                if(error != nil){
                    [weakSelf handleErrWithMsg:@"返回不是有效的json"];
                }else{
                    if([responseDic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeSuccess){
                        [weakSelf.delegate transactionCommitSuccess];
                    }else {
                        id msgObj = responseDic[YcoreResponseMsgKey];
                        NSString *msg = @"提交业务单失败";
                        if([msgObj isKindOfClass:[NSString class]]){
                            msg = (NSString *)msgObj;
                        }
                        [weakSelf handleErrWithMsg:msg];
                        
                        if([responseDic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeTokenExpired){
                            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreNeedReLoginNotification object:nil];
                        }
                    }
                }
            }
        }];
        [dataTask resume];
    });
}

-(void)handleErrWithMsg:(NSString *)msg {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf.delegate transactionCommitFailedWithMsg:msg];
    });
}


-(NSDictionary *)getUploadObjectInfoWithTransaction:(YcoreTransactionBean *)transaction {
    NSMutableDictionary *infoDic = [[NSMutableDictionary alloc] init];
    /** 投保单号 */
    NSString *insuranceNo = transaction.businessKey;
    /** 业务单id */
    NSString *transactionId = transaction.transactionId;
    /** 业务json */
    NSString *transMeta = @"";
    if(transaction.transactionMeta != nil && ![transaction.transactionMeta isEqualToString:@""]){
        transMeta = transaction.transactionMeta;
    }
    /**  cmslocation  josn字符串 */
    NSString *cmsLocationJsonStr = [YcoreUserManager sharedInstance].cmsLocationJsonStr;
    /** 用户id */
    NSString *userId = [YcoreUserManager sharedInstance].Id;
    /** 业务单提交地址 */
    NSString *commitUrl = [YcoreUserManager sharedInstance].vcsCommitUrl;
    NSString *clientInfo = Ycore_SafeString([[YcoreHttpManager getClientInfo] yy_modelToJSONString]);
    /** 驳回类型 */
    NSString *rejectType = @"";
    switch (transaction.rejectType) {
        case YcoreRejectTypeNormal:
            rejectType = YcoreRejectTypeNormalValue;
            break;
        case YcoreRejectTypePhoto:
            rejectType = YcoreRejectTypePhotoValue;
            break;
        case YcoreRejectTypeParameter:
            rejectType = YcoreRejectTypeParameterValue;
            break;
        default:
            break;
    }
    
    ///userdata
    NSString *account = [YcoreUserManager sharedInstance].account;
    NSString *userName = [YcoreUserManager sharedInstance].agentName;
    NSString *vcsToken = [YcoreUserManager sharedInstance].token;
    NSString *orgId = [YcoreUserManager sharedInstance].orgId;
    NSString *channelId = [YcoreUserManager sharedInstance].channelId;
    NSMutableDictionary *userData = [NSMutableDictionary dictionary];
    [userData setObject:Ycore_SafeString(account) forKey:@"account"];
    [userData setObject:Ycore_SafeString(userName) forKey:@"userName"];
    [userData setObject:Ycore_SafeString(vcsToken) forKey:@"vcsToken"];
    [userData setObject:Ycore_SafeString(orgId) forKey:@"orgId"];
    [userData setObject:Ycore_SafeString(channelId) forKey:@"channelId"];
    
    NSString *user =Ycore_SafeString([userData yy_modelToJSONString]);
    [infoDic setObject:user forKey:CmsHeader_UserData];
    
    [infoDic setObject:insuranceNo forKey:YcoreHttpHeader_CmsObjectMeta_InsuranceNo];
    [infoDic setObject:transactionId forKey:YcoreHttpHeader_CmsObjectMeta_TransactionId];
    [infoDic setObject:transMeta forKey:YcoreHttpHeader_CmsObjectMeta_Transaction];
    [infoDic setObject:cmsLocationJsonStr forKey:YcoreHttpHeader_CmsObjectMeta_CmsLocation];
    [infoDic setObject:userId forKey:YcoreHttpHeader_CmsObjectMeta_UserId];
    [infoDic setObject:[self getUrlEncodedStrWith:commitUrl] forKey:YcoreHttpHeader_CmsObjectMeta_CommitUrl];
    [infoDic setObject:clientInfo forKey:YcoreHttpHeader_CmsObjectMeta_ClientInfo];
    if(transaction.waitTransactionId != nil && ![transaction.waitTransactionId isEqualToString:@""]){
        [infoDic setObject:transaction.waitTransactionId forKey:YcoreHttpHeader_CmsObjectMeta_WaitTaskId];
    }
    if (Ycore_ValidString(rejectType)) [infoDic setObject:rejectType forKey:YcoreHttpHeader_CmsObjectMeta_RejectType];
    
    [infoDic setObject:[self getCurrentMillisecond] forKey:@"x-cms-object-meta-upload-user-time"];
    NSArray<YcoreFileBean *> *videoFiles = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId andFileType:YcoreFileTypeVideo];
    if(videoFiles.count > 0){
        [infoDic setObject:[NSString stringWithFormat:@"%d",(int)videoFiles.firstObject.isPlayedVoice] forKey:YcoreHttpHeader_CmsObjectMeta_EnableTipsVoice];
    }
    
    /** 如果是驳回的图片，那么还需要带上文件信息 */
    if(transaction.rejectType == YcoreRejectTypePhoto){
        NSArray <YcoreFileBean *> *allFiles = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
        NSMutableArray *fileIDArray = [[NSMutableArray alloc] init];
        for (YcoreFileBean *file in allFiles) {
            [fileIDArray addObject:file.fileId];
        }
        NSString *fileIdList = [fileIDArray componentsJoinedByString:@","];
        [infoDic setObject:fileIdList forKey:YcoreHttpHeader_CmsObjectMeta_FileList];
        [infoDic setObject:[NSString stringWithFormat:@"%lu",allFiles.count] forKey:YcoreHttpHeader_CmsObjectMeta_TotalFileCount];
        [infoDic setObject:@"PHOTO" forKey:YcoreHttpHeader_CmsObjectMeta_FileType];
    }
    
    return infoDic;
}

-(NSString *)getCurrentMillisecond {
    NSDate *currentDate = [NSDate date];
    NSTimeInterval seconds = [currentDate timeIntervalSince1970];
    long miliSeconds = (long)(seconds * 1000);
    return [NSString stringWithFormat:@"%ld",miliSeconds];
}

-(NSString *)getUrlEncodedStrWith:(NSString *)str {
    if(str == nil){ return @""; }
    return [YcoreEncryptUtil urlEncodeForStr:str];
}

@end
