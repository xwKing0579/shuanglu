//
//  YcoreLoginInputView.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreLoginInputView.h"

@interface YcoreLoginInputView ()

@property (nonatomic,strong) UIImageView *imageView;
@property (nonatomic,strong) UITextField *textField;
@property (nonatomic,strong) YcoreButton *secretBtn;
@property (nonatomic,strong) UIView *line;

@end

@implementation YcoreLoginInputView

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        _secureTextEntry = NO;
        _placeholder = @"请输入";
    }
    return self;
}

- (void)setDelegate:(id<UITextFieldDelegate>)delegate {
    self.textField.delegate = delegate;
}

- (void)setLeftImage:(UIImage *)leftImage {
    _leftImage = leftImage;
    [self setupView];
}

- (void)setSecureTextEntry:(BOOL)secureTextEntry {
    _secureTextEntry = secureTextEntry;
    [self setupView];
}

- (void)setPlaceholder:(NSString *)placeholder {
    self.textField.placeholder = placeholder;
}

- (void)secretBtnClicked:(YcoreButton *)sender {
    sender.selected = !sender.isSelected;
    self.textField.secureTextEntry = !self.textField.isSecureTextEntry;
}

@dynamic text;
- (void)setText:(NSString *)text {
    self.textField.text = text;
}
- (NSString *)text {
    return self.textField.text;
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.imageView.image = self.leftImage;
    self.secretBtn.hidden = !self.secureTextEntry;
    self.textField.secureTextEntry = self.secureTextEntry;
    
    [self.imageView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.and.centerY.equalTo(self);
        make.height.mas_equalTo(17);
        make.width.mas_equalTo(17);
        
    }];
    
    [self.textField mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self);
        make.left.equalTo(self.imageView.mas_right).offset(10);
        make.right.equalTo(self.secretBtn.mas_left);
    }];
    
    [self.secretBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.and.height.and.right.equalTo(self);
        make.width.mas_equalTo(self.secretBtn.hidden ? 0 : 30);
    }];
    
    [self.line mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.and.right.and.bottom.equalTo(self);
        make.height.mas_equalTo(0.5);
    }];
}

#pragma mark - 懒加载
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFit;
        [self addSubview:_imageView];
    }
    return _imageView;
}

- (UITextField *)textField {
    if (!_textField) {
        _textField = [[UITextField alloc] init];
        _textField.font = [YcoreFont systemFontOfSize:14];
        _textField.textColor = Ycore_TextColor_SubTitle;
        [self addSubview:_textField];
    }
    return _textField;
}

- (YcoreButton *)secretBtn {
    if (!_secretBtn) {
        _secretBtn = [[YcoreButton alloc] init];
        _secretBtn.imageSize = CGSizeMake(20, 20);
        _secretBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_secretBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_login_secret"] forState:UIControlStateNormal];
        [_secretBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_login_unSecret"] forState:UIControlStateSelected];
        [_secretBtn addTarget:self action:@selector(secretBtnClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_secretBtn];
    }
    return _secretBtn;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = ycore_ColorHex(@"#E5E5E5");
        [self addSubview:_line];
    }
    return _line;
}

@end
