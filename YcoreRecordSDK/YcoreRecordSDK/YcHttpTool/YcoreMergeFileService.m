//
//  YcoreMergeFileService.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreMergeFileService.h"
#import "YcoreCmsConst.h"
#import "YcoreHttpManager.h"
#import "YcoreCmsResponseObject.h"
#import "YcLogTool.h"
@interface YcoreMergeFileService ()

/** 请求重试次数 */
@property(nonatomic,assign)NSInteger retryTimes;

@end

@implementation YcoreMergeFileService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super initWithUploadObject:uploadObject];
    if(self != nil){
        _retryTimes = RequestMaxRetyTime;
    }
    return self;
}


-(void)sendMergeRequest {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        weakSelf.retryTimes -= 1;
        YcLogInfo(@"sendMergeRequest:begin");
        /** 创建url */
        NSString *uploadId = [[NSUserDefaults standardUserDefaults] stringForKey:weakSelf.uploadObject.objectId];
        NSString *url = [NSString stringWithFormat:@"%@/rbu/%@/%@/merge?uploadId=%@",weakSelf.uploadObject.baseUrl,weakSelf.uploadObject.bucketName,weakSelf.uploadObject.objectId,uploadId];
        if(weakSelf.uploadObject.encrypt == YES){
            url = [NSString stringWithFormat:@"%@&isEncrypt=true",url];
        }
        /** 构造header */
        NSMutableDictionary *headers = [[NSMutableDictionary alloc] init];
        if(weakSelf.uploadObject.objectMeta != nil && weakSelf.uploadObject.objectMeta.count > 0){
            headers = [weakSelf.uploadObject.objectMeta mutableCopy];
        }
        NSLog(@"headers = %@",headers);
//        [headers setObject:weakSelf.cmsToken forKey:CmsHeader_TokenKey];
        [headers setObject:[weakSelf getCurrentMillisecond] forKey:CmsHeader_FileUploadTime];
        /** 创建request */
        NSMutableURLRequest *request = [YcoreHttpManager createHttpRequestWith:url
                                                                        method:YcoreHTTPMethodPost
                                                                    parameters:headers
                                                                      encoding:ParameterEncodingJSONBody
                                                                       headers:@{CmsHeader_TokenKey:weakSelf.cmsToken}];

        request.timeoutInterval = 120;
        /** 发起请求 */
        NSURLSession *session = [YcoreHttpManager shareInstance].cmsSession;
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if(error == nil){
                YcoreCmsResponseObject *cmsResponse = [YcoreCmsResponseObject createFromResponseObject:data];
                if(cmsResponse != nil){
                    if(cmsResponse.code == YcoreCmsResponseCodeSuccess){///返回成功，去查询merge状态
                        weakSelf.retryTimes = RequestMaxRetyTime;
                        YcLogError(@"sendMergeRequest:success");
                        [weakSelf.delegate sendMergeRequestSuccess];
                    }else if( cmsResponse.code == YcoreCmsResponseCodeMergeProfileNotExist){
                        weakSelf.retryTimes = RequestMaxRetyTime;
                        YcLogError(@"sendMergeRequest:failed:mergeProfileNotExist902");
                        [weakSelf.delegate sendMergeRequestFailedWithProfileNotExist];
                    }else if(cmsResponse.code == YcoreCmsResponseCodeCMSTokenExpire){
                        if(weakSelf.retryTimes > 0){
                            YcLogError(@"sendMergeRequest:failed:cmstoken超时,剩余重试次数%ld",(long)weakSelf.retryTimes);
                            [weakSelf.cmsTokenProvider getCmsTokenWithComleteBlock:^(NSString *cmsToken, NSError *err) {
                                if(err != nil || cmsToken == nil || [cmsToken isEqualToString:@""]){
                                    YcLogError(@"sendMergeRequest:failed:获取cmstoken失败(merge)");
                                    NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,获取上传Token失败"];
                                    [weakSelf.delegate sendMergeRequestFailedWithMsg:errMsg];
                                    return ;
                                }
                                YcLogError(@"sendMergeRequest:failed:获取cmstoken成功");
                                [[NSNotificationCenter defaultCenter] postNotificationName:YcoreCmsGetNewCmsTokenNotification object:cmsToken];
                                weakSelf.cmsToken = cmsToken;
                                [weakSelf sendMergeRequest];
                            }];
                        }else{
                            NSString *errMsg = @"请稍后重试,获取上传Token失败(merge)";
                            YcLogError(@"sendMergeRequest:failed:获取cmstoken已达到最大重试次数");
                            [weakSelf failedWithMsg:errMsg];
                        }
                    }else{
                        NSString *str = [NSString stringWithFormat:@"错误码(merge)%d:%@",cmsResponse.code,cmsResponse.message];
                        YcLogError(@"sendMergeRequest:failed:%@",str);
                        [weakSelf failedWithMsg:str];
                    }
                }else{
                    YcLogError(@"sendMergeRequest:failed:返回不是有效的JSON格式");
                    [weakSelf failedWithMsg:@"返回不是有效的JSON格式"];
                }
            }else{
                NSString *msg = [NSString stringWithFormat:@"请稍后重试(merge):%@",error.localizedDescription];
                YcLogError(@"sendMergeRequest:failed:%@",error.localizedDescription);
                [weakSelf failedWithMsg:msg];
            }
        }];
        [dataTask resume];
    });
}


-(void)failedWithMsg:(NSString *)msg {
    [_delegate sendMergeRequestFailedWithMsg:msg];
}

-(NSString *)getCurrentMillisecond {
    NSDate *currentDate = [NSDate date];
    NSTimeInterval seconds = [currentDate timeIntervalSince1970];
    long miliSeconds = (long)(seconds * 1000);
    return [NSString stringWithFormat:@"%ld",miliSeconds];
}


@end
