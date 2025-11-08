//
//  YcoreTransactionListViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/30.
//

#import "YcoreBaseViewController.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTransactionListViewController : YcoreBaseViewController

@property (nonatomic,assign) YcoreTransactionViewModelType type;
@property (nonatomic,copy) void (^scrollStateDidChangeBlock)(BOOL isUp);

@end

NS_ASSUME_NONNULL_END
