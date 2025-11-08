//
//  YcoreTryTTSAlert.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/3/28.
//

#import "YcoreTryTTSAlert.h"

///view
#import "YcoreGifImageView.h"

@interface YcoreTryTTSAlert ()

@property (nonatomic,strong) UIView *contentView;
@property (nonatomic,strong) UIButton *closeBtn;
@property (nonatomic,strong) YcoreGifImageView *imageView;
@property (nonatomic,strong) UILabel *textLab;

@end

@implementation YcoreTryTTSAlert

/// 单例对象
+ (instancetype)sharedInstance {
    static YcoreTryTTSAlert *_sharedSingleton = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        //不能再使用alloc方法
        //因为已经重写了allocWithZone方法，所以这里要调用父类的分配空间的方法
        _sharedSingleton = [[super allocWithZone:NULL] init];
    });
    return _sharedSingleton;
}

- (void)show {
    [super showWithDuration:0];
}

- (void)closeBtnClicked {
    if (self.closeBlock) self.closeBlock();
    [super dismiss];
}

- (void)setupView {
    [super setupView];
    
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
    }];
    
    
    [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(Ycore_Height(40));
        make.height.mas_equalTo(Ycore_Height(60));
        make.width.left.equalTo(self.contentView);
    }];
    
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.width.equalTo(self.contentView);
        make.top.equalTo(self.imageView.mas_bottom).offset(Ycore_Height(20));
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.contentView);
        make.top.equalTo(self.textLab.mas_bottom).offset(Ycore_Height(40));
        make.bottom.mas_equalTo(Ycore_Height(-20));
        make.height.mas_equalTo(45);
        make.width.mas_equalTo(150);
        make.left.mas_equalTo(Ycore_Height(40));
    }];
}

#pragma mark - 懒加载
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.layer.cornerRadius = 15;
        _contentView.backgroundColor = [UIColor whiteColor];
        [self addSubview:_contentView];
    }
    return _contentView;
}

- (UIButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _closeBtn.layer.cornerRadius = 5;
        _closeBtn.layer.borderWidth = 1;
        _closeBtn.layer.borderColor = Ycore_TextColor_SubTitle.CGColor;
        _closeBtn.titleLabel.font = [YcoreFont systemFontOfSize:13];
        [_closeBtn setTitle:@"关闭" forState:UIControlStateNormal];
        [_closeBtn setTitleColor:Ycore_TextColor_SubTitle forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(closeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_closeBtn];
    }
    return _closeBtn;
}

- (YcoreGifImageView *)imageView {
    if (!_imageView) {
        _imageView = [[YcoreGifImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        NSURL *url = [[YcoreResourcesBundleUtil sharedInstance] urlForResource:@"ycore_tts_try_doing" withExtension:@"gif"];
        [_imageView loadGifWithUrl:url animationDuration:1];
        [_imageView startAnimating];
        [self.contentView addSubview:_imageView];
    }
    return _imageView;
}

- (UILabel *)textLab {
    if (!_textLab) {
        _textLab = [[UILabel alloc] init];
        _textLab.font = [YcoreFont boldSystemFontOfSize:15];
        _textLab.textAlignment = NSTextAlignmentCenter;
        _textLab.textColor = Ycore_TextColor_Title;
        _textLab.text = @"试听中...";
        [self.contentView addSubview:_textLab];
    }
    return _textLab;
}

@end
