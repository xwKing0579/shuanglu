//
//  YcoreRecordIpadHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/5.
//

#import "YcoreRecordIpadHeaderView.h"

///util
#import "YcoreDeviceUtil.h"

@interface YcoreRecordIpadHeaderView ()

@property (nonatomic,strong) UIImageView *logoImageView;
@property (nonatomic,strong) UILabel *logoLab;
@property (nonatomic,strong) UILabel *sloganLab;
@property (nonatomic,strong) UILabel *titleLab;

@end

@implementation YcoreRecordIpadHeaderView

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
    if ([YcoreDeviceUtil isPad]) {
        [self.logoImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.and.height.mas_equalTo(45);
            make.top.mas_equalTo(30);
            make.left.mas_equalTo(30);
            make.centerY.equalTo(self);
        }];
        
        [self.logoLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.logoImageView);
            make.top.equalTo(self.logoImageView.mas_bottom);
        }];
        
        [self.sloganLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.logoImageView);
            make.left.equalTo(self.logoImageView.mas_right).offset(15);
        }];
        
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.and.centerX.equalTo(self);
        }];
    }
    else {
        [self mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(0);
        }];
    }
}

#pragma mark - 懒加载
-(UIImageView *)logoImageView {
    if (!_logoImageView) {
        UIImage *image = [UIImage imageNamed:@"AppIcon"];
        _logoImageView = [[UIImageView alloc] initWithImage:image];
        _logoImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:_logoImageView];
    }
    return _logoImageView;
}

- (UILabel *)logoLab {
    if (!_logoLab) {
        _logoLab = [[UILabel alloc] init];
        _logoLab.font = [YcoreFont systemFontOfSize:10];
        _logoLab.textColor = Ycore_MainColor;
        _logoLab.text = @"保险";
        [self addSubview:_logoLab];
    }
    return _logoLab;
}

- (UILabel *)sloganLab {
    if (!_sloganLab) {
        _sloganLab = [[UILabel alloc] init];
        _sloganLab.font = [YcoreFont systemFontOfSize:13];
        _sloganLab.textColor = Ycore_MainColor;
        _sloganLab.text = @"健康长久好生活";
        [self addSubview:_sloganLab];
    }
    return _sloganLab;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont systemFontOfSize:18];
        _titleLab.textColor = Ycore_TextColor_SubTitle;
        _titleLab.text = @"双录操作指引";
        [self addSubview:_titleLab];
    }
    return _titleLab;
}
@end
