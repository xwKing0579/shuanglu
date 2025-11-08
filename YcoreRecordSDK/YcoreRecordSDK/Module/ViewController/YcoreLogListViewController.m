//
//  YcoreLogListViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2023/5/15.
//

#import "YcoreLogListViewController.h"

// view
#import "LEEAlert.h"

#import "YcLogTool.h"

@interface YcoreLogListViewController ()<UITableViewDelegate, UITableViewDataSource>

@property (nonatomic,strong) NSMutableArray *logList;
@property (nonatomic,strong) UITableView *tableView;

@end

@implementation YcoreLogListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.title = @"日志";
    [self setupView];
    [self reload];
}

- (void)exportLogAtPath:(NSString *)path {
    UIActivityViewController *share = [[UIActivityViewController alloc] initWithActivityItems:@[[NSURL fileURLWithPath:path]] applicationActivities:nil];
    
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        share.popoverPresentationController.sourceView = self.view;
        share.popoverPresentationController.sourceRect = CGRectMake([UIScreen mainScreen].bounds.size.width - 50, 0, 50, self.view.frame.size.height);
        share.popoverPresentationController.permittedArrowDirections = UIPopoverArrowDirectionAny;
    }
    
    [self presentViewController:share animated:YES completion:nil];
}

- (void)deleteLogAtPath:(NSString *)path {
    [[NSFileManager defaultManager] removeItemAtPath:path error:nil];
    [self.logList removeObject:path];
}

- (void)clearAllLogFile {
    [[YcLogTool logger] clearAllLogFile];
    [self reload];
}

- (void)reload {
    NSArray *paths = [[YcLogTool logger] getAllLogFilePaths];
    
    self.logList = [NSMutableArray array];
    if (Ycore_ValidArray(paths)) [self.logList addObjectsFromArray:paths];
    
    [self.tableView reloadData];
}

#pragma mark ————— UITableViewDataSource —————

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return self.logList.count;
}

-(UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"UITableViewCell" forIndexPath:indexPath];
    if (Ycore_ValidArrayCountGreaterNum(self.logList, indexPath.row)) {
        NSString *path = self.logList[indexPath.row];
        cell.textLabel.text = path.lastPathComponent;
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (Ycore_ValidArrayCountGreaterNum(self.logList, indexPath.row)) {
        NSString *path = self.logList[indexPath.row];
        Ycore_WeakSelf(self)
        [LEEAlert actionsheet].config.LeeTitle(path.lastPathComponent).LeeAction(@"导出日志", ^{
            [weakself exportLogAtPath:path];
        }).LeeCancelAction(@"取消", ^{
        }).LeeSupportedInterfaceOrientations(UIInterfaceOrientationMaskPortrait).LeeShow();
    }
}

#pragma mark — 初始化页面
- (void)setupView
{

    self.logList = [NSMutableArray array];
    NSArray *paths = [[YcLogTool logger] getAllLogFilePaths];
    if (Ycore_ValidArray(paths)) [self.logList addObjectsFromArray:paths];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    [self addNavigationItemWithTitles:@[@"删除日志"] onLeft:NO target:self action:@selector(clearAllLogFile) tags:nil];
}

#pragma mark - 懒加载
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.rowHeight = 50;
        [_tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"UITableViewCell"];
        [self.view addSubview:_tableView];
    }
    return _tableView;
}

@end
