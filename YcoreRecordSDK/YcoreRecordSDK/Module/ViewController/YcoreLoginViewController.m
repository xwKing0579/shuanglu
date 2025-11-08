//
//  YcoreLoginViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreLoginViewController.h"

#import "YcoreNotificationConfig.h"

///util
#import "YCOHttpManager.h"
#import "YcoreUserManager.h"
#import "YcoreShareManager.h"

///view
#import "YcoreAgreementView.h"
#import "YcoreLoginInputView.h"
#import "YcoreLoginHeaderView.h"
#import "UIButton+YcoreAdd.h"
#import "UIColor+YcoreAdd.h"

///vc
#import "YcoreWebViewController.h"
#import "YcoreBaseUrlSettingViewController.h"

@interface YcoreLoginViewController ()

@property (nonatomic,strong) YcoreLoginHeaderView *headerView;
@property (nonatomic,strong) YcoreLoginInputView *accountView;
@property (nonatomic,strong) YcoreLoginInputView *pwdView;
@property (nonatomic,strong) UIButton *loginBtn;

@property (nonatomic,strong) YcoreAgreementView *agreementView;

@property (nonatomic,strong) UIButton *settingBtn;

@end

@implementation YcoreLoginViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupView];
    [self addNotification];
}

- (void)loginBtnClicked {
    
    Ycore_WeakSelf(self)
    [self.hud loadingWithMessage:@"登录中..."];
    [[YCOHttpManager sharedInstance] loginWithAccount:self.accountView.text
                                             password:self.pwdView.text
                                              success:^(NSDictionary * _Nonnull responseObject) {
        [weakself.hud successWithMessage:@"登录成功"];
        [[YcoreUserManager sharedInstance] saveOrUpdateLoginInfo:responseObject];
        [[NSNotificationCenter defaultCenter] postNotificationName:YcoreLoginStateDidChangeNotification object:nil];
    }
                                              failure:^(YCOBaseError * _Nonnull error) {
        [weakself.hud warningWithMessaege:error.localizedDescription];
    }];
}

- (void)settingBtnClicked {
    YcoreBaseUrlSettingViewController *vc = [[YcoreBaseUrlSettingViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)textFieldTextDidChanged {
    [self updateLoginBtnEnableValue];
}

- (void)addNotification {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textFieldTextDidChanged) name:UITextFieldTextDidChangeNotification object:nil];
}

- (void)updateLoginBtnEnableValue {
    self.loginBtn.yc_enable = Ycore_ValidString(self.accountView.text) && Ycore_ValidString(self.pwdView.text) && self.agreementView.isSelected;
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.accountView.text = [[YcoreUserManager sharedInstance] getAccountOfLastLogined];
    
    if ([YcoreConfiguration sharedInstance].isDebug) {
        self.accountView.text = @"licai";
        self.pwdView.text = @"a123456a";
    }
    
    self.hiddenNaviBar = YES;
    self.view.backgroundColor = [UIColor whiteColor];
    
    [self updateLoginBtnEnableValue];
    
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.equalTo(self.view);
        make.height.equalTo(self.headerView.mas_width).multipliedBy(208/360.0);
    }];
    
    [self.accountView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(33);
        make.height.mas_equalTo(Ycore_Height(30));
        make.centerX.equalTo(self.view);
        make.top.equalTo(self.headerView.mas_bottom).offset(55);
    }];
    
    [self.pwdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.accountView.mas_bottom).offset(15);
        make.left.and.right.and.height.equalTo(self.accountView);
    }];
    
    [self.agreementView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.height.mas_equalTo(45);
        make.top.equalTo(self.pwdView.mas_bottom);
    }];
    
    [self.loginBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.height.mas_equalTo(45);
        make.left.mas_equalTo(35);
        make.top.equalTo(self.agreementView.mas_bottom).offset(30);
    }];
    
//    [self.settingBtn mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.width.mas_equalTo(150);
//        make.height.right.equalTo(self.loginBtn);
//        make.top.equalTo(self.loginBtn.mas_bottom).offset(20);
//    }];
}

#pragma mark - 懒加载
-(YcoreLoginHeaderView *)headerView {
    if (!_headerView) {
        _headerView = [[YcoreLoginHeaderView alloc] init];
        [self.view addSubview:_headerView];
    }
    return _headerView;
}

-(YcoreLoginInputView *)accountView {
    if (!_accountView) {
        _accountView = [[YcoreLoginInputView alloc] init];
        _accountView.leftImage = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_login_account"];
        _accountView.placeholder = @"请输入用户名/账号";
        [self.view addSubview:_accountView];
    }
    return _accountView;
}

- (YcoreLoginInputView *)pwdView {
    if (!_pwdView) {
        _pwdView = [[YcoreLoginInputView alloc] init];
        _pwdView.leftImage = [[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_login_pwd"];
        _pwdView.placeholder = @"请输入密码";
        _pwdView.secureTextEntry = YES;
        [self.view addSubview:_pwdView];
    }
    return _pwdView;
}

- (UIButton *)loginBtn {
    if (!_loginBtn) {
        _loginBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _loginBtn.backgroundColor = Ycore_MainColor;
        _loginBtn.layer.cornerRadius = 22.5;
        _loginBtn.layer.masksToBounds = YES;
        _loginBtn.titleLabel.font = [YcoreFont systemFontOfSize:17];
        [_loginBtn setTitle:@"登录" forState:UIControlStateNormal];
        [_loginBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_loginBtn addTarget:self action:@selector(loginBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_loginBtn];
    }
    return _loginBtn;
}

- (YcoreAgreementView *)agreementView {
    if (!_agreementView) {
        _agreementView = [[YcoreAgreementView alloc] init];
        [self.view addSubview:_agreementView];
        
        Ycore_WeakSelf(self)
        _agreementView.selectedStateDidChangedBlock = ^(BOOL isSelected) {
            [weakself updateLoginBtnEnableValue];
        };
        _agreementView.textClickedBlock = ^{
            YcoreWebViewController *vc = [[YcoreWebViewController alloc] init];
            vc.type = YcoreWebUrlType_Protocol;
            [weakself.navigationController pushViewController:vc animated:YES];
        };
    }
    return _agreementView;
}

- (UIButton *)settingBtn {
    if (!_settingBtn) {
        _settingBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _settingBtn.layer.cornerRadius = 22.5;
        _settingBtn.layer.masksToBounds = YES;
        _settingBtn.titleLabel.font = [YcoreFont systemFontOfSize:13];
        [_settingBtn setTitle:@"设置环境" forState:UIControlStateNormal];
        [_settingBtn setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
        [_settingBtn addTarget:self action:@selector(settingBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_settingBtn];
    }
    return _settingBtn;
}
@end
