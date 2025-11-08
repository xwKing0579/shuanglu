//
//  YcoreCertificateListTableViewCell.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/24.
//

#import "YcoreBaseTableViewCell.h"

// model
#import "YcoreCertificateModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreCertificateListTableViewCell : YcoreBaseTableViewCell

@property (nonatomic,strong) YcoreCertificateModel *model;

@end

NS_ASSUME_NONNULL_END
