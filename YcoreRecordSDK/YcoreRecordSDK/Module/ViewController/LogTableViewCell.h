//
//  LogTableViewCell.h
//  Demo
//
//  Created by 王祥伟 on 2024/12/20.
//

#import <UIKit/UIKit.h>
#import "BFLogModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface LogTableViewCell : UITableViewCell
+ (instancetype)initWithTableView:(UITableView *)tableView;

@property (nonatomic, strong) BFLogModel *model;
@end

NS_ASSUME_NONNULL_END
