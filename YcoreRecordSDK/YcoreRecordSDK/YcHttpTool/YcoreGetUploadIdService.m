//
//  YcoreGetUploadIdService.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreGetUploadIdService.h"
#import "YcoreCmsConst.h"
#import "YcoreHttpManager.h"
#import "YcoreCmsResponseObject.h"
#import "YcLogTool.h"

@interface YcoreGetUploadIdService ()

/** 请求重试次数 */
@property(nonatomic,assign)NSInteger retryTimes;

@end



@implementation YcoreGetUploadIdService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super initWithUploadObject:uploadObject];
    if(self != nil){
        _retryTimes = RequestMaxRetyTime;
    }
    return self;
}


/** 获取uploadId */
-(void)getUploadIdWithFileSize:(int64_t)fileSize andChunkCount:(int)chunkCount {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        weakSelf.retryTimes -= 1;
        YcLogInfo(@"getUploadIdWithFileSize:begin:fileSize=%lld,chunkCount=%d",fileSize,chunkCount);
//        NSString *url = [NSString stringWithFormat:@"%@/rbu/%@/%@/uploads?file-size=%lld",self.uploadObject.baseUrl,self.uploadObject.bucketName,self.uploadObject.objectId,fileSize];
          NSString *url = [NSString stringWithFormat:@"%@/rbu/%@/%@/uploads",self.uploadObject.baseUrl,self.uploadObject.bucketName,self.uploadObject.objectId];
        NSLog(@"vfdgdfgdgd");
        NSMutableURLRequest *request = [YcoreHttpManager createHttpRequestWith:url
                                                                        method:YcoreHTTPMethodGet
                                                                    parameters:nil
                                                                      encoding:ParameterEncodingURL
                                                                       headers:@{CmsHeader_TokenKey:self.cmsToken,
                                                                                 CmsHeader_BlockCountKey:[NSString stringWithFormat:@"%d",chunkCount],
                                                                                 @"file-size":[NSString stringWithFormat:@"%lld",fileSize]}];
        
        NSURLSession *session = [YcoreHttpManager shareInstance].cmsSession;
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if(error == nil){
                YcoreCmsResponseObject *cmsResponse = [YcoreCmsResponseObject createFromResponseObject:data];
                if(cmsResponse != nil){
                    if(cmsResponse.code == YcoreCmsResponseCodeSuccess){
                        weakSelf.retryTimes = RequestMaxRetyTime;//请求成功,重置重试次数
                        NSString *uploadId = cmsResponse.content[@"uploadId"];
                        [[NSUserDefaults standardUserDefaults] setObject:uploadId forKey:self.uploadObject.objectId];
                        [weakSelf.delegate getUploadIdWithResponseCode:YcoreCmsResponseCodeSuccess andData:uploadId];
                        YcLogInfo(@"getUploadIdWithFileSize:success:uploadId=%@",uploadId);
                    }else if(cmsResponse.code == YcoreCmsResponseCodeCMSTokenExpire){///cmstoken过期，申请并重试
                        if(weakSelf.retryTimes > 0){
                            YcLogInfo(@"getUploadIdWithFileSize:failed:cmstoken超时,剩余重试次数%ld",(long)weakSelf.retryTimes);
                            [weakSelf.cmsTokenProvider getCmsTokenWithComleteBlock:^(NSString *cmsToken, NSError *err) {
                                if(err != nil || cmsToken == nil || [cmsToken isEqualToString:@""]){
                                    NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,获取上传Token失败"];
                                    YcLogError(@"getUploadIdWithFileSize:failed:获取cmstoken失败");
                                    [weakSelf.delegate getUploadIdFailedWithMsg:errMsg];
                                    return ;
                                }
                                YcLogError(@"getUploadIdWithFileSize:failed:获取cmstoken成功");
                                [[NSNotificationCenter defaultCenter] postNotificationName:YcoreCmsGetNewCmsTokenNotification object:cmsToken];
                                weakSelf.cmsToken = cmsToken;
                                [weakSelf getUploadIdWithFileSize:fileSize andChunkCount:chunkCount];
                            }];
                        }else{
                            NSString *errMsg = @"请稍后重试,获取上传Token失败(getuploadid)";
                            YcLogError(@"getUploadIdWithFileSize:failed:getuploadid已达到最大重试次数");
                            [weakSelf.delegate getUploadIdFailedWithMsg:errMsg];
                        }
                    }else{
                        NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,获取uploadid失败,code:%d,msg:%@",cmsResponse.code,cmsResponse.message];
                        YcLogError(@"getUploadIdWithFileSize:failed:code=%d,msg=%@",cmsResponse.code,cmsResponse.message);
                        [weakSelf.delegate getUploadIdFailedWithMsg:errMsg];
                    }
                }else{
                    NSString *errMsg = @"请稍后重试,getuploadid:返回不是有效的JSON格式";
                    YcLogError(@"getUploadIdWithFileSize:failed:返回不是有效的JSON格式");
                    [weakSelf.delegate getUploadIdFailedWithMsg:errMsg];
                }
            }else{
                NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,getuploadid:%@",error.localizedDescription];
                YcLogError(@"getUploadIdWithFileSize:failed:%@",error.localizedDescription);
                [weakSelf.delegate getUploadIdFailedWithMsg:errMsg];
            }
        }];
        [dataTask resume];
    });
}

@end
