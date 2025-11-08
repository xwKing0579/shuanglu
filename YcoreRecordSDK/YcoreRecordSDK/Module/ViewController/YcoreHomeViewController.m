//
//  YcoreHomeViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreHomeViewController.h"

///util
#import "YcoreUserManager.h"

///vc
#import "YcoreTransactionViewController.h"
#import "YcoreTransactionListViewController.h"

///view
#import "YcoreHomeHeaderView.h"

///manager
#import "YCOHttpManager.h"
#import "YcoreTransactionUploadManager.h"

//debug
#import "YcoreShareManager.h"
#import "YcoreImagePickerViewController.h"


@interface YcoreHomeViewController ()

@property (nonatomic,strong) YcoreTransactionListViewController *transactionListVC;
@property (nonatomic,strong) YcoreHomeHeaderView *headerView;
@property (nonatomic,strong) UIButton *addBtn;

@end

@implementation YcoreHomeViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [[YcoreTransactionUploadManager shareInstance] reloadTask];
    
    // 更新config
    if ([YcoreUserManager sharedInstance].isLogin)
        [[YcoreUserManager sharedInstance] getConfigWithCompletion:nil];
    
    self.hiddenNaviBar = YES;
    
    [self setupView];
    
    [self getBanner];
}

- (void)getBanner {
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getBannerWithSuccess:^(NSArray * _Nonnull array) {
        weakself.headerView.bannerList = array;
    } failure:^(YCOBaseError * _Nonnull error) {
        NSLog(@"---- get banner fail：%@", error);
    }];
}

- (void)addBtnClicked {
    YcoreTransactionViewController *vc = [[YcoreTransactionViewController alloc] init];
    YcoreTransactionBean *transaction = [[YcoreTransactionBean alloc] init];
    NSDate *currentDate = [NSDate date];
    transaction.createTime = currentDate;
    transaction.updateTime = currentDate;
    transaction.uploadState = YcoreUploadStateNotUpload;
    transaction.account = [YcoreUserManager sharedInstance].agentCode;
    transaction.appntName = [YcoreUserManager sharedInstance].agentName;
    vc.transaction = transaction;
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.and.left.and.right.equalTo(self.view);
    }];
    
    [self.transactionListVC.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom);
        make.left.and.right.and.bottom.equalTo(self.view);
    }];
    
    [self.addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-25);
        make.bottom.mas_equalTo(-15);
        make.height.and.width.mas_equalTo(54);
    }];
}

#pragma mark - 懒加载
- (YcoreTransactionListViewController *)transactionListVC {
    if (!_transactionListVC) {
        _transactionListVC = [[YcoreTransactionListViewController alloc] init];
        [self.view addSubview:_transactionListVC.view];
        [self addChildViewController:_transactionListVC];
        
        
        Ycore_WeakSelf(self)
        _transactionListVC.scrollStateDidChangeBlock = ^(BOOL isUp) {
            ///上滑时不显示创建新单的按钮
            weakself.addBtn.hidden = isUp;
        };
    }
    return _transactionListVC;
}

- (YcoreHomeHeaderView *)headerView {
    if (!_headerView) {
        _headerView = [[YcoreHomeHeaderView alloc] init];
        _headerView.bannerList = nil;
        [self.view addSubview:_headerView];
    }
    return _headerView;
}

- (UIButton *)addBtn {
    if (!_addBtn) {
        _addBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_addBtn setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_home_add"] forState:UIControlStateNormal];
        [_addBtn addTarget:self action:@selector(addBtnClicked) forControlEvents:UIControlEventTouchUpInside];
        [self.view addSubview:_addBtn];
    }
    return _addBtn;
}

@end
