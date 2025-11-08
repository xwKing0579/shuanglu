//
//  YcoreCertificateModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/24.
//

#import "YcoreBaseModel.h"

#import "YCOCommonEnum.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreCertificateModel : YcoreBaseModel

@property (nonatomic,assign) YcoreCertificateType type;
@property (nonatomic,copy) NSString *url;

@end

NS_ASSUME_NONNULL_END
