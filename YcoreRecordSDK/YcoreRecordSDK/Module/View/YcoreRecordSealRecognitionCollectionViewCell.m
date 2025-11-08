//
//  YcoreRecordSealRecognitionCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/18.
//

#import "YcoreRecordSealRecognitionCollectionViewCell.h"

@interface YcoreRecordSealRecognitionCollectionViewCell ()

@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) UILabel *contentLab;
@property (nonatomic,strong) UIView *line;

///未开始采集时的UI
@property (nonatomic,strong) UIImageView *defaultImageView;
@property (nonatomic,strong) UILabel *defaultLab;
@property (nonatomic,strong) UIButton *captureBtn;
/** 点击采集按钮回调 */
@property (nonatomic,copy) void(^captureBlock)(void);

@end

@implementation YcoreRecordSealRecognitionCollectionViewCell

- (void)setModel:(YcoreRecordSealRecognitionCollectionViewCellModel *)model {
    [super setModel:model];
    self.stateTextLab.text = [model text];
    self.contentLab.text = model.sealContent;
    self.titleLab.text = model.title;
    
    switch (model.state) {
        case YcoreRecognitionStateNull:
            self.stateTextLab.hidden = YES;
            self.titleLab.hidden = YES;
            self.contentLab.hidden = YES;
            self.line.hidden = YES;
            self.stateImageView.hidden = YES;
            self.reRecognitionBtn.hidden = YES;
            
            self.defaultLab.hidden = NO;
            self.defaultImageView.hidden = NO;
            self.captureBtn.hidden = NO;
            break;
            
        default:
            self.stateTextLab.hidden = NO;
            self.titleLab.hidden = NO;
            self.contentLab.hidden = NO;
            self.line.hidden = NO;
            self.stateImageView.hidden = NO;
            self.reRecognitionBtn.hidden = NO;
            
            self.defaultLab.hidden = YES;
            self.defaultImageView.hidden = YES;
            self.captureBtn.hidden = YES;
            break;
    }
    self.captureBlock = model.captureBlock;
}

- (void)captureBtnClick {
    if (self.captureBlock) self.captureBlock();
}

#pragma mark — 布局参数
/** stateTextLab的字体 */
+ (YcoreFont *)textFont {
    return [YcoreFont systemFontOfSize:13];
}

/** line左边与suprview的间距 */
+ (CGFloat)lineLeft {
    return Ycore_Width(115);
}

/** titleLab的顶部的间距 */
+ (CGFloat)titleLabTop {
    return Ycore_Height(10);
}

/** titleLab的左边与line右边的间距 */
+ (CGFloat)titleLabLeft {
    return Ycore_Width(20);
}

/** titleLab与contentLab的水平间距 */
+ (CGFloat)titleLabRight {
    return 0;
}

/** contentLab右边与superView的间距 */
+ (CGFloat)contentLabRight {
    return Ycore_Height(10);
}

/** stateTextLab右边与stateImageView左边的间距 */
+ (CGFloat)recognitionBtnBottom {
    return Ycore_Height(10);
}

+ (CGFloat)recognitionBtnTop {
    return 10;
}

+ (CGFloat)recognitionBtnHeight {
    return Ycore_Height(25);
}


#pragma mark — 初始化页面
- (void)setupView
{
    NSURL *url = [[YcoreResourcesBundleUtil sharedInstance] urlForResource:@"ycore_idcard_recognize_loading" withExtension:@"gif"];
    [self.loadingImageView loadGifWithUrl:url];
    self.stateTextLab.textAlignment = NSTextAlignmentCenter;
    self.stateTextLab.font = [YcoreFont systemFontOfSize:13];
    CGFloat stateImageAndTextMargin = 15;
    CGFloat stateTextHeight = self.stateTextLab.font.lineHeight;
    CGFloat stateImageCenterY_offset = (stateTextHeight + stateImageAndTextMargin)/2.0;
    
    
    CGFloat lineLeft = [[self class] lineLeft];
    
    CGFloat titleLabTop = [[self class] titleLabTop];
    CGFloat titleLabLeft = [[self class] titleLabLeft];
    CGFloat titleLabRight = [[self class] titleLabRight];
    
    CGFloat contentLabRight = [[self class] contentLabRight];
    
    CGFloat recognitionBtnTop = [[self class] recognitionBtnTop];
    CGFloat recognitionBtnHeight = [[self class] recognitionBtnHeight];
    
    [self.loadingImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.stateImageView);
    }];
    
    [self.stateImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.centerView.mas_centerY).offset(-stateImageCenterY_offset);
        make.width.and.height.mas_equalTo(Ycore_Height(35));
        make.centerX.equalTo(self.stateTextLab);
    }];
    
    [self.stateTextLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.stateImageView.mas_bottom).offset(stateImageAndTextMargin);
        make.right.equalTo(self.line.mas_left);
        make.left.mas_equalTo(0);
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(1);
        make.top.mas_equalTo(Ycore_Height(7));
        make.left.mas_equalTo(lineLeft);
        make.centerY.equalTo(self.centerView);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(titleLabTop);
        make.left.equalTo(self.line.mas_right).offset(titleLabLeft);
    }];
    
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab);
        make.left.equalTo(self.titleLab.mas_right).offset(titleLabRight);
        make.right.mas_equalTo(-contentLabRight);
        make.height.greaterThanOrEqualTo(self.titleLab);
    }];
    
    [self.reRecognitionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.titleLab);
        make.height.mas_equalTo(recognitionBtnHeight);
        make.width.mas_equalTo(Ycore_Width(75));
        make.top.equalTo(self.contentLab.mas_bottom).offset(recognitionBtnTop);
    }];
    
    [self.defaultImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(15);
        make.left.mas_equalTo(15);
        make.bottom.mas_equalTo(-15);
        make.width.equalTo(self.defaultImageView.mas_height).multipliedBy(1.5);
    }];
    
    [self.defaultLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.defaultImageView);
        make.left.equalTo(self.defaultImageView.mas_right).offset(15);
        make.right.equalTo(self.captureBtn.mas_left).offset(-15);
    }];
    
    [self.captureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-15);
        make.width.mas_equalTo(80);
        make.height.mas_equalTo(30);
        make.centerY.equalTo(self.defaultImageView);
    }];
}

#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = Ycore_TextColor_Content;
        _titleLab.font = [[self class] textFont];
        _titleLab.text = @"印章内容：";
        [self.centerView addSubview:_titleLab];
    }
    return _titleLab;
}

-(UILabel *)contentLab {
    if (!_contentLab) {
        _contentLab = [[UILabel alloc] init];
        _contentLab.textColor = Ycore_TextColor_Content;
        _contentLab.font = [[self class] textFont];
        _contentLab.numberOfLines = 0;
        [self.centerView addSubview:_contentLab];
    }
    return _contentLab;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = Ycore_DivColor;
        [self.centerView addSubview:_line];
    }
    return _line;
}

- (UIImageView *)defaultImageView {
    if (!_defaultImageView) {
        _defaultImageView = [[UIImageView alloc] init];
        _defaultImageView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_idcard_recognize_default"];
        _defaultImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.centerView addSubview:_defaultImageView];
    }
    return _defaultImageView;
}

- (UILabel *)defaultLab {
    if (!_defaultLab) {
        _defaultLab = [[UILabel alloc] init];
        _defaultLab.font = [YcoreFont systemFontOfSize:13];
        _defaultLab.textColor = ycore_ColorHex(@"#0282D7");
        _defaultLab.numberOfLines = 0;
        [self.centerView addSubview:_defaultLab];
    }
    return _defaultLab;
}

- (UIButton *)captureBtn {
    if (!_captureBtn) {
        _captureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _captureBtn.titleLabel.font = [YcoreFont systemFontOfSize:13];
        [_captureBtn setTitle:@"采集" forState:UIControlStateNormal];
        [_captureBtn setTitleColor:Ycore_MainColor forState:UIControlStateNormal];
        [_captureBtn addTarget:self action:@selector(captureBtnClick) forControlEvents:UIControlEventTouchUpInside];
        _captureBtn.layer.borderColor = Ycore_MainColor.CGColor;
        _captureBtn.layer.borderWidth = 1;
        _captureBtn.layer.cornerRadius = 5;
        _captureBtn.layer.masksToBounds = YES;
        
        [self.centerView addSubview:_captureBtn];
    }
    return _captureBtn;
}

@end

@implementation YcoreRecordSealRecognitionCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        _title = @"印章内容：";
        self.cellReuseIdentifier = @"YcoreRecordSealRecognitionCollectionViewCell";
    }
    return self;
}

- (void)setState:(YcoreRecognitionState)state {
    [super setState:state];
    switch (state) {
        case YcoreRecognitionStateNull:
            self.cellHeight = 100;
            break;
            
        default:
            self.cellHeight = Ycore_Height(115);
            break;
    }
}

- (NSString *)text {
    NSString *text = nil;
    switch (self.state) {
        case YcoreRecognitionStateDoing:
            text = @"识别中...";
            break;
        case YcoreRecognitionStateSuccess:
            text = @"识别成功";
            break;
        case YcoreRecognitionStateFail:
            text = @"匹配失败";
            break;
            
        default:
            break;
    }
    return text;
}

- (void)updateCellHeight {
    YcoreFont *textFont = [YcoreRecordSealRecognitionCollectionViewCell textFont];
    
    CGFloat lineLeft = [YcoreRecordSealRecognitionCollectionViewCell lineLeft];
    
    CGFloat titleLabTop = [YcoreRecordSealRecognitionCollectionViewCell titleLabTop];
    CGFloat titleLabLeft = [YcoreRecordSealRecognitionCollectionViewCell titleLabLeft];
    CGFloat titleLabRight = [YcoreRecordSealRecognitionCollectionViewCell titleLabRight];
    
    CGFloat contentLabRight = [YcoreRecordSealRecognitionCollectionViewCell contentLabRight];
    
    CGFloat recognitionBtnTop = [YcoreRecordSealRecognitionCollectionViewCell recognitionBtnTop];
    CGFloat recognitionBtnBottom = [YcoreRecordSealRecognitionCollectionViewCell recognitionBtnBottom];
    CGFloat recognitionBtnHeight = [YcoreRecordSealRecognitionCollectionViewCell recognitionBtnHeight];
    
    ///titleLab的width
    CGFloat titleLabWidth = [self.title boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : textFont} context:nil].size.width;
    
    ///contentLab的width
    CGFloat contentLabWidth = self.centerViewWidth - lineLeft - (titleLabLeft + titleLabWidth) - titleLabRight - contentLabRight;
    ///stateTextLab的text
    NSString *text = self.sealContent;
    ///计算contentLab的Height
    CGFloat contentLabHeight = [text boundingRectWithSize:CGSizeMake(contentLabWidth, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{
        NSFontAttributeName : textFont
    } context:nil].size.height;
    contentLabHeight = ceil(contentLabHeight);
    contentLabHeight = MAX(contentLabHeight, textFont.lineHeight);
    
    CGFloat height = titleLabTop + contentLabHeight + recognitionBtnTop + recognitionBtnHeight + recognitionBtnBottom;
    
    self.cellHeight = height;
}

@end
