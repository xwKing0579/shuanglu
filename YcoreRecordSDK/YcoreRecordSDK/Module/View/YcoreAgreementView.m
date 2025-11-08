//
//  YcoreAgreementView.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/11/9.
//

#import "YcoreAgreementView.h"

#import "YcoreButton.h"
#import "YcoreTipTextView.h"

@interface YcoreAgreementView ()<UITextViewDelegate>

@property (nonatomic,strong) YcoreButton *stateBtn;
@property (nonatomic,strong) UIImageView *stateImgView;
@property (nonatomic,strong) YcoreTipTextView *textLab;



@end

@implementation YcoreAgreementView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupView];
    }
    return self;
}

- (void)setIsSelected:(BOOL)isSelected {
    self.stateBtn.selected = isSelected;
}

- (BOOL)isSelected {
    return self.stateBtn.isSelected;
}

- (void)stateBtnClicked {
    self.stateBtn.selected = !self.stateBtn.isSelected;
    if (self.selectedStateDidChangedBlock) self.selectedStateDidChangedBlock(self.stateBtn.isSelected);
    [self updateStateUI];
}

- (void)updateStateUI {
    NSString *imgName = self.stateBtn.isSelected ? @"ycore_login_agreement_selected" : @"ycore_login_agreement_unSelected";
    self.stateImgView.image = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:imgName];
}

#pragma mark — UITextViewDelegate
-(BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange interaction:(UITextItemInteraction)interaction {
    if ([[URL scheme] isEqualToString:@"jump"]) {
        if (self.textClickedBlock) self.textClickedBlock();
        return YES;
    }
    return NO;
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self updateStateUI];
    [self.stateImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.textLab);
        make.left.equalTo(self);
        make.width.height.mas_equalTo(self.textLab.font.lineHeight);
    }];
    
    [self.stateBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.left.centerY.equalTo(self);
        make.width.equalTo(self.stateBtn.mas_height);
    }];
    
    [self.textLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.right.equalTo(self);
        make.left.equalTo(self.stateImgView.mas_right).offset(5);
    }];
}

#pragma mark - 懒加载
- (YcoreButton *)stateBtn {
    if (!_stateBtn) {
        _stateBtn = [[YcoreButton alloc] init];
        [_stateBtn addTarget:self action:@selector(stateBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_stateBtn];
    }
    return _stateBtn;
}

- (UIImageView *)stateImgView {
    if (!_stateImgView) {
        _stateImgView = [[UIImageView alloc] init];
        [self addSubview:_stateImgView];
    }
    return _stateImgView;
}

- (YcoreTipTextView *)textLab {
    if (!_textLab) {
        _textLab = [[YcoreTipTextView alloc] init];
        _textLab.editable = NO;
        _textLab.delegate = self;
        _textLab.scrollEnabled = NO;
        _textLab.font = [YcoreFont systemFontOfSize:13];
        _textLab.textColor = Ycore_TextColor_Title;
        [self addSubview:_textLab];
        
        NSString *keyword = @"《隐私策略》";
        NSString *str = [NSString stringWithFormat:@"我已阅读并同意%@", keyword];
        NSRange range = [str rangeOfString:keyword];
        NSMutableAttributedString *muAtStr = [[NSMutableAttributedString alloc] initWithString:str];
        
        [muAtStr addAttributes:@{NSFontAttributeName : [YcoreFont systemFontOfSize:13]} range:NSMakeRange(0, str.length)];
        [muAtStr addAttributes:@{NSUnderlineStyleAttributeName : @(NSUnderlineStyleSingle), NSLinkAttributeName : @"jump://"} range:range];
        
        _textLab.attributedText = muAtStr;
        _textLab.linkTextAttributes = @{NSForegroundColorAttributeName : Ycore_TextColor_Title};
    }
    return _textLab;
}

@end
