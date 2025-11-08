//
//  YcoreRecordTipDrawingBoardSignCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/11.
//

#import "YcoreRecordTipDrawingBoardSignCollectionViewCell.h"
#import "YcoreButton.h"
#import "YcoreDottedBorderView.h"

@interface YcoreRecordTipDrawingBoardSignCollectionViewCell ()

@property (nonatomic,strong) YcoreDottedBorderView *bgView;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) YcoreButton *signBtn;
@property (nonatomic,strong) UIImageView *signImageView;

/** 签字回调 */
@property (nonatomic,copy) void(^toSignBlock)(void);


@end

@implementation YcoreRecordTipDrawingBoardSignCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordTipDrawingBoardSignCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipDrawingBoardSignCollectionViewCellModel class]]) {
        return;
    }
    self.titleLab.text = model.title;
    self.bgView.hidden = model.shouldHiddenDotted;
    self.signImageView.image = model.signImage;
    self.signBtn.hidden = model.signImage == nil ? NO : YES;
    self.toSignBlock = model.toSignBlock;
}

- (void)signBtnClicked {
    if (self.toSignBlock) self.toSignBlock();
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(10);
        make.right.mas_equalTo(-10);
        make.top.and.bottom.equalTo(self.contentView);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.left.equalTo(self.bgView);
    }];
    
    [self.signImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.bgView.mas_right).offset(-16);
        make.top.equalTo(self.bgView.mas_top).offset(6);
        make.width.mas_equalTo(200);
        make.left.equalTo(self.titleLab.mas_right);
        make.centerY.equalTo(self.bgView);
    }];
    
    [self.signBtn mas_makeConstraints:^(MASConstraintMaker *make) {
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

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textAlignment = NSTextAlignmentCenter;
        _titleLab.textColor = ycore_ColorHex(@"#4A4A4A");
        _titleLab.font = [YcoreFont systemFontOfSize:14];
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (YcoreButton *)signBtn {
    if (!_signBtn) {
        _signBtn = [[YcoreButton alloc] init];
        _signBtn.margin = 10;
        _signBtn.imageSize = CGSizeMake(16, 16);
        _signBtn.glw_font = [YcoreFont systemFontOfSize:14];
        _signBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        _signBtn.layoutType = YcoreButtonContentLayoutTypeLeftImage;
        [_signBtn setTitle:@"点击签署" forState:UIControlStateNormal];
        [_signBtn setTitleColor:ycore_ColorHex(@"#4A4A4A") forState:UIControlStateNormal];
        [_signBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_record_sign"] forState:UIControlStateNormal];
        [_signBtn addTarget:self action:@selector(signBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_signBtn];
    }
    return _signBtn;
}

- (UIImageView *)signImageView {
    if (!_signImageView) {
        _signImageView = [[UIImageView alloc] init];
        _signImageView.layer.cornerRadius = 5;
        _signImageView.layer.masksToBounds = YES;
        _signImageView.backgroundColor = Ycore_BGColor;
        _signImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.contentView addSubview:_signImageView];
    }
    return _signImageView;
}

@end

@implementation YcoreRecordTipDrawingBoardSignCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellHeight = 58;
        self.cellReuseIdentifier = @"YcoreRecordTipDrawingBoardSignCollectionViewCell";
    }
    return self;
}

@end
