//
//  YcoreBaseService.m
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/4.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import "YcoreBaseRequest.h"
#import "NSObject+YcAdd.h"
#import "YcoreNotificationConfig.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreStringUtil.h"
#import "YcoreDeviceUtil.h"
#import "YCOHttpManager.h"

@interface YcoreBaseRequest ()

@property (nonatomic,strong) NSURLSessionDataTask *task;

@end

@implementation YcoreBaseRequest

#pragma mark — Request and Response Information
/** 是否正在请求 */
-(BOOL)isExciting {
    if (self.task) {
        return self.task.state == NSURLSessionTaskStateRunning;
    }
    return NO;
}


#pragma mark — Request action
-(void)requestWithCompletion:(YcoreRequestBlock)completion {
    
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        
        __block NSError *err = nil;
        NSString *url = [self requestUrl];
        if (!Ycore_ValidString(url)) {
            err = [[self class] errorWithCode:100 localizedDescription:@"请求地址为空"];
            if (completion) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    completion(err, nil);
                });
            }
        }
        else {
            
            NSMutableURLRequest *request = [self getRequest];
            
            NSURLSession *session = [YcoreHttpManager shareInstance].vcsSession;
            NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
                id responseObject = nil;
                BOOL tokenExpired = NO;
                BOOL needUpdate = NO;
                if (error) {
                    err = error;
                }
                else {
                    NSDictionary *responseDic = [NSJSONSerialization JSONObjectWithData:data options:NSJSONReadingAllowFragments error:&err];
                    if (err == nil) {
                        if (![responseDic isKindOfClass:[NSDictionary class]]) {
                            err = [[self class] errorWithCode:100 localizedDescription:@"返回数据格式错误"];
                        }
                        ///token失效，重新登录
                        else if ([responseDic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeTokenExpired) {
                            tokenExpired = YES;
                            err = [[self class] errorWithCode:0 localizedDescription:@"token失效，请重新登录"];
                        }
                        ///需要更新app版本
                        else if ([responseDic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeAppNeedUpdate) {
                            needUpdate = YES;
                            err = [[self class] errorWithCode:0 localizedDescription:@"请下载最新版本app"];
                        }
                        else if ([responseDic[YcoreResponseCodeKey] integerValue] == YcoreResponseCodeSuccess) {
                            responseObject = responseDic[@"content"];
                        }
                        else {
                            NSString *message = responseDic[@"message"];
                            if (!Ycore_ValidString(message)) message = @"请求结果错误";
                            err = [[self class] errorWithCode:100 localizedDescription:message];
                        }
                    }
                }
                
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (completion) completion(err, responseObject);
                    if (tokenExpired) [[NSNotificationCenter defaultCenter] postNotificationName:YcoreNeedReLoginNotification object:nil];
                    if (needUpdate) {
                        [[YCOHttpManager sharedInstance] updateAppVersion];
                    }
                });
            }];
            
            [dataTask resume];
            
            self.task = dataTask;
        }
        
    });
}

-(void)cancel {
    if (self.task && self.task.state == NSURLSessionTaskStateRunning) {
        [self.task cancel];
    }
}

#pragma mark — Subclass Override
-(NSString *)requestUrl {
    return nil;
}

-(NSDictionary *)paramter {
    return nil;
}

-(NSDictionary *)headers {
    return nil;
}

-(YcoreHTTPMethod)requestMethod {
    return YcoreHTTPMethodGet;
}

-(ParameterEncoding)parameterEncoding {
    return ParameterEncodingURL;
}

-(NSTimeInterval)timeoutInterval {
    return 30;
}

- (NSData *)formData {
    return nil;
}

#pragma mark — Private
- (NSMutableURLRequest *)getRequest {
    
    NSMutableURLRequest *request = nil;
    
    ///请求地址
    NSString *url = [self requestUrl];
    
    ///请求方法
    YcoreHTTPMethod method = [self requestMethod];
    
    ///参数编码方式
    ParameterEncoding encoding = [self parameterEncoding];
    
    ///请求参数
    NSDictionary *param = [self paramter];
    
    ///请求header参数
    NSMutableDictionary *headers = [NSMutableDictionary dictionaryWithDictionary:[self headers]];
    NSString *userToken = [YcoreUserManager sharedInstance].token;
    if (Ycore_ValidString(userToken)) {
        [headers setObject:userToken forKey:YcoreHttpHeader_VcsTokenKey];
    }
    [headers setObject:@"Ios" forKey:YcoreHttpHeader_VcsClientTypeKey];
    NSString *no = [NSString stringWithFormat:@"%@", @([YcoreConfiguration sharedInstance].appCheckVersionNo)];
    [headers setObject:no forKey:YcoreHttpHeader_VcsClientVersionKey];
    
    ///上传数据
    NSData *formData = [self formData];
    
    if (formData) {
        YcoreMultiPartFileHolder *fileholder = [[YcoreMultiPartFileHolder alloc] initWithName:@"file" fileName:[YcoreStringUtil uuidStr] contentType:@"application/octet-stream" fileData:formData];
        
        request = [YcoreHttpManager createMultipartRequestWith:url
                                                    parameters:param
                                                    fileHolder:fileholder
                                                       headers:headers];
    }
    else {
        request = [YcoreHttpManager createHttpRequestWith:url
                                                   method:method
                                               parameters:param
                                                 encoding:encoding
                                                  headers:headers];
    }
    
    ///请求超时时间
    request.timeoutInterval = [self timeoutInterval];
    
    return request;
}

@end
