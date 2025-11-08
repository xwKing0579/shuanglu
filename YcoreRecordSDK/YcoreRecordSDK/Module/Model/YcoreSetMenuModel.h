//
//  YcoreSetMenuModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/25.
//

#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreSetMenuModel : YcoreBaseModel

@property (nonatomic,copy) NSString *text;
@property (nonatomic,copy) NSString *skipUrl;
@property (nonatomic,copy) NSString *iconUrl;

@end

NS_ASSUME_NONNULL_END
