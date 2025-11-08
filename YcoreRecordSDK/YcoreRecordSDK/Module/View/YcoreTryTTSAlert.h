//
//  YcoreTryTTSAlert.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/3/28.
//

#import "YcoreAlert.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTryTTSAlert : YcoreAlert

@property (nonatomic,copy) void(^closeBlock)(void);

+ (instancetype)sharedInstance;

@end

NS_ASSUME_NONNULL_END
