//
//  YcoreTransactionViewController.h
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2017/12/20.
//  Copyright © 2017年 苟欣. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YcoreBaseViewController.h"
#import "YcoreTransactionBean.h"

@protocol YcoreTransactionActionProtocol <NSObject>

-(NSString *)nameForNextBtn;
/** 处理返回的业务单数据 */
-(void)handleReternedTransaction:(YcoreTransactionBean *)transaction;

@end


@interface YcoreTransactionViewController : YcoreBaseViewController <YcoreTransactionActionProtocol>

@property(nonatomic,strong)YcoreTransactionBean *transaction;
/** 是否是编辑业务单 */
@property(nonatomic,assign)BOOL isEditing;


@end
