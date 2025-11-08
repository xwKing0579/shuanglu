//
//  YcoreGetCmsTokenService.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/3.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreGetCmsTokenService.h"
#import "YcoreUserManager.h"
#import "YcoreConfiguration+URL.h"
#import "YcoreHttpManager.h"
#import "YcoreNotificationConfig.h"
#import "YcoreRecordSDKDef.h"
@implementation YcoreGetCmsTokenService

-(void)getCmsTokenWithComleteBlock:(YcoreCmsTokenProviderCompleteBlock)completeBlock {
    __weak typeof(self) weakSelf = self;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        NSString *userToken = [YcoreUserManager sharedInstance].token;
        NSString *baseUrl = [YcoreConfiguration sharedInstance].baseUrl;
        NSString *url = [baseUrl stringByAppendingPathComponent:YcoreURL_GetCmsToken];
        NSMutableURLRequest *request = [YcoreHttpManager createHttpRequestWith:url
                                                                        method:YcoreHTTPMethodGet
                                                                    parameters:nil
                                                                      encoding:ParameterEncodingURL
                                                                       headers:@{YcoreHttpHeader_VcsTokenKey:userToken}];
        NSURLSession *session = [YcoreHttpManager shareInstance].vcsSession;
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
            if(error == nil){
                NSError *err = nil;
                NSDictionary *dic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&err];
                if(err == nil){
                    NSInteger state = [[dic objectForKey:YcoreResponseCodeKey] integerValue];
                    if(state == YcoreResponseCodeSuccess){
                        NSString *cmsToken = [dic objectForKey:YcoreResponseContentKey];
                        if(cmsToken != nil && ![cmsToken isEqualToString:@""]){
                            completeBlock(cmsToken, nil);
                        }else{
                            NSError *error = [NSError errorWithDomain:NSCocoaErrorDomain code:-1001 userInfo:@{NSLocalizedDescriptionKey:@"cmsToken为空"}];
                            completeBlock(nil, error);
                        }
                    }else{
                        NSError *error = nil;
                        id msgObj = [dic objectForKey:YcoreResponseMsgKey];
                        if(msgObj != nil && [msgObj isKindOfClass:[NSString class]]){
                            error = [NSError errorWithDomain:NSCocoaErrorDomain code:-1001 userInfo:@{NSLocalizedDescriptionKey:(NSString *)msgObj}];
                        }else{
                            error = [NSError errorWithDomain:NSCocoaErrorDomain code:-1001 userInfo:@{NSLocalizedDescriptionKey:@"获取cmsToken失败"}];
                        }
                        completeBlock(nil, error);
                        if(state == YcoreResponseCodeTokenExpired){
                            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreNeedReLoginNotification object:nil];
                        }
                    }
                }else{
                    NSError *error = [NSError errorWithDomain:NSCocoaErrorDomain code:-1001 userInfo:@{NSLocalizedDescriptionKey:@"返回不是有效的json"}];
                    completeBlock(nil, error);
                }
            }else{
                completeBlock(nil,error);
            }
        }];
        [dataTask resume];
    });
}

@end
