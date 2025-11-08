//
//  YcoreGetMergeStateService.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreGetMergeStateService.h"
#import "YcoreCmsConst.h"
#import "YcoreHttpManager.h"
#import "YcoreCmsResponseObject.h"
#import "YcLogTool.h"
#import "YcoreDateUtil.h"

@interface YcoreGetMergeStateService ()

/** 请求重试次数 */
@property(nonatomic,assign)NSInteger retryTimes;

@end

@implementation YcoreGetMergeStateService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super initWithUploadObject:uploadObject];
    if(self != nil){
        _retryTimes = RequestMaxRetyTime;
    }
    return self;
}


-(void)getMergeState {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        weakSelf.retryTimes -= 1;
        
        NSString *uploadId = [[NSUserDefaults standardUserDefaults] stringForKey:self.uploadObject.objectId];
        NSString *url = [NSString stringWithFormat:@"%@/rbu/%@/%@/merge/%@",self.uploadObject.baseUrl,self.uploadObject.bucketName,self.uploadObject.objectId,uploadId];
        NSString *commitUrl = [self.uploadObject.objectMeta objectForKey:CmsHeader_CommitUrl];
        NSString *notNullCommitUrl = commitUrl == nil ? @"":commitUrl;
        NSMutableURLRequest *request = [YcoreHttpManager createHttpRequestWith:url
                                                                        method:YcoreHTTPMethodGet
                                                                    parameters:nil
                                                                      encoding:ParameterEncodingURL
                                                                       headers:@{CmsHeader_TokenKey:self.cmsToken,CmsHeader_CommitUrl:notNullCommitUrl}];
        
        YcLogInfo(@"getMergeState:begin:commitUrl=%@",notNullCommitUrl);
        NSURLSession *session = [YcoreHttpManager shareInstance].cmsSession;
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if(error == nil){
                NSError *error = nil;
                NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&error];
                if(error == nil){
                    NSInteger state = [[dic objectForKey:@"code"] integerValue];
                    if(state == 0){
                        if([dic[@"content"] isKindOfClass:[NSString class]]){
                            NSString *result = dic[@"content"];
                            if([result isEqualToString:@"SUCCESS"]){
                                YcLogError(@"getMergeState:success:合并文件成功");
                                [weakSelf.delegate mergeSuccess];
                            }else if([result isEqualToString:@"FAILED"]){
                                YcLogError(@"getMergeState:failed:文件合并失败");
                                [weakSelf.delegate mergeError:@"文件合并失败"];
                            }else if([result isEqualToString:@"WAITING"] || [result isEqualToString:@"RUNNING"]){
                                YcLogError(@"getMergeState:failed:WAITING");
                                [weakSelf.delegate mergeWaiting];
                                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_global_queue(0, 0), ^{
                                    [weakSelf getMergeState];
                                });
                            } else if ([result isEqualToString:@"WAITING_UP"]) {///待上传完毕
                                [weakSelf failedWithMsg:@"待上传完毕"];
                            }
                            else{
                                YcLogError(@"getMergeState:failed:合并文件未知状态");
                                [weakSelf.delegate mergeError:@"合并文件错误"];
                            }
                        }
                    }else{
                        id msgObject = dic[@"message"];
                        if([msgObject isKindOfClass:[NSString class]]){
                            NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,错误码(getMergeState):%ld,msg:%@",(long)state,(NSString *)msgObject];
                            YcLogError(@"getMergeState:failed:code=%ld,message=%@",state,(NSString *)msgObject);
                            [weakSelf.delegate mergeError:errMsg];
                        }else{
                            YcLogError(@"getMergeState:failed:code=%ld,message=null",state);
                            [weakSelf.delegate mergeError:[NSString stringWithFormat:@"获取mergestate失败,错误码:%ld",(long)state]];
                        }
                    }
                }else{
                    YcLogError(@"getMergeState:failed:返回不是有效的JSON格式");
                    [weakSelf failedWithMsg:@"返回不是有效的JSON格式(getmergestate)"];
                }
            }else{
                NSString *msg = [NSString stringWithFormat:@"请稍后重传(getMergeState):%@",error.localizedDescription];
                YcLogError(@"getMergeState:failed:%@",error.localizedDescription);
                [weakSelf failedWithMsg:msg];
            }
        }];
        [dataTask resume];
    });
}

-(void)failedWithMsg:(NSString *)msg {
    [_delegate getMergeStateFailedWithMsg:msg];
}


@end
