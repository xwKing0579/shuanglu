//
//  YcoreBannerModel.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/18.
//

#import "YcoreBaseModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreBannerModel : YcoreBaseModel

@property (nonatomic,copy) NSString *Id;
@property (nonatomic,copy) NSString *number;
@property (nonatomic,copy) NSString *title;
@property (nonatomic,copy) NSString *desc;
@property (nonatomic,copy) NSString *imgObjectId;
@property (nonatomic,copy) NSString *skipUrl;
@property (nonatomic,copy) NSString *imgUrl;

@end

NS_ASSUME_NONNULL_END
