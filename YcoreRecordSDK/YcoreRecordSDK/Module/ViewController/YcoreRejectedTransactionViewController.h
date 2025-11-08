//
//  YcoreRejectedTransactionViewController.h
//  YcoreVideoCapture
//
//  Created by glw on 2020/11/5.
//  Copyright © 2020 兰维杰. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "YcoreTransactionBean.h"
#import "YcoreBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRejectedTransactionViewController : YcoreBaseViewController

@property(nonatomic,strong)YcoreTransactionBean *transaction;

@end

NS_ASSUME_NONNULL_END
