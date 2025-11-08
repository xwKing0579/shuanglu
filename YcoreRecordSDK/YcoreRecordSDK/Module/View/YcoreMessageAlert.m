//
//  YcoreMessageAlert.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/14.
//

#import "YcoreMessageAlert.h"
#import "YcoreButton.h"

@interface YcoreMessageAlert ()

@property (nonatomic,strong) UIView *contentView;
@property (nonatomic,strong) UILabel *titleLab;
@property (nonatomic,strong) YcoreButton *closeBtn;
@property (nonatomic,strong) UIView *line;
@property (nonatomic,strong) UITextView *messageLab;

@property (nonatomic,strong) NSMutableArray<UIButton *> *btns;
@property (nonatomic,strong) NSMutableArray<YcoreMessageAlertActionModel *> *actions;
@property (nonatomic,strong) NSMutableDictionary *blockDic;

@end

@implementation YcoreMessageAlert

+ (instancetype)alert {
    YcoreMessageAlert *alert = [[YcoreMessageAlert alloc] init];
    return alert;
}

- (void)layoutSubviews {
    [self.contentView layoutIfNeeded];
    if (self.contentView.frame.size.height == Ycore_ScreenHeight) {
        CGFloat messageLab_height = self.messageLab.frame.size.height;
        CGFloat height = [self.messageLab sizeThatFits:self.messageLab.frame.size].height;
        self.messageLab.scrollEnabled = height > messageLab_height;
    }
    else
        self.messageLab.scrollEnabled = NO;
}

- (void)setupView {
    [super setupView];
    
    [self layoutIfNeeded];
    
    CGFloat width = MIN(self.frame.size.width, self.frame.size.height);
    if ([YcoreDeviceUtil isPad]) {
        width = width * 0.4;
    }
    else {
        width = width * 0.8;
    }
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.and.centerY.equalTo(self);
        make.width.mas_equalTo(width);
        make.top.mas_greaterThanOrEqualTo(0);
    }];
    
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.and.height.mas_equalTo(Ycore_Height(48));
        make.top.and.right.equalTo(self.contentView);
    }];
    
    [self.line mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom);
        make.left.and.centerX.equalTo(self.contentView);
        make.height.mas_equalTo(1);
    }];
}

- (void)show {
    [super showWithDuration:0];
    
    [self.titleLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(0);
        make.centerX.and.left.mas_equalTo(self.contentView);
        make.height.mas_equalTo(Ycore_Height(50));
    }];
    
    [self.messageLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(25);
        make.centerX.equalTo(self.contentView);
        make.top.mas_equalTo(self.line.mas_bottom).offset(Ycore_Height(25));
    }];
    
    [self layoutIfNeeded];
    
    CGFloat maxWidth = self.contentView.frame.size.width;
    CGFloat horizontalMargin = Ycore_Height(15);
    CGFloat verticalMargin = Ycore_Height(15);
    CGFloat btnHeight = Ycore_Height(35);
    __block CGFloat btnWidth = 95;
    __block BOOL isChange = NO;
    [self.btns enumerateObjectsUsingBlock:^(UIButton *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        CGSize size = [obj sizeThatFits:CGSizeMake(maxWidth, MAXFLOAT)];
        if (size.width > btnWidth) {
            btnWidth = size.width;
            isChange = YES;
        }
    }];
    
    ///留出按钮文字的左右边距
    if (isChange) btnWidth += 20;
    
    ///按钮的最大宽度不能超出contentView
    if (btnWidth > maxWidth) btnWidth = maxWidth;
    
    if (self.btns.count == 1) {
        [self.btns mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.contentView);
            make.height.mas_equalTo(btnHeight);
            make.width.mas_equalTo(self.messageLab);
            make.top.equalTo(self.messageLab.mas_bottom).offset(25 + verticalMargin);
            make.bottom.mas_equalTo(-verticalMargin);
        }];
    }
    else if (self.btns.count == 2 && btnWidth * self.btns.count + horizontalMargin < self.contentView.frame.size.width) {
        [self.btns mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(btnHeight);
            make.width.mas_equalTo(btnWidth);
            make.top.equalTo(self.messageLab.mas_bottom).offset(25 + verticalMargin);
            make.bottom.mas_equalTo(-verticalMargin);
        }];
        
        for (NSInteger i = 0; i < self.btns.count; i++) {
            UIButton *btn = self.btns[i];
            [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                if (i == 0) {
                    make.centerX.equalTo(self.contentView.mas_centerX).offset(-(horizontalMargin + btnWidth)/2.0);
                }
                else {
                    make.centerX.equalTo(self.contentView.mas_centerX).offset((horizontalMargin + btnWidth)/2.0);
                }
            }];
        }
    }
    else {
        
        [self.btns mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(btnHeight);
            make.width.mas_equalTo(self.messageLab);
            make.centerX.equalTo(self.contentView);
        }];
        
        UIView *pre = self.messageLab;
        for (NSInteger i = 0; i < self.btns.count; i++) {
            UIButton *btn = self.btns[i];
            [self.contentView addSubview:btn];
            [btn mas_updateConstraints:^(MASConstraintMaker *make) {
                make.centerX.equalTo(self.contentView);
                make.height.mas_equalTo(btnHeight);
                make.width.mas_equalTo(btnWidth);
                if (i == 0) {
                    make.top.equalTo(self.messageLab.mas_bottom).offset(25 + verticalMargin);
                }
                else {
                    make.top.equalTo(pre.mas_bottom).offset(verticalMargin);
                }
                if (i == self.btns.count - 1) {
                    make.bottom.mas_equalTo(-verticalMargin);
                }
            }];
            
            pre = btn;
        }
    }
}

- (void)createBtnWithTitle:(NSString *)title
                      titleColor:(UIColor *)titleColor
                 backgroundColor:(UIColor *)backgroundColor
                    borderColor:(UIColor *)borderColor
                    borderRadius:(CGFloat)borderRadius
               dismissAfterClick:(BOOL)dismissAfterClick
                     actionBlock:(void(^)(void))actionBlock {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    ///默认按钮标题颜色
    if (!titleColor) titleColor = [UIColor whiteColor];
    ///默认背景色
    if (!backgroundColor) backgroundColor = [UIColor whiteColor];
    ///默认边框色
    if (!borderColor) borderColor = [UIColor clearColor];
    
    btn.tag = 10 + self.btns.count;
    btn.layer.cornerRadius = borderRadius;
    btn.layer.borderColor = borderColor.CGColor;
    btn.layer.masksToBounds = YES;
    btn.backgroundColor = backgroundColor;
    btn.titleLabel.font = [YcoreFont systemFontOfSize:14];
    [btn setTitle:title forState:UIControlStateNormal];
    [btn setTitleColor:titleColor forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(btnClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:btn];
    [self.btns addObject:btn];
    
    ///事件模型
    YcoreMessageAlertActionModel *model = [[YcoreMessageAlertActionModel alloc] init];
    model.action = actionBlock;
    model.dismissAfterClick = dismissAfterClick;
    [self.actions addObject:model];
}

- (void)btnClicked:(UIButton *)sender {
    
    NSInteger tag = sender.tag - 10;
    if (Ycore_ValidArrayCountGreaterNum(self.actions, tag)) {
        YcoreMessageAlertActionModel *model = self.actions[tag];
        if (model.dismissAfterClick) {
            [super dismiss];
        }
        if (model.action) {
            model.action();
        }
    }
    else {
        [super dismiss];
    }
}

- (YcoreMessageAlertString)title {
    return ^(NSString *str){
        self.titleLab.text = str;
        return self;
        
    };
}

- (YcoreMessageAlertAlignment)titleAlignment {
    return ^(NSTextAlignment alignment){
        self.titleLab.textAlignment = alignment;
        return self;
    };
}

- (YcoreMessageAlertString)message {
    return ^(NSString *str){
        self.messageLab.text = str;
        return self;
    };
}

- (YcoreMessageAlertAttributeString)attributeMessage {
    return ^(NSAttributedString *str){
        self.messageLab.attributedText = str;
        return self;
    };
}

- (YcoreMessageAlertAlignment)messageAlignment {
    return ^(NSTextAlignment alignment){
        self.messageLab.textAlignment = alignment;
        return self;
    };
}

- (YcoreMessageAlertAction)confirmAction {
    return ^(NSString *str, void(^action)(void)){
        NSString *title = str ? str : @"确定";
        return self.customAction(title, [UIColor whiteColor], Ycore_MainColor, nil, 5, YES, action);
    };
}

- (YcoreMessageAlertAction)cancelAction {
    return ^(NSString *str, void(^action)(void)){
        NSString *title = str ? str : @"取消";
        return self.customAction(title, [UIColor whiteColor], ycore_ColorHex(@"#0282D7"), nil, 5, YES, action);
    };
}

- (YcoreMessageAlertAction)shareAction {
    return ^(NSString *str, void(^action)(void)){
        NSString *title = str ? str : @"分享至微信";
        return self.customAction(title, Ycore_MainColor, ycore_ColorHex(@"#FFEDF2"), Ycore_MainColor, 5, NO, action);
    };
}

- (YcoreMessageCustomAlertAction)customAction {
    return ^(NSString * actionTitle, UIColor * actionTitleColor, UIColor * actionBackgroundColor, UIColor * actionBorderColor, CGFloat actionborderRadius, BOOL dismissAfterClick, void(^_Nullable action)(void)){
        [self createBtnWithTitle:actionTitle
                      titleColor:actionTitleColor
                 backgroundColor:actionBackgroundColor
                     borderColor:actionBorderColor
                    borderRadius:actionborderRadius
               dismissAfterClick:dismissAfterClick
                     actionBlock:action];
        return self;
    };
}

- (void (^)(void))showAction {
    return ^(void) {
        [self show];
    };
}


#pragma mark - 懒加载
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] init];
        _contentView.backgroundColor = [UIColor whiteColor];
        [self addSubview:_contentView];
    }
    return _contentView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = [YcoreFont boldSystemFontOfSize:13];
        _titleLab.textColor = Ycore_TextColor_Title;
        _titleLab.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_titleLab];
    }
    return _titleLab;
}

- (YcoreButton *)closeBtn {
    if (!_closeBtn) {
        _closeBtn = [[YcoreButton alloc] init];
        _closeBtn.hidden = YES;
        CGFloat height = [YcoreDeviceUtil isPad] ? 25 : 15;
        _closeBtn.imageSize = CGSizeMake(height, height);
        _closeBtn.aligmentType = YcoreButtonContentAligmentTypeCenter;
        [_closeBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_hud_close"] forState:UIControlStateNormal];
        [_closeBtn addTarget:self action:@selector(dismiss) forControlEvents:UIControlEventTouchUpInside];
        [self.contentView addSubview:_closeBtn];
    }
    return _closeBtn;
}

- (UIView *)line {
    if (!_line) {
        _line = [[UIView alloc] init];
        _line.backgroundColor = Ycore_DivColor;
        [self.contentView addSubview:_line];
    }
    return _line;
}

- (UITextView *)messageLab {
    if (!_messageLab) {
        _messageLab = [[UITextView alloc] init];
        _messageLab.font = [YcoreFont systemFontOfSize:14];
        _messageLab.textColor = Ycore_TextColor_Title;
        _messageLab.scrollEnabled = NO;
        _messageLab.editable = NO;
        _messageLab.selectable = NO;
        _messageLab.showsVerticalScrollIndicator = NO;
        _messageLab.textAlignment = NSTextAlignmentCenter;
        [self.contentView addSubview:_messageLab];
    }
    return _messageLab;
}

- (NSMutableArray *)btns {
    if (!_btns) {
        _btns = [NSMutableArray array];
    }
    return _btns;
}

- (NSMutableArray<YcoreMessageAlertActionModel *> *)actions {
    if (!_actions) {
        _actions = [NSMutableArray array];
    }
    return _actions;
}
@end

@implementation YcoreMessageAlertActionModel

@end
