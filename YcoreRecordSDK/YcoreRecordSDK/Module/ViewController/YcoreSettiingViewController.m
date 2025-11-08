//
//  YcoreSettiingViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/28.
//

#import "YcoreSettiingViewController.h"

#import "YcoreUserManager.h"

///logic
#import "YcoreSettingLogic.h"

///view
#import "YcoreTryTTSAlert.h"
#import "YcoreMessageAlert.h"
#import <MJRefresh/MJRefresh.h>
#import "YcoreSettingHeaderView.h"
#import "YcoreSettingTableViewCell.h"

///vc
#import "YcoreWebViewController.h"

#import "YcoreLogListViewController.h"
#import "YcoreUploadingCertificatesViewController.h"

@interface YcoreSettiingViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic,strong) YcoreSettingHeaderView *headerView;
@property (nonatomic,strong) UITableView *tableView;

@property (nonatomic,strong) YcoreSettingLogic *logic;

@end

@implementation YcoreSettiingViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.hiddenNaviBar = YES;
    [self setupView];
    
    [self.tableView.mj_header beginRefreshing];;
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.logic stopTTS];
}

#pragma mark ————— UITableViewDataSource —————
-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return self.logic.dataSource.count + 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    NSInteger number = 1;
    if (Ycore_ValidArrayCountGreaterNum(self.logic.dataSource, section)) {
        number = [self.logic.dataSource[section] count];
    }
    return number;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    if (Ycore_ValidArrayCountGreaterNum(self.logic.dataSource, indexPath.section)) {
        YcoreSettingTableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"YcoreSettingTableViewCell" forIndexPath:indexPath];
        NSArray *rows = self.logic.dataSource[indexPath.section];
        if (Ycore_ValidArrayCountGreaterNum(rows, indexPath.row)) {
            YcoreSettingTableViewCellModel *model = rows[indexPath.row];
            cell.model = model;
        }
        return cell;
    }
    else {
        UITableViewCell *cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:nil];
        cell.textLabel.text = @"退出登录";
        cell.textLabel.font = [YcoreFont systemFontOfSize:16];
        cell.textLabel.textColor = Ycore_TextColor_SubTitle;
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        return cell;
    }
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (Ycore_ValidArrayCountGreaterNum(self.logic.dataSource, indexPath.section)) {
        if (indexPath.section == 0) {
            NSArray *modelList = self.logic.dataSource[indexPath.section];
            if (Ycore_ValidArrayCountGreaterNum(modelList, indexPath.row)) {
                YcoreSettingTableViewCellModel *cellModel = self.logic.dataSource[indexPath.section][indexPath.row];
                [self jumpViewControllerWithModel:cellModel];
            }
        }
        else if (indexPath.section == 1) {
            switch (indexPath.row) {
                case 0:
                    [self.logic chooseTTSVoice];
                    break;
                case 1:
                    [self.logic chooseTTSSpeed];
                    break;
                case 2:
                    [self tryTTS];
                    break;
                    
                default:
                    break;
            }
        }
        
        else if (indexPath.section == 3) {
            YcoreLogListViewController *vc = [[YcoreLogListViewController alloc] init];
            [self.navigationController pushViewController:vc animated:YES];
        }
    }
    else {
        [self logout];
    }
}

#pragma mark — 初始化页面
- (void)setupView
{
    self.tableView.tableHeaderView = self.headerView;
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
}

#pragma mark — ohter

- (void)logout {
    [YcoreMessageAlert alert].title(@"提示").message(@"确定退出登录吗？").confirmAction(@"确定", ^{
        ///退出登录
        [self.logic logout];
    }).cancelAction(@"取消", ^{
        
    }).showAction();
}

- (void)tryTTS {
    Ycore_WeakSelf(self)
    [YcoreTryTTSAlert sharedInstance].closeBlock = ^{
        [weakself.logic stopTTS];
    };
    [[YcoreTryTTSAlert sharedInstance] show];
    [self.logic tryTTSWithCompletion:^(YCOBaseError * _Nullable error) {
        [[YcoreTryTTSAlert sharedInstance] dismiss];
        
        if (error)
            [weakself.hud warningWithMessaege:error.localizedDescription];
    }];
}

- (void)jumpViewControllerWithModel:(YcoreSettingTableViewCellModel *)cellModel {
    
    if ([cellModel.title isEqualToString:@"证件上传"]) {
        YcoreUploadingCertificatesViewController *vc = [[YcoreUploadingCertificatesViewController alloc] init];
        [self.navigationController pushViewController:vc animated:YES];
    }
    else {
        YcoreWebViewController *vc = [[YcoreWebViewController alloc] init];
        vc.type = YcoreWebUrlType_Null;
        vc.url = cellModel.skipUrl;
        vc.title = cellModel.title;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

- (void)headerRefreshing {
    Ycore_WeakSelf(self)
    [self.logic refreshWithCompletion:^(YCOBaseError * _Nullable error) {
        [weakself.tableView.mj_header endRefreshing];
        [weakself.tableView reloadData];
        if (error)
            [weakself.hud warningWithMessaege:error.localizedDescription];
    }];
}


#pragma mark - 懒加载
- (YcoreSettingHeaderView *)headerView {
    if (!_headerView) {
        _headerView = [[YcoreSettingHeaderView alloc] initWithFrame:CGRectMake(0, 0, Ycore_ScreenWidth, Ycore_ScreenWidth * (153/360.0))];
    }
    return _headerView;
}

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.separatorColor = Ycore_DivColor;
        _tableView.rowHeight = Ycore_Height(50);
        _tableView.separatorInset = UIEdgeInsetsMake(0, 15, 0, 15);
        [self.view addSubview:_tableView];
        [_tableView registerClass:[YcoreSettingTableViewCell class] forCellReuseIdentifier:@"YcoreSettingTableViewCell"];
        
        MJRefreshNormalHeader *header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(headerRefreshing)];
        header.automaticallyChangeAlpha = YES;
        _tableView.mj_header = header;
    }
    return _tableView;
}

- (YcoreSettingLogic *)logic {
    if (!_logic) {
        _logic = [[YcoreSettingLogic alloc] init];
        
        Ycore_WeakSelf(self)
        _logic.chooseVoiceRoleBlock = ^{
            [weakself.tableView reloadData];
        };
        _logic.chooseVoiceSpeedBlock = ^{
            [weakself.tableView reloadData];
        };
        _logic.ttsFinishedBlock = ^(YCOBaseError * _Nullable error) {
            NSLog(@"-------xxxxxxx");
            [[YcoreTryTTSAlert sharedInstance] dismiss];
            if (error) {
                [weakself.hud warningWithMessaege:error.localizedDescription];
            }
        };
    }
    return _logic;
}

@end
