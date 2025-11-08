//
//  YcoreTransactionInfoCollectionViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/2.
//

#import "YcoreBaseCollectionViewCell.h"

NS_ASSUME_NONNULL_BEGIN

@class YcoreTransactionInfoItemModel;

@interface YcoreTransactionInfoCollectionViewCell : YcoreBaseCollectionViewCell

- (void)loadWithDataSource:(NSArray<YcoreTransactionInfoItemModel *> *)dataSource;

@end

@interface YcoreTransactionInfoItemModel : NSObject

@property (nonatomic,copy) NSString *title;

@property (nonatomic,copy) NSString *detail;

@end

NS_ASSUME_NONNULL_END
