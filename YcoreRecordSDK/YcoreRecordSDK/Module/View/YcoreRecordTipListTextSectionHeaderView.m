//
//  YcoreRecordTipListTextSectionHeaderView.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/12.
//

#import "YcoreRecordTipListTextSectionHeaderView.h"

@implementation YcoreRecordTipListTextSectionHeaderView

/** line的宽度 */
+ (CGFloat)lineWidth {
    return 3;
}

/** line的左边距 */
+ (CGFloat)lineLeft {
    return 10;
}

/** titleLab与line的间距 */
+ (CGFloat)titleLabAndLineMargin {
    return 7;
}

/** titleLab的右边距 */
+ (CGFloat)titleLabRight {
    return 10;
}

/** titleLab的上边距 */
+ (CGFloat)titleLabTop {
    return 10;
}

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordTipListTextSectionHeaderViewModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListTextSectionHeaderViewModel class]]) {
        return;
    }
    self.titleLab.attributedText = [model title];
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.backgroundColor = [UIColor whiteColor];
    
    ///文字行高
    CGFloat lineHeight = self.titleLab.font.lineHeight;
    ///字体高度
    CGFloat pointSize = self.titleLab.font.pointSize;
    CGFloat top = (lineHeight - pointSize)/2.0;//asecender - capHeight;
    
    
    CGFloat lineWidth = [[self class] lineWidth];
    CGFloat lineLeft = [[self class] lineLeft];
    CGFloat titleLabAndLineMargin = [[self class] titleLabAndLineMargin];
    CGFloat titleLabRight = [[self class] titleLabRight];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_top).offset(top);
        make.width.mas_equalTo(lineWidth);
        make.left.mas_equalTo(lineLeft);
        make.height.mas_equalTo(pointSize);
    }];
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.right.mas_equalTo(-titleLabRight);
        make.left.equalTo(self.line.mas_right).offset(titleLabAndLineMargin);
    }];
}

#pragma mark - 懒加载
- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = Ycore_MainColor;
        [self addSubview:_line];
    }
    return _line;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.numberOfLines = 0;
        _titleLab.font = [YcoreFont boldSystemFontOfSize:14];
        _titleLab.textColor = ycore_ColorHex(@"#161616");
        _titleLab.text = @"请销售人员自我介绍";
        [self addSubview:_titleLab];
    }
    return _titleLab;
}

@end

@implementation YcoreRecordTipListTextSectionHeaderViewModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.height = Ycore_Height(40);
        self.reuseIdentifier = @"YcoreRecordTipListTextSectionHeaderView";
        _textFont = [YcoreFont boldSystemFontOfSize:14];
        _textColor = ycore_ColorHex(@"#161616");
        
        _tagTextFont = [YcoreFont boldSystemFontOfSize:14];
        _tagTextColor = Ycore_MainColor;
    }
    return self;
}

- (NSAttributedString *)title {
    NSMutableAttributedString *attributeStr = [[NSMutableAttributedString alloc] init];
    if (Ycore_ValidString(self.tagText)) {
        NSAttributedString *str = [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"[%@]", self.tagText] attributes:@{NSFontAttributeName : self.tagTextFont, NSForegroundColorAttributeName : self.tagTextColor}];
        
        [attributeStr appendAttributedString:str];
    }
    if (Ycore_ValidString(self.text)) {
        NSAttributedString *str = [[NSAttributedString alloc] initWithString:self.text attributes:@{NSFontAttributeName : self.textFont, NSForegroundColorAttributeName : self.textColor}];
        
        [attributeStr appendAttributedString:str];
    }
    return attributeStr;
}

- (CGFloat)textWidth {
    CGFloat lineWidth = [[YcoreRecordTipListTextSectionHeaderView class] lineWidth];
    CGFloat lineLeft = [[YcoreRecordTipListTextSectionHeaderView class] lineLeft];
    CGFloat titleLabAndLineMargin = [[YcoreRecordTipListTextSectionHeaderView class] titleLabAndLineMargin];
    CGFloat titleLabRight = [[YcoreRecordTipListTextSectionHeaderView class] titleLabRight];
    CGFloat textWidth = self.width - lineLeft - lineWidth - titleLabAndLineMargin - titleLabRight;
    return textWidth;
}

- (CGFloat)textHeight {
    CGFloat textWidth = [self textWidth];
    
    CGFloat textHeight = [[self title] boundingRectWithSize:CGSizeMake(textWidth, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin context:nil].size.height;
    return ceil(textHeight);
}

- (void)updateHeaderHeight {
    CGFloat titleLabTop = [[YcoreRecordTipListTextSectionHeaderView class] titleLabTop];
    
    CGFloat textHeight = [self textHeight];
    textHeight = textHeight + 2 * titleLabTop;
    self.height = ceil(textHeight);
}

@end

@interface YcoreRecordTipListMarkedWordCopySectionHeaderView ()

@property (nonatomic,strong) UIButton *qrcodeBtn;
@property (nonatomic,strong) UIButton *downloadBtn;

@property (nonatomic,copy) void(^qrcodeBlock)(void);
@property (nonatomic,copy) void(^downloadBlock)(void);

@end

@implementation YcoreRecordTipListMarkedWordCopySectionHeaderView

/** 下载按钮的宽度 */
+ (CGFloat)downloadBtnWidth {
    return Ycore_Width(100);
}

/** 下载按钮的高度 */
+ (CGFloat)downloadBtnHeight {
    return Ycore_Height(30);
}

/** 下载按钮的右边距 */
+ (CGFloat)downloadBtnRight {
    return 10;
}

/** 二维码按钮的宽度 */
+ (CGFloat)qrcodeBtnWidth {
    return Ycore_Width(80);
}

/** 二维码按钮的右边距 */
+ (CGFloat)qrcodeBtnAndDownloadBtnMargin {
    return 10;
}

- (void)setModel:(YcoreRecordTipListMarkedWordCopySectionHeaderViewModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipListMarkedWordCopySectionHeaderViewModel class]]) {
        return;
    }
    self.qrcodeBlock = model.qrcodeBlock;
    self.downloadBlock = model.downloadBlock;
    self.titleLab.attributedText = [model title];
}

- (void)qrcodeBtnClicked {
    if (self.qrcodeBlock) self.qrcodeBlock();
}

- (void)downloadBtnClicked {
    if (self.downloadBlock) self.downloadBlock();
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [super setupView];
    
    CGFloat downloadBtnWidth = [[self class] downloadBtnWidth];
    CGFloat downloadBtnHeight = [[self class] downloadBtnHeight];
    CGFloat downloadBtnRight = [[self class] downloadBtnRight];
    
    CGFloat qrcodeBtnWidth = [[self class] qrcodeBtnWidth];
    CGFloat rightMargin = [[self class] qrcodeBtnAndDownloadBtnMargin];
    CGFloat leftMargin = [[self class] titleLabRight];
    
    CGFloat titleLabAndLineMargin = [[self class] titleLabAndLineMargin];
    
    [self.downloadBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(downloadBtnWidth);
        make.height.mas_equalTo(downloadBtnHeight);
        make.right.mas_equalTo(-downloadBtnRight);
        make.centerY.equalTo(self);
    }];
    
    [self.qrcodeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(qrcodeBtnWidth);
        make.centerY.and.height.equalTo(self.downloadBtn);
        make.right.equalTo(self.downloadBtn.mas_left).offset(-rightMargin);
        make.left.equalTo(self.titleLab.mas_right).offset(leftMargin);
    }];
    
    [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.left.equalTo(self.line.mas_right).offset(titleLabAndLineMargin);
    }];
}

#pragma mark - 懒加载
- (UIButton *)qrcodeBtn {
    if (!_qrcodeBtn) {
        _qrcodeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _qrcodeBtn.titleLabel.font = [YcoreFont systemFontOfSize:14];
        _qrcodeBtn.backgroundColor = Ycore_MainColor;
        _qrcodeBtn.layer.cornerRadius = 5;
        _qrcodeBtn.layer.masksToBounds = YES;
        [_qrcodeBtn setTitle:@"二维码抄录" forState:UIControlStateNormal];
        [_qrcodeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_qrcodeBtn addTarget:self action:@selector(qrcodeBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_qrcodeBtn];
    }
    return _qrcodeBtn;
}

- (UIButton *)downloadBtn {
    if (!_downloadBtn) {
        _downloadBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _downloadBtn.titleLabel.font = [YcoreFont systemFontOfSize:14];
        _downloadBtn.backgroundColor = ycore_ColorHex(@"#0282D7");
        _downloadBtn.layer.cornerRadius = 5;
        _downloadBtn.layer.masksToBounds = YES;
        [_downloadBtn setTitle:@"获取抄录结果" forState:UIControlStateNormal];
        [_downloadBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_downloadBtn addTarget:self action:@selector(downloadBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_downloadBtn];
    }
    return _downloadBtn;
}
@end

@implementation YcoreRecordTipListMarkedWordCopySectionHeaderViewModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.height = Ycore_Height(50);
        self.reuseIdentifier = @"YcoreRecordTipListMarkedWordCopySectionHeaderView";
    }
    return self;
}

- (CGFloat)textWidth {
    CGFloat lineWidth = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] lineWidth];
    CGFloat lineLeft = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] lineLeft];
    CGFloat titleLabAndLineMargin = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] titleLabAndLineMargin];
    CGFloat titleLabRight = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] titleLabRight];
    CGFloat downloadBtnWidth = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] downloadBtnWidth];
    CGFloat downloadBtnRight = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] downloadBtnRight];
    CGFloat qrcodeBtnWidth = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] qrcodeBtnWidth];
    CGFloat qrcodeBtnAndDownloadBtnMargin = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] qrcodeBtnAndDownloadBtnMargin];
    CGFloat textWidth = self.width - lineLeft - lineWidth - titleLabAndLineMargin - titleLabRight - qrcodeBtnWidth - qrcodeBtnAndDownloadBtnMargin - downloadBtnWidth - downloadBtnRight;
    return textWidth;
}

- (CGFloat)textHeight {
    CGFloat textHeight = [super textHeight];
    CGFloat downloadBtnHeight = [[YcoreRecordTipListMarkedWordCopySectionHeaderView class] downloadBtnHeight];
    return MAX(textHeight, downloadBtnHeight);
}

@end
