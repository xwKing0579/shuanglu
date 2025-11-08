//
//  YcoreTipRecordPreCheckItemModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2023/12/11.
//

#import "YcoreBaseModel.h"
#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTipRecordPreCheckItemModel : YcoreBaseModel

/** 检查项类型 */
@property (nonatomic,assign) YcorePreCheckItemType type;

/** 检查项是否完成 */
@property (nonatomic,assign) BOOL isCompleted;

@end

NS_ASSUME_NONNULL_END
