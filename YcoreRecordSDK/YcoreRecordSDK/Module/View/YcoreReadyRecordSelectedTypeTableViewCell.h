//
//  YcoreReadyRecordSelectedTypeTableViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreBaseTableViewCell.h"

NS_ASSUME_NONNULL_BEGIN

/** 选择录制类型 */
@interface YcoreReadyRecordSelectedTypeTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,assign) NSInteger currentIndex;

@property (nonatomic,copy) void(^selectedBlock)(NSInteger index);

@end

NS_ASSUME_NONNULL_END
