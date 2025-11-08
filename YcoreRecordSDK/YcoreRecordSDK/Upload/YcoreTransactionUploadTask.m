//
//  YcoreTransactionUploadTask.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/4.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreTransactionUploadTask.h"

@implementation YcoreTransactionUploadTask
-(instancetype)initWithTransaction:(YcoreTransactionBean *)transaction {
    self = [super init];
    if(self != nil){
        _transaction = transaction;
        _taskState = YcoreTransactionTaskStateWaiting;
    }
    return self;
}
@end
