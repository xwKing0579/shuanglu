//
//  YcoreTransactionParamModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/15.
//

#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTransactionParamModel : YcoreBaseModel

@property (nonatomic,copy) NSString *name;///key对应的显示名称
@property (nonatomic,copy) NSString *type;///value的类型。目前支持的有：字符串（text），数组（枚举）
@property (nonatomic,strong) id value;
@property (nonatomic,copy) NSString *key;

- (NSString *)stringValue;

@end

NS_ASSUME_NONNULL_END
