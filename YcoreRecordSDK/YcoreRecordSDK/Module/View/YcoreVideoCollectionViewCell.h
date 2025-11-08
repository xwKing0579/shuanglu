//
//  YcoreVideoCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreBaseCollectionViewCell.h"

///model
#import "YcoreFileBean.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreVideoCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,strong) YcoreFileBean *file;
@property (nonatomic,assign) BOOL shouldContinue;
@property (nonatomic,copy) void(^continueRecordBlock)(void);
@property (nonatomic,copy) void(^deleteBlock)(void);
@property (nonatomic,copy) void(^playerBlock)(void);

+ (CGFloat)cellHeight;

@end

NS_ASSUME_NONNULL_END
