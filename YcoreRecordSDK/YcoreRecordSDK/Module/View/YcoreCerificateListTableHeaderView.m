//
//  YcoreCerificateListTableHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/12/2.
//

#import "YcoreCerificateListTableHeaderView.h"

@interface YcoreCerificateListTableHeaderView ()

@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *detailLab;

@end

@implementation YcoreCerificateListTableHeaderView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.centerX.centerY.equalTo(self);
    }];
    
    [self.detailLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.centerX.bottom.equalTo(self);
    }];
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:15];
        _titleLab.textColor = Ycore_TextColor_Title;
        _titleLab.textAlignment = NSTextAlignmentCenter;
        _titleLab.text = @"请先进行身份认证";
        [self addSubview:_titleLab];
    }
    return _titleLab;
}

- (UILabel *)detailLab {
    if (!_detailLab) {
        _detailLab = [[UILabel alloc] init];
        _detailLab.font = [YcoreFont systemFontOfSize:10];
        _detailLab.textColor = Ycore_TextColor_Title;
        _detailLab.textAlignment = NSTextAlignmentCenter;
        _detailLab.text = @"证件尽量与外框四角对齐,人像/国微置于框内";
        [self addSubview:_detailLab];
    }
    return _detailLab;
}

@end
