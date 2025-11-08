//
//  YcoreBannerView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/6/18.
//

#import "YcoreBaseView.h"

///view
#import "YcoreBaseCollectionViewCell.h"

///model
#import "YcoreBannerModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreBannerView : YcoreBaseView

@property (nonatomic,strong) NSArray *bannerList;

@end

@interface YcoreBannerItemCollectionViewCell : YcoreBaseCollectionViewCell

@property (nonatomic,strong) YcoreBannerModel *model;

@end

NS_ASSUME_NONNULL_END
