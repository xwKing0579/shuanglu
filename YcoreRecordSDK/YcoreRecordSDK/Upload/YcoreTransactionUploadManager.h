//
//  YcoreTransactionUploadManager.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/4.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreTransactionUploadTask.h"
@interface YcoreTransactionUploadManager : NSObject

+(instancetype)shareInstance;

/** 加载上传任务 */
- (void)reloadTask;
/** 检查当前是否有任务在执行*/
-(BOOL)checkHasTaskInUploading;
/** 检查某个业务单是否在上传中 */
-(BOOL)checkIsUploadingWithId:(NSString *)transactionId;
/** 取消某个业务单的上传 */
-(void)cancelTransactionUploadWithId:(NSString *)transactionId;
/** 取消所有任务 */
-(void)cancelAllTask;
/** 回退某个业务单 */
-(void)rollBackTaskWithTransactionId:(NSString *)transactionId;
/** 添加一个上传任务 */
-(void)addUploadTask:(YcoreTransactionUploadTask *)task;

@end
