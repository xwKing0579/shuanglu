//
//  YcoreUploadObject.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
/** 上传的对象 */
@interface YcoreUploadObject : NSObject
/** 基地址 */
@property(nonatomic,copy)NSString *baseUrl;
/** 上传文件的路径 */
@property(nonatomic,copy)NSString *filePath;
/** 上传到的bucket的名称 */
@property(nonatomic,copy)NSString *bucketName;
/** 上传文件的objectId */
@property(nonatomic,copy)NSString *objectId;
/** 一些额外的业务信息，会在merge时作为header传入 */
@property(nonatomic,strong)NSDictionary *objectMeta;
/** 文件是否加密 */
@property(nonatomic,assign)BOOL encrypt;

@end
