//
//  YcoreTextNoticeView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreBaseView.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreTextNoticeView : YcoreBaseView

@property (nonatomic,copy) NSString *title;
@property (nonatomic,copy) NSAttributedString *notice;

@end

NS_ASSUME_NONNULL_END
