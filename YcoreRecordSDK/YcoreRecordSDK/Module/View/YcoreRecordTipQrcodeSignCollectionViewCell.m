//
//  YcoreRecordTipQrcodeSignCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipQrcodeSignCollectionViewCell.h"
#import "YcoreDottedBorderView.h"

@interface YcoreRecordTipQrcodeSignCollectionViewCell ()

@property (nonatomic,strong) YcoreDottedBorderView *bgView;
@property (nonatomic,strong) UIButton *qrcodeBtn;
@property (nonatomic,strong) UIButton *downloadSignImageBtn;
@property (nonatomic,strong) UIImageView *signImageView;
@property (nonatomic,strong) UILabel *placeholderLab;

/** 展示二维码回调 */
@property (nonatomic,copy) void(^qrcodeBlock)(void);
/** 获取签字图片回调 */
@property (nonatomic,copy) void(^downloadSignImageBlock)(void);

@end

@implementation YcoreRecordTipQrcodeSignCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordTipQrcodeSignCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipQrcodeSignCollectionViewCellModel class]]) {
        return;
    }
    self.placeholderLab.text = model.title;
    self.placeholderLab.hidden = model.signImage == nil ? NO : YES;
    self.signImageView.image = model.signImage;
    self.bgView.hidden = model.shouldHiddenDotted;
    self.qrcodeBlock = model.qrcodeBlock;
    self.downloadSignImageBlock = model.downloadSignImageBlock;
}

- (void)qrcodeBtnClicked {
    if (self.qrcodeBlock) self.qrcodeBlock();
}

- (void)downLoadSignImageBtnClicked {
    if (self.downloadSignImageBlock) self.downloadSignImageBlock();
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.top.and.bottom.equalTo(self.contentView);
    }];
    
    [self.qrcodeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView);
        make.left.equalTo(self.bgView.mas_left).offset(15);
        make.height.mas_equalTo(Ycore_Height(30));
        make.width.mas_equalTo(Ycore_Width(80));
    }];
    
    [self.downloadSignImageBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.qrcodeBtn.mas_right).offset(10);
        make.height.and.centerY.equalTo(self.qrcodeBtn);
        make.width.mas_equalTo(Ycore_Width(100));
    }];
    
    [self.signImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView);
        make.top.equalTo(self.bgView.mas_top).offset(5);
        make.right.equalTo(self.bgView.mas_right).offset(-10);
        make.left.equalTo(self.downloadSignImageBtn.mas_right).offset(20);
    }];
    
    [self.placeholderLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.signImageView);
    }];
}

#pragma mark - 懒加载
- (YcoreDottedBorderView *)bgView {
    if (!_bgView) {
        _bgView = [[YcoreDottedBorderView alloc] init];
        [self.contentView addSubview:_bgView];
    }
    return _bgView;
}

- (UIButton *)qrcodeBtn {
    if (!_qrcodeBtn) {
        _qrcodeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _qrcodeBtn.backgroundColor = Ycore_MainColor;
        _qrcodeBtn.layer.cornerRadius = 5;
        _qrcodeBtn.layer.masksToBounds = YES;
        _qrcodeBtn.titleLabel.font = [YcoreFont systemFontOfSize:14];
        [_qrcodeBtn setTitle:@"二维码签名" forState:UIControlStateNormal];
        [_qrcodeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_qrcodeBtn addTarget:self action:@selector(qrcodeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_qrcodeBtn];
    }
    return _qrcodeBtn;
}

- (UIButton *)downloadSignImageBtn {
    if (!_downloadSignImageBtn) {
        _downloadSignImageBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _downloadSignImageBtn.backgroundColor = ycore_ColorHex(@"#0282D7");
        _downloadSignImageBtn.layer.cornerRadius = 5;
        _downloadSignImageBtn.layer.masksToBounds = YES;
        _downloadSignImageBtn.titleLabel.font = [YcoreFont systemFontOfSize:14];
        [_downloadSignImageBtn setTitle:@"获取签名结果" forState:UIControlStateNormal];
        [_downloadSignImageBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_downloadSignImageBtn addTarget:self action:@selector(downLoadSignImageBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_downloadSignImageBtn];
    }
    return _downloadSignImageBtn;
}

- (UIImageView *)signImageView {
    if (!_signImageView) {
        _signImageView = [[UIImageView alloc] init];
        _signImageView.layer.cornerRadius = 5;
        _signImageView.layer.masksToBounds = YES;
        _signImageView.contentMode = UIViewContentModeScaleAspectFit;
        _signImageView.backgroundColor = ycore_ColorHex(@"#F5F5F5");
        [self.contentView addSubview:_signImageView];
    }
    return _signImageView;
}

- (UILabel *)placeholderLab {
    if (!_placeholderLab) {
        _placeholderLab = [[UILabel alloc] init];
        _placeholderLab.textAlignment = NSTextAlignmentCenter;
        _placeholderLab.textColor = ycore_ColorHex(@"#2C2C2C");
        _placeholderLab.font = [YcoreFont systemFontOfSize:14];
        [self.signImageView addSubview:_placeholderLab];
    }
    return _placeholderLab;
}
@end

@implementation YcoreRecordTipQrcodeSignCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellHeight = Ycore_Height(58);
        self.cellReuseIdentifier = @"YcoreRecordTipQrcodeSignCollectionViewCell";
    }
    return self;
}

@end
