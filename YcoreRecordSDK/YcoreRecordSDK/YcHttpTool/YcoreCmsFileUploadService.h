//
//  YcoreCmsFileUploadTask.h
//  YcHttpTool
//
//  Created by 苟欣 on 2018/1/2.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreCmsService.h"
#import "YcoreUploadObject.h"





/** 对外提供的信息输出 */
@protocol YcoreCmsFileUploadServiceDelegate <NSObject>
    /** 进度变化 */
-(void)fileUploadProgressChangedWithObjectId:(NSString *)objectId andCurrentSize:(int64_t)currentSize andTotalSize:(int64_t)totalSize;
/** 文件正在合并或等待合并 */
-(void)fileMergeWaitingWithObjectId:(NSString *)objectId;
/** 文件合并失败 */
-(void)fileMergeErrorWithObjectId:(NSString *)objectId andMsg:(NSString *)msg;

    /** 上传失败 */
-(void)fileUploadFailedWithObjectId:(NSString *)objectId andMsg:(NSString *)msg;
    /** 上传成功 */
-(void)fileUploadSuccessWithObjectId:(NSString *)objectId;

@end


/** 代表对某个文件的断点上传 */
@interface YcoreCmsFileUploadService : YcoreCmsService

@property (nonatomic,weak)id <YcoreCmsFileUploadServiceDelegate> delegate;

/** 开始上传 */
-(void)beginUpload;
/** 取消(停止)上传 */
-(void)cancelUpload;

@end
