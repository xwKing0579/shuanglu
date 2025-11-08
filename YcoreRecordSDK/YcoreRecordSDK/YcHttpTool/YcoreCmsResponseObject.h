//
//  YcoreCmsResponseObject.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/3.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>

typedef enum : NSUInteger {
    /** 请求成功 */
    YcoreCmsResponseCodeSuccess = 0,
    /** 未知错误 */
    YcoreCmsResponseCodeUnkownErr = 1,
    /** 调用profile接口发现，profile找不到 */
    YcoreCmsResponseCodeProfileNotExist = 404,
    /** 服务器内部错误 */
    YcoreCmsResponseCodeServerErr = 500,
    /** FileTypeException */
    YcoreCmsResponseCodeFileTypeException = 501,
    /** cmstoken超时 */
    YcoreCmsResponseCodeCMSTokenExpire = 401,
    /** merge时发现profile不存在 */
    YcoreCmsResponseCodeMergeProfileNotExist = 902
    
} YcoreCmsResponseCode;


/** cms接口返回的对象 */
@interface YcoreCmsResponseObject : NSObject

@property (nonatomic,assign)int code;
@property (nonatomic,copy)NSString *message;
@property (nonatomic,strong)NSDictionary *content;

+(YcoreCmsResponseObject *)createFromResponseObject:(id)responseObject;

@end
