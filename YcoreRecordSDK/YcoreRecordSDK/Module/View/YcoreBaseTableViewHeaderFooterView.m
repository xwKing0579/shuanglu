//
//  YcoreBaseTableViewHeaderFooterView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/7.
//

#import "YcoreBaseTableViewHeaderFooterView.h"

@interface YcoreBaseTableViewHeaderFooterView ()

@property (nonatomic,strong) UIView *bgView;

@end

@implementation YcoreBaseTableViewHeaderFooterView

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}

- (void)setBackgroundColor:(UIColor *)backgroundColor {
    [super setBackgroundColor:backgroundColor];
    self.bgView.backgroundColor = backgroundColor;
}

#pragma mark - 懒加载
- (UIView *)bgView {
    if (!_bgView) {
        _bgView = [[UIView alloc] init];
        [self.contentView insertSubview:_bgView atIndex:0];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];
    }
    return _bgView;
}

- (UITableView *)tableView {
    UITableView *superView = self.superview;
    while (superView && ![superView isKindOfClass:[UITableView class]]) {
        superView = superView.superview;
    }
    return superView;
}

@end
