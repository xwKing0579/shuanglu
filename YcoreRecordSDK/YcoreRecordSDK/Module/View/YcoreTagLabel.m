//
//  YcoreTagLabel.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/29.
//

#import "YcoreTagLabel.h"



@implementation YcoreTagLabel

#pragma mark — Setter
- (void)setText:(NSString *)text {
    _text = text;
    self.lab.text = text;
}

- (void)setFont:(UIFont *)font {
    _font = font;
    self.lab.font = font;
}

- (void)setTextColor:(UIColor *)textColor {
    _textColor = textColor;
    self.lab.textColor = textColor;
}

- (void)setTextAlignment:(NSTextAlignment)textAlignment {
    _textAlignment = textAlignment;
    self.lab.textAlignment = textAlignment;
}

- (void)setInsets:(UIEdgeInsets)insets {
    _insets = insets;
    [self setupView];
}

- (void)setNumberOfLines:(NSInteger)numberOfLines {
    _numberOfLines = numberOfLines;
    self.lab.numberOfLines = numberOfLines;
}

- (void)yc_layerToCircle {
    CGSize textSize = [self.text boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : self.font} context:nil].size;
    CGFloat width = textSize.width + self.insets.left + self.insets.right;
    CGFloat height = textSize.height + self.insets.top + self.insets.bottom;
    self.bounds = CGRectMake(0, 0, width, height);
    [super yc_layerToCircle];
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _font = [YcoreFont systemFontOfSize:15];
        _textColor = [UIColor blackColor];
        _insets = UIEdgeInsetsMake(5, 5, 5, 5);
        [self setupView];
    }
    return self;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.lab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.mas_equalTo(self.insets);
    }];
    
    [self.bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    
    [self.lab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.lab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    [self.lab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.lab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
}

#pragma mark - 懒加载
- (UILabel *)lab {
    if (!_lab) {
        _lab = [[UILabel alloc] init];
        _lab.font = _font;
        _lab.textColor = _textColor;
        [self addSubview:_lab];
    }
    return _lab;
}

- (UIImageView *)bgImageView {
    if (!_bgImageView) {
        _bgImageView = [[UIImageView alloc] init];
        [self insertSubview:_bgImageView atIndex:0];
    }
    return _bgImageView;
}
@end
