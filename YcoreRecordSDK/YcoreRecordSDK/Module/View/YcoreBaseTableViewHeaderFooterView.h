//
//  YcoreBaseTableViewHeaderFooterView.h
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/7.
//

#import <UIKit/UIKit.h>
#import <Masonry/Masonry.h>
#import "UIView+YcoreAdd.h"
#import "UIColor+YcoreAdd.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreResourcesBundleUtil.h"

NS_ASSUME_NONNULL_BEGIN

@interface YcoreBaseTableViewHeaderFooterView : UITableViewHeaderFooterView

@property (nonatomic,assign) NSInteger section;

- (UITableView *)tableView;

@end

NS_ASSUME_NONNULL_END
