//
//  YcoreStartRecordCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreStartRecordCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,copy) void(^startRecordBlock)(void);

+ (CGFloat)cellHeight;

@end

NS_ASSUME_NONNULL_END
