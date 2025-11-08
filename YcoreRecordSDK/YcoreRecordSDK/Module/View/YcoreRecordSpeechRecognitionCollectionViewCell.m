//
//  YcoreRecordSpeechRecognitionCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/6.
//

///** tipContainView中tipTextView的上、左、下、右边距 */
//#define YcoreRecordSpeechRecognition_TitleLab_Left                    12
//#define YcoreRecordSpeechRecognition_StateImage_Width   ()
//#define YcoreRecordSpeechRecognition_TitleLabAndStateTextLab_Margin     9
//#define YcoreRecordSpeechRecognition_StateTextLabAndRerecognitionBtn_Margin   7
//#define YcoreRecordSpeechRecognition_ReRecognitionBtn_Width           (Ycore_Width(75))
//#define YcoreRecordSpeechRecognition_ReRecognitionBtn_Height           (Ycore_Height(25))
//#define YcoreRecordSpeechRecognition_ReRecognitionBtn_Right           7

#import "YcoreRecordSpeechRecognitionCollectionViewCell.h"
#import "YcoreResourcesBundleUtil.h"

@interface YcoreRecordSpeechRecognitionCollectionViewCell ()

@property (nonatomic,strong) UILabel *titleLab;

@end

@implementation YcoreRecordSpeechRecognitionCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordSpeechRecognitionCollectionViewCellModel *)model {
    [super setModel:model];
    self.stateTextLab.text = [model text];
}

#pragma mark — 初始化页面
- (void)setupView
{
    NSURL *url = [[YcoreResourcesBundleUtil sharedInstance] urlForResource:@"ycore_asr_loding" withExtension:@"gif"];
    [self.loadingImageView loadGifWithUrl:url];
    
    YcoreFont *textFont = [[self class] textFont];
    CGFloat titleLabLeft = [[self class] titleLabLeftOffset];
    
    CGFloat textLabTop = [[self class] stateTextLabTop];
    CGFloat textLabLeftMargin = [[self class] stateTextLabLeftOffset];
    CGFloat textLabRightMargin = [[self class] stateTextLabRightOffset];
    
    CGFloat recognitionBtnRight = [[self class] recognitionBtnRightOffset];
    CGFloat recognitionBtnWidth = [[self class] recognitionBtnWidth];
    
    self.stateTextLab.font = textFont;
    
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.height.equalTo(self.centerView);
        make.left.mas_equalTo(titleLabLeft);
    }];
    
    [self.stateImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.centerView);
        make.height.mas_equalTo(textFont.lineHeight);
        make.left.equalTo(self.titleLab.mas_right);
        make.width.equalTo(self.stateImageView.mas_height);
    }];
    
    [self.loadingImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.stateImageView);
    }];
    
    [self.stateTextLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(textLabTop);
        make.centerY.equalTo(self.stateImageView);
        make.left.equalTo(self.stateImageView.mas_right).offset(textLabLeftMargin);
        make.right.equalTo(self.reRecognitionBtn.mas_left).offset(-textLabRightMargin);
    }];
    
    [self.reRecognitionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-recognitionBtnRight);
        make.width.mas_equalTo(recognitionBtnWidth);
        make.height.mas_equalTo(Ycore_Height(25));
        make.centerY.equalTo(self.centerView);
    }];
    
    [self.stateTextLab setContentHuggingPriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisHorizontal];
    [self.stateTextLab setContentCompressionResistancePriority:UILayoutPriorityFittingSizeLevel forAxis:UILayoutConstraintAxisHorizontal];
}

#pragma mark — 布局参数
/** stateTextLab的字体 */
+ (YcoreFont *)textFont {
    return [YcoreFont systemFontOfSize:14];
}

/** titleLab的左边与superView左边的间距 */
+ (CGFloat)titleLabLeftOffset {
    return 12;
}

/** stateTextLab顶部与superView顶部的间距 */
+ (CGFloat)stateTextLabTop {
    return 7;
}

/** stateTextLab左边与stateImageView右边的间距 */
+ (CGFloat)stateTextLabLeftOffset {
    return 8;
}

/** stateTextLab右边与stateImageView左边的间距 */
+ (CGFloat)stateTextLabRightOffset {
    return 8;
}

+ (CGFloat)recognitionBtnRightOffset {
    return 7;
}

+ (CGFloat)recognitionBtnWidth {
    return Ycore_Width(75);
}



#pragma mark - 懒加载
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [[self class] textFont];
        _titleLab.textColor = ycore_ColorHex(@"#2F2F2F");
        _titleLab.text = @"识别结果：";
        [self.centerView addSubview:_titleLab];
    }
    return _titleLab;
}
@end

@implementation YcoreRecordSpeechRecognitionCollectionViewCellModel

- (instancetype)init {
    self = [super init];
    if (self) {
        self.cellReuseIdentifier = @"YcoreRecordSpeechRecognitionCollectionViewCell";
    }
    return self;
}

- (NSString *)text {
    NSString *text = nil;
    switch (self.state) {
        case YcoreRecognitionStateNull:
            text = @"等待远端开启识别";
            break;
        case YcoreRecognitionStateDoing:
            text = @"识别中...";
            break;
        case YcoreRecognitionStateSuccess:
            text = self.keyword;
            break;
        case YcoreRecognitionStateFail:
            text = [NSString stringWithFormat:@"识别失败，识别结果：%@", Ycore_SafeString(self.keyword)];
            break;
            
        default:
            break;
    }
    return text;
}

- (void)updateCellHeight {
    YcoreFont *textFont = [YcoreRecordSpeechRecognitionCollectionViewCell textFont];
    CGFloat titleLabLeft = [YcoreRecordSpeechRecognitionCollectionViewCell titleLabLeftOffset];
    CGFloat textLabTop = [YcoreRecordSpeechRecognitionCollectionViewCell stateTextLabTop];
    CGFloat textLabLeftMargin = [YcoreRecordSpeechRecognitionCollectionViewCell stateTextLabLeftOffset];
    CGFloat textLabRightMargin = [YcoreRecordSpeechRecognitionCollectionViewCell stateTextLabRightOffset];
    CGFloat recognitionBtnWidth = [YcoreRecordSpeechRecognitionCollectionViewCell recognitionBtnWidth];
    CGFloat recognitionBtnRight = [YcoreRecordSpeechRecognitionCollectionViewCell recognitionBtnRightOffset];
    
    ///titleLab的width
    CGFloat titleLabWidth = [@"识别结果：" boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName : textFont} context:nil].size.width;
    
    ///stateTextLab的width
    CGFloat textLabWidth = self.centerViewWidth - (titleLabLeft + titleLabWidth) - (textFont.lineHeight + textLabLeftMargin) - (recognitionBtnRight + recognitionBtnWidth + textLabRightMargin);
    ///stateTextLab的text
    NSString *text = [self text];
    ///计算stateTextLab的Height
    CGFloat textLabHeight = [text boundingRectWithSize:CGSizeMake(textLabWidth, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin attributes:@{
        NSFontAttributeName : textFont
    } context:nil].size.height;
    textLabHeight = ceil(textLabHeight);
    CGFloat height = textLabHeight + 2 * textLabTop;
    ///cell的最低要求高度
    CGFloat minHeight = [YcoreDeviceUtil isPad] ? 70 : 40;
    self.cellHeight = MAX(height, minHeight);
}

@end
