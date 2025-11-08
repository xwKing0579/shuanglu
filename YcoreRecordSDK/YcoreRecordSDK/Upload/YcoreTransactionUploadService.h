//
//  YcoreTransactionUploadService.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/3.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreTransactionBean.h"

@protocol YcoreTransactionUploadServiceDelegate <NSObject>

/** 业务单进度变化 */
-(void)transactionUploadProgressChangedWithTransactionId:(NSString *)transactionId andCurrentSize:(int64_t)currentSize andTotalSize:(int64_t)totalSize;
/** 业务单文件正在合并或等待合并 */
-(void)transactionUploadMergingWithTransactionId:(NSString *)transactionId;
/** 业务单上传失败 */
-(void)transactionUploadFailedWithTransactionId:(NSString *)transactionId andMsg:(NSString *)msg;
/** 业务单上传成功 */
-(void)transactionUploadSuccessWithTransactionId:(NSString *)transactionId;


@end

/** 负责管理一个业务单的所有文件的上传 */
@interface YcoreTransactionUploadService : NSObject

@property(nonatomic,copy)NSString *cmsBaseUrl;
@property(nonatomic,copy)NSString *videoBucketName;
@property(nonatomic,copy)NSString *imageBucketName;
@property(nonatomic,assign)BOOL encrypt;

@property(nonatomic,weak) id <YcoreTransactionUploadServiceDelegate> delegate;

-(instancetype)initWithTransaction:(YcoreTransactionBean *)transaction;

-(float)getCurrentTransactionUploadProgress;
-(void)beginUpload;
-(void)cancelUpload;


@end
