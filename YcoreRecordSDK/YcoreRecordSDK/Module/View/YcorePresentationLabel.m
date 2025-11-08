//
//  YcorePresentationLabel.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcorePresentationLabel.h"

@implementation YcorePresentationLabel

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _titleWidth = 70;
        [self setupView];
    }
    return self;
}

- (void)setTitleWidth:(CGFloat)titleWidth {
    _titleWidth = titleWidth;
    [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(titleWidth);
        make.top.and.left.bottom.equalTo(self);
//        make.bottom.mas_lessThanOrEqualTo(0);
    }];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(self.titleWidth);
        make.top.and.left.bottom.equalTo(self);
//        make.bottom.mas_lessThanOrEqualTo(0);
    }];
    
    [self.detailLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.right.and.bottom.equalTo(self);
        make.left.equalTo(self.titleLab.mas_right);
    }];
    
    [self.detailLab setContentHuggingPriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisHorizontal];
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:14];
        _titleLab.textColor = Ycore_TextColor_SubContent;
        [self addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)detailLab {
    if (!_detailLab) {
        _detailLab = [[UILabel alloc] init];
        _detailLab.numberOfLines = 0;
        _detailLab.font = [YcoreFont systemFontOfSize:14];
        _detailLab.textColor = Ycore_TextColor_SubContent;
        [self addSubview:_detailLab];
    }
    return _detailLab;
}

@end
