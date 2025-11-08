//
//  LogViewController.m
//  Demo
//
//  Created by 王祥伟 on 2024/12/20.
//

#import "LogViewController.h"
#import <Masonry/Masonry.h>
#import "BFLogManager.h"
#import "LogTableViewCell.h"
#import "LogDetailViewController.h"
#import "UIViewController+Category.h"

@interface LogViewController ()<UITableViewDelegate,UITableViewDataSource>
@property (nonatomic, strong) UIView *topView;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray *data;
@end

@implementation LogViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.title = @"日志";
    [self setUpSubViews];
}

- (void)setUpSubViews{
    
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"删除" style:UIBarButtonItemStyleDone target:self action:@selector(removeLogData)];
    self.data = BFLogManager.data;
    [self.tableView reloadData];
    
    UISwitch *switchOn = [[UISwitch alloc] init];
    [switchOn addTarget:self action:@selector(clickSwitchOn:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:switchOn];
    [switchOn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-20);
        make.bottom.mas_equalTo(-120);
        make.height.mas_equalTo(30);
        make.width.mas_greaterThanOrEqualTo(50);
    }];
}

- (void)clickSwitchOn:(UISwitch *)sender{
    [[NSUserDefaults standardUserDefaults] setValue:@(sender.isOn) forKey:@"kLogNetwork"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

- (void)removeLogData{
    [BFLogManager removeData];
    self.data = BFLogManager.data;
    [self.tableView reloadData];
}

#pragma mark -- UITableViewDelegate,UITableViewDataSource
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section{
    return self.data.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath{
    LogTableViewCell *cell = [LogTableViewCell initWithTableView:tableView];
    cell.model = self.data[indexPath.row];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    LogDetailViewController *vc = [LogDetailViewController new];
    BFLogModel *model = self.data[indexPath.row];
    vc.model = model;
    [self.navigationController pushViewController:vc animated:YES];
}

- (UIView *)topView{
    if (!_topView){
        _topView = [[UIView alloc] init];
        [self.view addSubview:_topView];
        [_topView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.mas_equalTo(0);
            make.height.mas_equalTo(UIViewController.topHeight);
        }];
        
        UILabel *label = [[UILabel alloc] init];
        label.textColor = UIColor.blackColor;
        label.textAlignment = NSTextAlignmentCenter;
        label.text = self.title;
        [_topView addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(UIViewController.statusBarHeight);
            make.left.right.bottom.mas_equalTo(0);
        }];
        
        UIButton *backBtn = [[UIButton alloc] init];
        [backBtn setImage:[UIImage imageNamed:@"back"] forState:UIControlStateNormal];
        [backBtn addTarget:self action:@selector(clickBackAction) forControlEvents:UIControlEventTouchUpInside];
        [_topView addSubview:backBtn];
        [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(20);
            make.top.mas_equalTo(UIViewController.statusBarHeight);
            make.bottom.mas_equalTo(0);
            make.width.mas_equalTo(backBtn.mas_height);
        }];
    }
    return _topView;
}

- (void)clickBackAction{
    [self.navigationController popViewControllerAnimated:YES];
}

- (UITableView *)tableView{
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleGrouped];
        _tableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 0.01)];
        _tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, self.view.frame.size.width, 0.01)];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.showsHorizontalScrollIndicator = NO;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.rowHeight = UITableViewAutomaticDimension;
        _tableView.backgroundColor = UIColor.whiteColor;
        if (@available(iOS 11.0, *)) {
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        }
        if (@available(iOS 15.0, *)) {
            _tableView.sectionHeaderTopPadding = 0;
        }
        [self.view addSubview:_tableView];
        [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.mas_equalTo(0);
            
        }];
    }
    return _tableView;
}

@end
