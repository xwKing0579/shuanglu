//
//  YcoreRecordTipLIistSignSectionHeaderView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListTextSectionHeaderView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreRecordTipListSignSectionHeaderView : YcoreRecordTipListTextSectionHeaderView

@property (nonatomic,strong) UIImageView *imageView;

@end

@interface YcoreRecordTipListSignSectionHeaderViewModel : YcoreRecordTipListTextSectionHeaderViewModel

@end

@interface YcoreRecordTipListPopSignSectionHeaderView : YcoreRecordTipListSignSectionHeaderView

@end

@interface YcoreRecordTipListPopSignSectionHeaderViewModel : YcoreRecordTipListSignSectionHeaderViewModel

@end

NS_ASSUME_NONNULL_END
