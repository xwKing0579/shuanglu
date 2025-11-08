//
//  YcoreHttpManager.m
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/4.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreHttpManager.h"
#import <sys/utsname.h>
#import <UIKit/UIKit.h>
#define YcHttpClientInfoKey @"client-info"
@implementation YcoreMultiPartFileHolder :NSObject

-(instancetype)initWithName:(NSString *)name fileName:(NSString *)fileName contentType:(NSString *)contentType fileData:(NSData *)fileData {
    self = [super init];
    if(self != nil){
        self.name = name;
        self.fileName = fileName;
        self.contentType = contentType;
        self.fileData = fileData;
    }
    return self;
}

@end


@interface YcoreHttpManager()<NSURLSessionDelegate>


@end



@implementation YcoreHttpManager

+(instancetype)shareInstance {
    static YcoreHttpManager *share = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        share = [[YcoreHttpManager alloc] init];
        share.cmsSession = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:share delegateQueue:nil];
        share.vcsSession = [NSURLSession sessionWithConfiguration:[NSURLSessionConfiguration defaultSessionConfiguration] delegate:share delegateQueue:nil];
    });
    return share;
}



+(NSMutableURLRequest *)createHttpRequestWith:(NSString *)url
                                       method:(YcoreHTTPMethod)method
                                   parameters:(NSDictionary *)parameters
                                     encoding:(ParameterEncoding)encoding
                                      headers:(NSDictionary *)headers {
    NSURL *fullUrl = [YcoreHttpManager buildRequestUrlWithUrlStr:url andType:encoding andParam:parameters];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:fullUrl];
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
    for (NSString *key in headers) {
        [request setValue:headers[key] forHTTPHeaderField:key];
        NSString *value = headers[key];
    }
    [request setValue:[YcoreHttpManager getClientInfoStr] forHTTPHeaderField:YcHttpClientInfoKey];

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
                NSString *paramUrl = [YcoreHttpManager buildUrlParamWith:parameters];
                request.HTTPBody = [paramUrl dataUsingEncoding:NSUTF8StringEncoding];
                break;
            }
        }
    }
    return request;
}

+(NSMutableURLRequest *)createMultipartRequestWith:(NSString *)urlStr
                                        parameters:(NSDictionary *)parameters
                                         fileHolder:(YcoreMultiPartFileHolder *)fileHolder
                                           headers:(NSDictionary *)headers {
    NSURL *url = [NSURL URLWithString:urlStr];
    NSMutableURLRequest *request = [[NSMutableURLRequest alloc] initWithURL:url];
    request.HTTPMethod = @"POST";
    /** 设置http header */
    NSString *boundryStr = [YcoreHttpManager generateBundaryStr];
    NSString *headerContentTypeStr = [NSString stringWithFormat:@"multipart/form-data; boundary=%@; charset=utf-8",boundryStr];
    [request setValue:headerContentTypeStr forHTTPHeaderField:@"Content-Type"];
    [request setValue:[YcoreHttpManager getClientInfoStr] forHTTPHeaderField:YcHttpClientInfoKey];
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


//+(void)sendRequestWith:(NSURLRequest *)request
//          successBlock:(YcHttpSuccessBlock)successBlock
//           failedBlock:(YcHttpFailedBlock)failedBlock {
//    NSURLSession *session = [NSURLSession sharedSession];
//    NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
//        if(error){
//            failedBlock(error);
//        }else{
//            successBlock(data);
//        }
//    }];
//    [dataTask resume];
//}

+(NSURL *)buildRequestUrlWithUrlStr:(NSString *)urlStr andType:(ParameterEncoding)paramEncodingType andParam:(NSDictionary *)param {
    if(param == nil || param.count == 0){
        return [NSURL URLWithString:urlStr];
    }
    switch (paramEncodingType) {
        case ParameterEncodingURL:{
            NSString *paramUrl = [YcoreHttpManager buildUrlParamWith:param];
            NSString *fullStr = [NSString stringWithFormat:@"%@?%@",urlStr,paramUrl];
            return [NSURL URLWithString:fullStr];
        }
        default:
            return [NSURL URLWithString:urlStr];
    }
    return nil;
}


+(NSString *)buildUrlParamWith:(NSDictionary *)param {
    if(param.count == 0){ return @""; }
    NSMutableArray *keyValueArray = [[NSMutableArray alloc] init];
    for (NSString *key in param.allKeys) {
        if(key.length == 0){ continue; }
        [keyValueArray addObject:[NSString stringWithFormat:@"%@=%@",key,param[key]]];
    }
    return [keyValueArray componentsJoinedByString:@"&"];
}


+(NSString *)generateBundaryStr {
    return [NSString stringWithFormat:@"Boundary+%08X%08X", arc4random(), arc4random()];
}

#pragma mark - nsurlsession delegate
-(void)URLSession:(NSURLSession *)session didReceiveChallenge:(NSURLAuthenticationChallenge *)challenge completionHandler:(void (^)(NSURLSessionAuthChallengeDisposition, NSURLCredential * _Nullable))completionHandler {
    if ([challenge.protectionSpace.authenticationMethod isEqualToString:NSURLAuthenticationMethodServerTrust]) {
        NSURLCredential *card = [[NSURLCredential alloc]initWithTrust:challenge.protectionSpace.serverTrust];
        completionHandler(NSURLSessionAuthChallengeUseCredential , card);
    }
}


/** 获取客户端信息 */
+(NSString *)getClientInfoStr {
    static NSString *clientInfo = nil;
    if(clientInfo == nil){
        /** 获取手机型号 */
        struct utsname systemInfo;
        uname(&systemInfo);
        NSString *deviceString = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];

        NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
        NSString *appName = [infoDictionary objectForKey:@"CFBundleDisplayName"];
        NSString *appVersion = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
        NSString *systemVersion = [UIDevice currentDevice].systemVersion;
        NSDictionary *dic =@{@"appVersion":appVersion == nil ? @"":appVersion,
                             @"company":appName == nil ? @"":appName,
                             @"phoneType":deviceString == nil ? @"":deviceString,
                             @"message":systemVersion == nil ? @"":systemVersion,
                             @"clientType":@"ycore_ios"};
        NSData *strData = [NSJSONSerialization dataWithJSONObject:dic options:kNilOptions error:nil];
        if(strData == nil){
            return @"";
        }
        NSString *infoStr = [[NSString alloc] initWithData:strData encoding:NSUTF8StringEncoding];
        if(infoStr == nil){
            return @"";
        }
        
//        NSString *charactersToEscape = @"?!@#$^&%*+,:;='\"`<>()[]{}/\\| ";
//        NSCharacterSet *allowedCharacters = [[NSCharacterSet characterSetWithCharactersInString:charactersToEscape] invertedSet];
//        clientInfo = [infoStr stringByAddingPercentEncodingWithAllowedCharacters:allowedCharacters];
        clientInfo = infoStr;
    }
    return clientInfo;
}

+ (NSDictionary *)getClientInfo {
    static NSDictionary *clientInfoDic = nil;
    if(clientInfoDic == nil){
        /** 获取手机型号 */
        struct utsname systemInfo;
        uname(&systemInfo);
        NSString *deviceString = [NSString stringWithCString:systemInfo.machine encoding:NSUTF8StringEncoding];

        NSDictionary *infoDictionary = [[NSBundle mainBundle] infoDictionary];
        NSString *appName = [infoDictionary objectForKey:@"CFBundleDisplayName"];
        NSString *appVersion = [infoDictionary objectForKey:@"CFBundleShortVersionString"];
        NSString *systemVersion = [UIDevice currentDevice].systemVersion;
        NSDictionary *dic =@{@"appVersion":appVersion == nil ? @"":appVersion,
                             @"company":appName == nil ? @"":appName,
                             @"phoneType":deviceString == nil ? @"":deviceString,
                             @"message":systemVersion == nil ? @"":systemVersion,
                             @"clientType":@"ycore_ios"};
        
        clientInfoDic = dic;
    }
    return clientInfoDic;
}


@end
