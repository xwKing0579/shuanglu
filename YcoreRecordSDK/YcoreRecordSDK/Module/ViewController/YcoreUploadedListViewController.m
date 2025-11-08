//
//  YcoreUploadedListViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreUploadedListViewController.h"

///vc
#import "YcoreTransactionListViewController.h"

@interface YcoreUploadedListViewController ()

@property (nonatomic,strong) YcoreTransactionListViewController *transactionListVC;

@end

@implementation YcoreUploadedListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.hiddenBackBtn = YES;
    [self setupView];
}

#pragma mark — 初始化页面
- (void)setupView
{
    [self.transactionListVC.view mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(9);
        make.left.and.bottom.and.right.equalTo(self.view);
    }];
}

#pragma mark - 懒加载
- (YcoreTransactionListViewController *)transactionListVC {
    if (!_transactionListVC) {
        _transactionListVC = [[YcoreTransactionListViewController alloc] init];
        _transactionListVC.type = YcoreTransactionViewModelTypeUploaded;
        [self.view addSubview:_transactionListVC.view];
        [self addChildViewController:_transactionListVC];
    }
    return _transactionListVC;
}

@end
