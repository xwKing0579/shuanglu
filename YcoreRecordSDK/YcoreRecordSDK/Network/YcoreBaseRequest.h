//
//  YcoreBaseService.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/4.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <YYModel.h>
#import "YcoreHttpManager.h"
#import "YcoreUserManager.h"
#import "YcoreRecordSDKDef.h"
#import "NSObject+YcAdd.h"
#import "YcoreConfiguration+URL.h"

typedef  void(^YcoreRequestBlock)(NSError * _Nullable error, id _Nullable responseObject);


@interface YcoreBaseRequest : NSObject

#pragma mark — Request and Response Information
/** 是否正在请求 */
-(BOOL)isExciting;


#pragma mark — Request action
/** 发起请求 */
-(void)requestWithCompletion:(YcoreRequestBlock _Nullable)completion;

/** 取消请求 */
-(void)cancel;

#pragma mark — Subclass Override
/** 请求路径 */
-(NSString *_Nonnull)requestUrl;

/** 请求参数 */
-(NSDictionary *_Nullable)paramter;

/** 请求headers参数 */
-(NSDictionary *_Nullable)headers;

/** 请求方法, 默认为get */
-(YcoreHTTPMethod)requestMethod;

/** 参数param编码方式，默认是 ParameterEncodingURL*/
-(ParameterEncoding)parameterEncoding;

/** 请求超时时间, 默认为30s */
-(NSTimeInterval)timeoutInterval;

/** 上传数据 */
-(NSData *)formData;

@end
