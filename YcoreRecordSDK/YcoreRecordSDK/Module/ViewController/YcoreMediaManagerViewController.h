//
//  YcoreMediaManagerViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreMediaManagerViewController : YcoreBaseViewController

/** 保单号 */
@property (nonatomic,copy) NSString *transactionId;
@property (nonatomic,assign) BOOL isEditing;

@end

NS_ASSUME_NONNULL_END
