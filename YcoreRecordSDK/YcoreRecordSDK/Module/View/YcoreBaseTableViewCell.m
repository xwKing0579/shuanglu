//
//  YcoreBaseTableViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreBaseTableViewCell.h"

@interface YcoreBaseTableViewCell ()

@property (nonatomic,strong) UIView *divLine;

@end

@implementation YcoreBaseTableViewCell

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        _divHeight = 1;
        _divInsets = UIEdgeInsetsMake(0, 0, 0, 0);
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setDivHeight:(CGFloat)divHeight {
    if (_divHeight == divHeight) {
        return;
    }
    _divHeight = divHeight;
    [self updateDivLineConstraints];
}

- (void)setDivInsets:(UIEdgeInsets)divInsets {
    if (UIEdgeInsetsEqualToEdgeInsets(_divInsets, divInsets)) {
        return;
    }
    _divInsets = divInsets;
    [self updateDivLineConstraints];
}

///更新分割线的布局约束
- (void)updateDivLineConstraints {
    [_divLine mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(self.divHeight);
        make.left.mas_equalTo(self.divInsets.left);
        make.right.mas_equalTo(-self.divInsets.right);
        make.bottom.mas_equalTo(-self.divInsets.bottom + self.divInsets.top);
    }];
}

- (UIView *)divLine {
    if (!_divLine) {
        _divLine = [[UIView alloc] init];
        [self insertSubview:_divLine aboveSubview:self.contentView];
        [self updateDivLineConstraints];
    }
    return _divLine;
}

@end
