//
//  YcoreGetProfileService.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreGetProfileService.h"
#import "YcoreCmsConst.h"
#import "YcoreHttpManager.h"
#import "YcoreCmsResponseObject.h"
#import "YcLogTool.h"
@interface YcoreGetProfileService ()

/** 请求重试次数 */
@property(nonatomic,assign)NSInteger retryTimes;

@end

@implementation YcoreGetProfileService

-(instancetype)initWithUploadObject:(YcoreUploadObject *)uploadObject {
    self = [super initWithUploadObject:uploadObject];
    if(self != nil){
        _retryTimes = RequestMaxRetyTime;
    }
    return self;
}

-(void)getProfileWithUploadId:(NSString *)uploadId {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        weakSelf.retryTimes -= 1;
        YcLogInfo(@"getProfileWithUploadId:begin:uploadId=%@",uploadId);
        NSString *url = [NSString stringWithFormat:@"%@/rbu/%@/%@/profile?uploadId=%@",self.uploadObject.baseUrl,self.uploadObject.bucketName,self.uploadObject.objectId,uploadId];
        NSMutableURLRequest *request = [YcoreHttpManager createHttpRequestWith:url
                                                                        method:YcoreHTTPMethodGet
                                                                    parameters:nil
                                                                      encoding:ParameterEncodingURL
                                                                       headers:@{CmsHeader_TokenKey:self.cmsToken}];
        request.timeoutInterval = 120;
        NSURLSession *session = [YcoreHttpManager shareInstance].cmsSession;
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if(error == nil){
                YcoreCmsResponseObject *cmsResponse = [YcoreCmsResponseObject createFromResponseObject:data];
                if(cmsResponse != nil){
                    if(cmsResponse.code == YcoreCmsResponseCodeProfileNotExist){
                        YcLogError(@"getProfileWithUploadId:failed:404profileNotExist,code=%d,msg=%@",cmsResponse.code,cmsResponse.message);
                        [weakSelf.delegate getProfileFailedWithProfileNotExist];
                    }else if(cmsResponse.code == YcoreCmsResponseCodeSuccess){
                        weakSelf.retryTimes = RequestMaxRetyTime;//请求成功,重置重试次数
                        NSString *completeState = [cmsResponse.content objectForKey:CmsContent_BlockCompleteKey];
                        if([completeState isEqualToString:@"yes"]){//已经传完了
                            YcLogInfo(@"getProfileWithUploadId:success:completeState=yes");
                            [weakSelf.delegate getProfileSuccessWithAllBlockFinished];
                            return ;
                        }
                        NSString *blockState = nil;
                        id blockStateObj = [cmsResponse.content objectForKey:CmsContent_BlockStateKey];
                        if([blockStateObj isKindOfClass:[NSString class]]){
                            blockState = (NSString *)blockStateObj;
                        }else{
                            blockState = nil;
                        }
                        if(blockState == nil){
                            NSString *errMsg = @"请稍后重试:获取块状态失败";
                            YcLogError(@"getProfileWithUploadId:failed:blockState=nil");
                            [weakSelf.delegate getProfileFailedWithMsg:errMsg];
                            return ;
                        }
                        if(![weakSelf checkBlockStateStrOneZero:blockState]){//校验不通过，返回
                            NSString *errMsg = @"请稍后重试:无效的块状态";
                            YcLogError(@"getProfileWithUploadId:failed:blockState不符合格式=%@",blockState);
                            [weakSelf.delegate getProfileFailedWithMsg:errMsg];
                            return ;
                        }
                        weakSelf.retryTimes = RequestMaxRetyTime;
                        NSMutableArray *blockStateArray = [weakSelf getBlockStateFromOneZeroStr:blockState];
                        [weakSelf.delegate getProfileSuccessWithBlockStateList:blockStateArray];
                        YcLogInfo(@"getProfileWithUploadId:success:blockState=%@",blockState);
                    }else if(cmsResponse.code == YcoreCmsResponseCodeCMSTokenExpire){///cmstoken过期，申请并重试
                        if(weakSelf.retryTimes > 0){
                            YcLogError(@"getProfileWithUploadId:failed:cmstoken超时,剩余重试次数%ld",(long)weakSelf.retryTimes);
                            [weakSelf.cmsTokenProvider getCmsTokenWithComleteBlock:^(NSString *cmsToken, NSError *err) {
                                if(err != nil || cmsToken == nil || [cmsToken isEqualToString:@""]){
                                    NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,获取上传Token失败"];
                                    YcLogError(@"getProfileWithUploadId:failed:获取cmstoken失败");
                                    [weakSelf.delegate getProfileFailedWithMsg:errMsg];
                                    return ;
                                }
                                YcLogError(@"getProfileWithUploadId:failed:获取cmstoken成功");
                                [[NSNotificationCenter defaultCenter] postNotificationName:YcoreCmsGetNewCmsTokenNotification object:cmsToken];
                                weakSelf.cmsToken = cmsToken;
                                [weakSelf getProfileWithUploadId:uploadId];
                            }];
                        }else{
                            NSString *errMsg = @"请稍后重试,获取上传Token失败(getprofile)";
                            YcLogError(@"getProfileWithUploadId:failed:获取cmstoken已达到最大重试次数");
                            [weakSelf.delegate getProfileFailedWithMsg:errMsg];
                        }
                    }else{
                        NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,getprofile失败,code:%d,msg:%@",cmsResponse.code,cmsResponse.message];
                        YcLogError(@"getProfileWithUploadId:failed:code=%d,msg=%@",cmsResponse.code,cmsResponse.message);
                        [weakSelf.delegate getProfileFailedWithMsg:errMsg];
                    }
                }else{
                    NSString *errMsg = @"请稍后重试,getprofile:返回不是有效的JSON格式";
                    YcLogError(@"getProfileWithUploadId:failed:返回不是有效的JSON格式");
                    [weakSelf.delegate getProfileFailedWithMsg:errMsg];
                }
            }else{
                NSString *errMsg = [NSString stringWithFormat:@"请稍后重试,getprofile:%@",error.localizedDescription];
                YcLogError(@"getProfileWithUploadId:failed:%@",error.localizedDescription);
                [weakSelf.delegate getProfileFailedWithMsg:errMsg];
            }
        }];
        [dataTask resume];
    });
}


//检查服务器返回的是否为111110000这样的字符串
-(BOOL)checkBlockStateStrOneZero:(NSString *)blockState {
    if (blockState == nil) { return false;}
    NSString *regex = @"^[01]+$";
    NSPredicate *predicate = [NSPredicate predicateWithFormat:@"SELF MATCHES %@", regex];
    return [predicate evaluateWithObject:blockState];
}

-(NSMutableArray *)getBlockStateFromOneZeroStr:(NSString *)oneZeroStr {
    NSMutableArray *blockState = [[NSMutableArray alloc] init];
    if (oneZeroStr == nil) {
        return blockState;
    }
    
    for (int i=0; i<oneZeroStr.length; i++) {
        unichar cc = (unichar)[oneZeroStr characterAtIndex:i];
        if (cc == '1') {
            [blockState addObject:@(1)];
        }else{
            [blockState addObject:@(0)];
        }
    }
    return blockState;
}

@end
