//
//  YcoreTitleAndDetailLabel.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/2.
//

#import "YcoreTitleAndDetailLabel.h"

@interface YcoreTitleAndDetailLabel ()

@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *detailLab;
@property (nonatomic,strong) UIView *assistView;///辅助布局的视图

@end

@implementation YcoreTitleAndDetailLabel

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _titleWidth = 100;
        _margin = 15;
        
        [self setupView];
    }
    return self;
}

- (void)setTitleWidth:(CGFloat)titleWidth {
    _titleWidth = titleWidth;
    [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.equalTo(self);
        make.width.mas_equalTo(titleWidth);
    }];
}

- (void)setMargin:(CGFloat)margin {
    _margin = margin;
    [self.detailLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.and.right.equalTo(self);
        make.left.equalTo(self.titleLab.mas_right).offset(margin);
    }];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.equalTo(self);
        make.width.mas_equalTo(self.titleWidth);
    }];
    
    [self.detailLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.right.equalTo(self);
        make.left.equalTo(self.titleLab.mas_right).offset(self.margin);
    }];
    
    [self.assistView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.detailLab.mas_bottom);
        make.left.and.right.equalTo(self.detailLab);
        make.bottom.greaterThanOrEqualTo(self.titleLab);
        make.bottom.equalTo(self);
    }];
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:15];
        _titleLab.textColor = [UIColor blackColor];
        _titleLab.numberOfLines = 0;
        [self addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)detailLab {
    if (!_detailLab) {
        _detailLab = [[UILabel alloc] init];
        _detailLab.font = [YcoreFont systemFontOfSize:15];
        _detailLab.textColor = [UIColor blackColor];
        _detailLab.numberOfLines = 0;
        [self addSubview:_detailLab];
    }
    return _detailLab;
}

- (UIView *)assistView {
    if (!_assistView) {
        _assistView = [[UIView alloc] init];
        [self addSubview:_assistView];
    }
    return _assistView;
}
@end
