//
//  YcoreHttpManager.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/4.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum : NSUInteger {
    ParameterEncodingURL,
    ParameterEncodingJSONBody,
    ParameterEncodingURLBody
} ParameterEncoding;

typedef enum : NSUInteger {
    YcoreHTTPMethodGet,
    YcoreHTTPMethodPost,
    YcoreHTTPMethodPut
} YcoreHTTPMethod;

@interface YcoreMultiPartFileHolder :NSObject

-(instancetype)initWithName:(NSString *)name fileName:(NSString *)fileName contentType:(NSString *)contentType fileData:(NSData *)fileData;
@property(nonatomic,copy)NSString *name;
@property(nonatomic,copy)NSString *fileName;
@property(nonatomic,copy)NSString *contentType;
@property(nonatomic,strong)NSData *fileData;

@end



@interface YcoreHttpManager : NSObject

@property(nonatomic,strong)NSURLSession *cmsSession;
@property(nonatomic,strong)NSURLSession *vcsSession;
+(instancetype)shareInstance;

+(NSMutableURLRequest *)createHttpRequestWith:(NSString *)url
                                       method:(YcoreHTTPMethod)method
                                   parameters:(NSDictionary *)parameters
                                     encoding:(ParameterEncoding)encoding
                                      headers:(NSDictionary *)headers;

+(NSMutableURLRequest *)createMultipartRequestWith:(NSString *)urlStr
                                        parameters:(NSDictionary *)parameters//一定要是string:string
                                        fileHolder:(YcoreMultiPartFileHolder *)fileHolder
                                           headers:(NSDictionary *)headers;

+(NSString *)getClientInfoStr ;

+(NSDictionary *)getClientInfo;

@end
