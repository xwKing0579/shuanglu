//
//  YcoreCommitTransactionService.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/6/15.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import <Foundation/Foundation.h>
#import "YcoreTransactionBean.h"
@protocol YcoreCommitTransactionServiceDelegate <NSObject>

-(void)transactionCommitSuccess;
-(void)transactionCommitFailedWithMsg:(NSString *)errMsg;

@end


/** 提交业务单 */
@interface YcoreCommitTransactionService : NSObject

@property(nonatomic,weak)id <YcoreCommitTransactionServiceDelegate> delegate;

-(void)commitTransaction:(YcoreTransactionBean *)transaction;

@end
