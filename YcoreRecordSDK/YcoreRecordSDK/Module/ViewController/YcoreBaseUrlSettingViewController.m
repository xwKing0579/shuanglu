//
//  YcoreBaseUrlSettingViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2022/8/17.
//

#import "YcoreBaseUrlSettingViewController.h"

#import "YcoreUserManager.h"
#import "YcoreConfiguration+URL.h"

#import "UIButton+YcoreAdd.h"

@interface YcoreBaseUrlSettingViewController ()

@property (nonatomic,strong) UITextField *baseUrlTF;

@property (nonatomic,strong) UIButton *sureBtn;

@end

@implementation YcoreBaseUrlSettingViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.title = @"设置环境地址";
    
    [self addNotification];
    
    [self setupView];
}

- (void)dealloc {
    [self removeNotification];
}

- (void)sureBtnClicked {
    [YcoreUserManager sharedInstance].baseUrl = self.baseUrlTF.text;
    
    Ycore_WeakSelf(self)
    [self.hud successWithMessage:@"设置成功" dismissBlock:^{
        [weakself backBtnClicked];
    }];
}

- (void)textFieldTextDidChanged {
    [self updateBtnEnableValue];
}

- (void)addNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textFieldTextDidChanged) name:UITextFieldTextDidChangeNotification object:nil];
}

- (void)removeNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)updateBtnEnableValue {
    self.sureBtn.yc_enable = Ycore_ValidString(self.baseUrlTF.text);
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.baseUrlTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(Ycore_TopHeight + 50);
        make.centerX.equalTo(self.view);
        make.left.mas_equalTo(15);
        make.height.mas_equalTo(50);
    }];
    
    
    [self.sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.height.mas_equalTo(45);
        make.width.mas_equalTo(150);
        make.top.equalTo(self.baseUrlTF.mas_bottom).offset(100);
    }];
}

#pragma mark - 懒加载
- (UITextField *)baseUrlTF {
    if (!_baseUrlTF) {
        _baseUrlTF = [[UITextField alloc] init];
        _baseUrlTF.textAlignment = NSTextAlignmentCenter;
        _baseUrlTF.borderStyle = UITextBorderStyleRoundedRect;
        _baseUrlTF.placeholder = @"请设置App的访问环境地址";
        _baseUrlTF.text = [YcoreConfiguration sharedInstance].baseUrl;
        [self.view addSubview:_baseUrlTF];
    }
    return _baseUrlTF;
}

- (UIButton *)sureBtn {
    if (!_sureBtn) {
        _sureBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _sureBtn.backgroundColor = Ycore_MainColor;
        _sureBtn.layer.cornerRadius = 22.5;
        _sureBtn.layer.masksToBounds = YES;
        _sureBtn.titleLabel.font = [YcoreFont systemFontOfSize:17];
        [_sureBtn setTitle:@"确认" forState:UIControlStateNormal];
        [_sureBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_sureBtn addTarget:self action:@selector(sureBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_sureBtn];
    }
    return _sureBtn;
}

@end
