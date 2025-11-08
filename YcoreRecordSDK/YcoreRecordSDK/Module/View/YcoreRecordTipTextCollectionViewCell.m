//
//  YcoreRecordTipTextCollectionViewCell.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/6.
//

#import "YcoreRecordTipTextCollectionViewCell.h"

///view
#import "YcoreButton.h"
#import "YcoreTipTextView.h"

///util
#import "YcoreStringUtil.h"

/** tipContainView中tipTextView的上、左、下、右边距 */
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Top = 9;
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Left = 9;
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Right = 9;
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Bottom = 9;

static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_TipTextAndRemark_Margin = 10;
/** tipContainView中remarkLab的上、左、下、右边距 */
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Top = 16;
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Left = 9;
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Right = 9;
static CGFloat YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Bottom = 16;

@interface YcoreRecordTipTextCollectionViewCell ()

/** 语音播报按钮 */
@property (nonatomic,strong) YcoreButton *playerBtn;

@property (nonatomic,strong) YcoreRecordTipTextContainView *tipContainView;

/** 语音播报结果状态按钮 */
@property (nonatomic,strong) YcoreButton *playerStateBtn;
/**
 是否可以改变播报按钮的选中状态。返回如果是YES，表示可以改变选中状态
 @param toValue 播报按钮修改后的选中状态
 */
@property (nonatomic,copy) BOOL(^chouldVoicePlayBlock)(BOOL toValue);

/** 点击语音播报按钮回调 */
@property (nonatomic,copy) void(^voicePlayBlock)(void);
/**
 是否可以改变勾选按钮的选中状态。返回如果是YES，表示可以改变选中状态
 @param toValue 勾选按钮修改后的选中状态
 */
@property (nonatomic,copy) BOOL(^chouldchooseBlock)(BOOL toValue);
/** 点击勾选按钮回调 */
@property (nonatomic,copy) void(^chooseBlock)(void);

@property (nonatomic,strong) YcoreRecordTipTextCollectionViewCellModel *model;
/** 已播报文本的高度 */
@property (nonatomic,assign) CGFloat ttsHeight;

@end

@implementation YcoreRecordTipTextCollectionViewCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setModel:(YcoreRecordTipTextCollectionViewCellModel *)model {
    if (![model isMemberOfClass:[YcoreRecordTipTextCollectionViewCellModel class]]) {
        return;
    }
    
    _model = model;
    self.ttsHeight = 0;
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(ttsProgressChanged:) name:YcoreTTSPlayProgressNotification object:nil];
    
    [self updatePlayerStateWithAutoChoose:model.isAutoChoose];
    self.playerBtn.hidden = !model.canPlayVoice;
    self.playerStateBtn.selected = model.choosed;
    self.playerBtn.selected = model.isTTS;
//    if (model.canPlayVoice) {
//        self.playerBtn.selected = model.isTTS;
//    }
//    else {
//        self.playerBtn.selected = NO;
//        [self.playerBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"yore_record_pop_refresh"] forState:UIControlStateNormal];
//    }
    
    NSMutableAttributedString *tipText = nil;
    if (model.tipText) {
        tipText = [[NSMutableAttributedString alloc] initWithAttributedString:model.tipText];
        if (model.canPlayVoice && model.voiceContentPlayed)
            [tipText addAttribute:NSForegroundColorAttributeName value:Ycore_MainColor range:NSMakeRange(0, tipText.length)];
    }
    
    
    [self.tipContainView setTipText:tipText remarkText:model.remarkText];
    self.voicePlayBlock = model.voicePlayBlock;
    self.chooseBlock = model.chooseBlock;
    self.chouldVoicePlayBlock = model.chouldVoicePlayBlock;
    self.chouldchooseBlock = model.chouldchooseBlock;
    self.tipContainView.linkBlock = model.linkBlock;
}

#pragma mark — 响应事件
- (void)playerBtnClicked:(YcoreButton *)sender {
    BOOL chouldPlay = YES;
    if (self.chouldVoicePlayBlock) {
        chouldPlay = self.chouldVoicePlayBlock(sender.isSelected);
    }
    if (chouldPlay) {
        if (self.voicePlayBlock) self.voicePlayBlock();
    }
}

- (void)playerStateBtnClicked:(YcoreButton *)sender {
    BOOL chouldChange = NO;;
    if (self.chouldchooseBlock) {
        chouldChange = self.chouldchooseBlock(!sender.isSelected);
        if (chouldChange) {
            if (self.chooseBlock) self.chooseBlock();
        }
    }
}

/**
 更新播报状态按钮的效果
 @param isAutoChoose   是否自动勾选。YES:播放结束自动勾选
 */
- (void)updatePlayerStateWithAutoChoose:(BOOL)isAutoChoose {
    NSString *normalImageName = @"ycore_record_voice_play_unCheck";
    NSString *selectedImageName = @"ycore_record_voice_play_check";
    if (!isAutoChoose) {
        normalImageName = [NSString stringWithFormat:@"%@_red", normalImageName];
        selectedImageName = [NSString stringWithFormat:@"%@_red", selectedImageName];
    }
    [self.playerStateBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:normalImageName] forState:UIControlStateNormal];
    [self.playerStateBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:selectedImageName] forState:UIControlStateSelected];
    
}

- (void)ttsProgressChanged:(NSNotification *)notif {

    NSDictionary *info = notif.userInfo;
    if (Ycore_ValidDictionary(info) && info[@"isSpeechContent"]) {
        BOOL isSpeechContent = [info[@"isSpeechContent"] boolValue];
        
        if (self.model.isSpeechContent != isSpeechContent) return;
        
        CGFloat progress = [info[@"progress"] floatValue];
        NSInteger changedLength = round(self.model.tipText.length * progress);
        changedLength = MIN(changedLength, self.model.tipText.length);
        NSRange changedRange = NSMakeRange(0, changedLength);
        NSAttributedString *subStr = [self.model.tipText attributedSubstringFromRange:changedRange];
        NSMutableAttributedString *muStr = [[NSMutableAttributedString alloc] initWithAttributedString:self.model.tipText];
        [muStr addAttribute:NSForegroundColorAttributeName value:Ycore_MainColor range:changedRange];
        [self.tipContainView setTipText:muStr remarkText:self.model.remarkText];
        
        CGFloat height = [YcoreRecordTipTextCollectionViewCellModel getHeightOfTipText:subStr cellWidth:self.model.cellWidth];
        
        if (self.ttsHeight != height && self.model.ttsHeightChangedBlock) {
            self.ttsHeight = height;
            self.model.ttsHeightChangedBlock(height);
        }
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    
    [self.playerBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.left.mas_equalTo(10);
        make.width.mas_equalTo(self.playerBtn.imageSize.width);
        make.height.mas_equalTo([YcoreDeviceUtil isPad] ? 56 : 36);
    }];
    
    [self.tipContainView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.centerView);
    }];
    
    [self.playerStateBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView);
        make.left.equalTo(self.centerView.mas_right);
        make.right.mas_equalTo(-10);
        make.height.equalTo(self.playerBtn);
    }];
}

#pragma mark - 懒加载
- (YcoreButton *)playerBtn {
    if (!_playerBtn) {
        _playerBtn = [[YcoreButton alloc] init];
        CGFloat width = [YcoreDeviceUtil isPad] ? 45 : 25;
        _playerBtn.imageSize = CGSizeMake(width, width);
        _playerBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_playerBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_voice_play"] forState:UIControlStateNormal];
        [_playerBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_voice_pause"] forState:UIControlStateSelected];
        [_playerBtn addTarget:self action:@selector(playerBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_playerBtn];
    }
    return _playerBtn;
}

- (YcoreRecordTipTextContainView *)tipContainView {
    if (!_tipContainView) {
        _tipContainView = [[YcoreRecordTipTextContainView alloc] init];
        [self.centerView addSubview:_tipContainView];
    }
    return _tipContainView;
}

- (YcoreButton *)playerStateBtn {
    if (!_playerStateBtn) {
        _playerStateBtn = [[YcoreButton alloc] init];
        CGFloat width = [YcoreDeviceUtil isPad] ? 30 : 16;
        _playerStateBtn.imageSize = CGSizeMake(width, width);
        _playerStateBtn.aligmentType = YcoreButtonContentAligmentTypeRight;
        _playerStateBtn.layoutType = YcoreButtonContentLayoutTypeRightImage;
        [_playerStateBtn addTarget:self action:@selector(playerStateBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_playerStateBtn];
    }
    return _playerStateBtn;
}

@end

@interface YcoreRecordTipTextContainView ()<UITextViewDelegate>

@property (nonatomic,strong) YcoreTipTextView *tipTextView;
@property (nonatomic,strong) UILabel *remarkLab;

@end

@implementation YcoreRecordTipTextContainView

- (void)setTipText:(NSAttributedString *)tipText remarkText:(NSAttributedString *)remarkText {
    self.tipTextView.attributedText = tipText;
    self.remarkLab.attributedText = remarkText;
    
    self.tipTextView.hidden = tipText == nil;
    self.remarkLab.hidden = remarkText == nil;
    
    if (tipText && remarkText) {
        [self.tipTextView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Top);
            make.left.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Left);
            make.right.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Right);
        }];
        
        [self.remarkLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Left);
            make.right.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Right);
            make.top.mas_equalTo(self.tipTextView.mas_bottom).offset(YcoreRecordTipTextCollectionViewCell_tipContainView_TipTextAndRemark_Margin);
            make.bottom.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Bottom);
        }];
        
        [self.remarkLab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
        [self.remarkLab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisVertical];
    }
    else if (tipText) {
        [self.tipTextView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Top);
            make.left.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Left);
            make.right.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Right);
            make.bottom.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Bottom);
        }];
    }
    else if (remarkText) {
        [self.remarkLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Top);
            make.left.mas_equalTo(YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Left);
            make.right.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Right);
            make.bottom.mas_equalTo(-YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Bottom);
        }];
    }
}

#pragma mark — UITextViewDelegate
- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(nonnull NSURL *)URL inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction {
    NSString *urlStr = [YcoreStringUtil stringWithLinkUrl:URL];
    if (self.linkBlock) self.linkBlock(urlStr);
    return YES;
}


#pragma mark - 懒加载
- (YcoreTipTextView *)tipTextView {
    if (!_tipTextView) {
        _tipTextView = [[YcoreTipTextView alloc] init];
        _tipTextView.font = [YcoreFont systemFontOfSize:14];
        _tipTextView.delegate = self;
        _tipTextView.scrollEnabled = NO;
        _tipTextView.editable = NO;
//        _tipTextView.selectable = NO;
        _tipTextView.textContainerInset = UIEdgeInsetsZero;
        _tipTextView.backgroundColor = [UIColor clearColor];
        _tipTextView.linkTextAttributes = @{NSForegroundColorAttributeName : ycore_ColorHex(@"#f39c12")};
        [self addSubview:_tipTextView];
    }
    return _tipTextView;
}

- (UILabel *)remarkLab {
    if (!_remarkLab) {
        _remarkLab = [[UILabel alloc] init];
        _remarkLab.font = [YcoreFont systemFontOfSize:14];
        _remarkLab.textColor = Ycore_MainColor;
        _remarkLab.textAlignment = NSTextAlignmentCenter;
        [self addSubview:_remarkLab];
    }
    return _remarkLab;
}
@end

@implementation YcoreRecordTipTextCollectionViewCellModel
{
    UITextView *_textView;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        _textView = [[UITextView alloc] init];
        self.cellReuseIdentifier = @"YcoreRecordTipTextCollectionViewCell";
    }
    return self;
}

- (void)updateCellHeight {
    ///containView的宽度
    CGFloat width = self.cellWidth - YcoreRecordTipListBaseCollectionViewCell_CenterView_Left - YcoreRecordTipListBaseCollectionViewCell_CenterView_Right;
    
    CGFloat textWidth = width - YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Left - YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Right;
    
    ///remarkLab的宽度
    CGFloat remarkWidth = width - YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Left - YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Right;
    
    CGFloat height = 0;
    ///tipTextView的宽度
    _textView.attributedText = self.tipText;
    CGSize size = [_textView sizeThatFits:CGSizeMake(textWidth, MAXFLOAT)];
    CGFloat textHeight = ceil(size.height);
    
    ///remarklab的高度
    CGFloat remarkHeight = [self.remarkText boundingRectWithSize:CGSizeMake(remarkWidth, MAXFLOAT) options:NSStringDrawingUsesFontLeading | NSStringDrawingUsesLineFragmentOrigin context:nil].size.height;
    remarkHeight = ceil(remarkHeight);
    
    if (textHeight > 0 && remarkHeight > 0) {
        height = textHeight + YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Top +  YcoreRecordTipTextCollectionViewCell_tipContainView_TipTextAndRemark_Margin + remarkHeight + YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Bottom;
    }
    else if (textHeight > 0) {
        height = textHeight + YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Top + YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Bottom;
    }
    else if (remarkHeight > 0) {
        height = YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Top + remarkHeight + YcoreRecordTipTextCollectionViewCell_tipContainView_Remark_Bottom;
    }
    height = ceil(height);
    
    self.cellHeight = height;
}

+ (CGFloat)getHeightOfTipText:(NSAttributedString *)tipText cellWidth:(CGFloat)cellWidth {
    ///containView的宽度
    CGFloat width = cellWidth - YcoreRecordTipListBaseCollectionViewCell_CenterView_Left - YcoreRecordTipListBaseCollectionViewCell_CenterView_Right;
    
    CGFloat textWidth = width - YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Left - YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Right;
    
    //tipTextView的宽度
    UITextView *textView = [[UITextView alloc] init];
    textView.attributedText = tipText;
    CGSize size = [textView sizeThatFits:CGSizeMake(textWidth, MAXFLOAT)];
    CGFloat textHeight = ceil(size.height);
    
    return textHeight + YcoreRecordTipTextCollectionViewCell_tipContainView_TipText_Top;
}

@end
