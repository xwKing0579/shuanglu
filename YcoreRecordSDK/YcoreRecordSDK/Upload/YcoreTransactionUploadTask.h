//
//  YcoreTransactionUploadTask.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/4.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreTransactionBean.h"

typedef enum : NSUInteger {
    YcoreTransactionTaskStateWaiting,
    YcoreTransactionTaskStateUploading
} YcoreTransactionTaskState;

/** 代表一个业务的单的上传任务 */
@interface YcoreTransactionUploadTask : NSObject

-(instancetype)initWithTransaction:(YcoreTransactionBean *)transaction;
/**  需要上传的业务单 */
@property(nonatomic,strong)YcoreTransactionBean *transaction;
/** 业务单当前的状态 */
@property(nonatomic,assign)YcoreTransactionTaskState taskState;

@end
