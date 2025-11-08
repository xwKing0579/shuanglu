//
//  YcoreRecordTipLisWebCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/4/25.
//

#import "YcoreRecordTipListBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordTipListWebCollectionViewCell : YcoreRecordTipListBaseCollectionViewCell

@end

@interface YcoreRecordTipListWebCollectionViewCellModel : YcoreRecordTipListBaseCollectionViewCellModel

@property (nonatomic,copy) NSString *url;
@property (nonatomic,copy) void(^signCompletionBlock)(NSString *signObjectId);
@property (nonatomic,copy) void(^commitSignBlock)(void);
@property (nonatomic,copy) void(^closeDialogBlock)(void);
@property (nonatomic,copy) void(^switchToNextBlock)(void);

@end

NS_ASSUME_NONNULL_END
