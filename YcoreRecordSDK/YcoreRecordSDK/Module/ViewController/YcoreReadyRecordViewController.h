//
//  YcoreReadyRecordViewController.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

/** 开始录制前的环境监测提示（电量、存储空间） */
@interface YcoreReadyRecordViewController : YcoreBaseViewController

@property (nonatomic,copy) NSString *transactionId;
@property (nonatomic,copy) NSString *tip;
@property (nonatomic,assign) NSInteger startDuration;

@end

NS_ASSUME_NONNULL_END
