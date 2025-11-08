//
//  YcoreTransactionListViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2020/12/30.
//

#import "YcoreTransactionListViewController.h"

#import "YcLogTool.h"
#import "YcoreCmsConst.h"
#import "YCOHttpManager.h"
#import "YcoreUserManager.h"
#import "YcoreRecordSDKDef.h"
#import "YcoreTransactionDAO.h"
#import "YcoreNotificationConfig.h"
#import "YcoreResourcesBundleUtil.h"

///view
#import "YcoreProgressHUD.h"
#import "YcoreMessageAlert.h"
#import <MJRefresh/MJRefresh.h>
#import "UIScrollView+YcoreAdd.h"
#import "YcoreTransactionListCollectionViewCell.h"

///model
#import "YcoreTransactionViewModel.h"
#import "YcoreTransactionUploadTask.h"
#import "YcoreTransactionUploadManager.h"
#import "YcoreTransactionListCellModel.h"

///vc
#import "YcoreTransactionViewController.h"
#import "YcoreMediaManagerViewController.h"
#import "YcoreTransactionInfoViewController.h"
#import "YcoreRejectedTransactionViewController.h"

///request
#import "YCOHttpManager.h"
#import "YcoreGetInsuranceRequest.h"

@interface YcoreTransactionListViewController ()<UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>

@property (nonatomic,strong) NSMutableArray<YcoreTransactionListCellModel *> *dataSource;
@property (nonatomic,strong) UICollectionView *collectionView;
@property(nonatomic,strong)YcoreTransactionViewModel *transactionViewModel;
@property (nonatomic,strong) YcoreGetInsuranceRequest *request;

@end

@implementation YcoreTransactionListViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self setupView];
    [self addNotifications];
    [self updateTransactionList];

//    MJWeakSelf
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//        [weakSelf updateTransactionList];
//    });
  
}

- (void)dealloc {
    [self removeNotification];
}

-(void)addNotifications {
    if (self.type == YcoreTransactionViewModelTypeUploaded) {
//        ///上传成功通知
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(transactionUploadSucceed:) name:YcoreTransactionUploadSucceedNotification object:nil];
    }
    else if (self.type == YcoreTransactionViewModelTypeHome) {
        ///上传成功通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(transactionUploadSucceed:) name:YcoreTransactionUploadSucceedNotification object:nil];
        ///开始上传通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(newTransactionWillUpload:) name:YcoreNewTransactionWillUploadNotification object:nil];
        ///上传进度改变通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(uploadProgressChanged:) name:YcoreUploadProgressChangedNotification object:nil];
        ///单个保单上传失败通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(transactionUploadFailed:) name:YcoreTransactionUploadFailedNotification object:nil];
        ///因网络变化，导致所有上传中的保单上传失败通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(allTransactionUploadFailed:) name:YcoreAllTransactionUploadFailedNotification object:nil];
        ///上传文件合并中通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(transactionUploadMerging:) name:YcoreTransactionUploadMergingNotification object:nil];
        ///删除视频通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(deletedVideo:) name:YcoreRecordDeleteVideoNotification object:nil];
        ///录制完成通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reload) name:YcoreRecordDidFinishNotification object:nil];
        ///创建新的保单通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reload) name:YcoreCreateNewNotification object:nil];
        // 刷新保单列表数据通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(updateTransactionList) name:YcoreTransactionHomeListNeedUpdateFromServiceNotification object:nil];
    }
    
    ///从后台更新保通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(reload) name:YcoreTransactionDidUpdateFromServiceNotification object:nil];
}

- (void)removeNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)reload {
    
    [self.dataSource removeAllObjects];
    
    [self.transactionViewModel loadAllTransactions];
    
    for (NSInteger i = 0; i < [_transactionViewModel getAllTransactionCount]; i++) {
        YcoreTransactionBean *transaction = [_transactionViewModel getTransactionAtIndex:i];
        YcoreTransactionListCellModel *model = [YcoreTransactionListCellModel cellModelWithTransaction:transaction viewModelType:self.type];
        [self.dataSource addObject:model];
    }
    
    if (Ycore_ValidArray(self.dataSource)) {
        [self.collectionView dismissDefaultPages];
    }
    else {
        [self.collectionView showDefaultPages];
    }
    [self.collectionView reloadData];
}

/** cell中按钮点击事件处理 */
- (void)cellBtnClickedWithActionType:(YcoreTransactionListBtnItemActionType)type atIndex:(NSInteger)index {
    YcoreTransactionBean *transaction = [_transactionViewModel getTransactionAtIndex:index];
    switch (type) {
            ///回放
        case YcoreTransactionListBtnItemActionType_Replay:
            
            break;
        case YcoreTransactionListBtnItemActionType_Upload:
            [self uploadTransaction:transaction];
            break;
            ///重新上传
        case YcoreTransactionListBtnItemActionType_Reupload:
            [self retryUploadTransaction:transaction];
            break;
        case YcoreTransactionListBtnItemActionType_Recommit:
            [self commitTransaction:transaction];
            break;
            ///编辑
        case YcoreTransactionListBtnItemActionType_Edit:
            [self editTransaction:transaction];
            break;
            ///删除
        case YcoreTransactionListBtnItemActionType_Delete:
            [self deleteTTransaction:transaction];
            break;
            ///查看驳回原因
        case YcoreTransactionListBtnItemActionType_SeeTheReasonOfRejection:
            [self SeeTheReasonOfRejectionWithTransaction:transaction];
            break;
            ///选中
        case YcoreTransactionListBtnItemActionType_Selected:
            [self selectTransaction:transaction];
            break;
            
        default:
            break;
    }
}

/** 重新加载保单 */
- (void)reloadTransactionWithId:(NSString *)transactionId {
    NSInteger index = [_transactionViewModel getTransactionIndexWithId:transactionId];
    if(Ycore_ValidArrayCountGreaterNum(self.dataSource, index)){
        YcoreTransactionListCellModel *model = [YcoreTransactionListCellModel cellModelWithTransaction:[YcoreTransactionDAO getTransactionById:transactionId] viewModelType:self.type];
        [self.dataSource replaceObjectAtIndex:index withObject:model];
        [self.collectionView reloadItemsAtIndexPaths:@[[NSIndexPath indexPathForItem:index inSection:0]]];
    }
}

/** 重新上传 */
- (void)retryUploadTransaction:(YcoreTransactionBean *)transaction {
    if (!Ycore_ValidString([YcoreUserManager sharedInstance].cmsUrl)) {
        [[YcoreUserManager sharedInstance] getConfigWithCompletion:^(NSError *err) {
            if (!err) {
                [self retryUploadTransaction:transaction];
            }
            else {
                [self.hud warningWithMessaege:@"无法获取上传地址，请稍后重试"];
            }
        }];
        return;
    }
    
    transaction.uploadState = YcoreUploadStateWaitingUpload;
    transaction.updateTime = [NSDate date];
    [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
    
    YcoreTransactionUploadTask *uploadTask = [[YcoreTransactionUploadTask alloc] initWithTransaction:transaction];
    [[YcoreTransactionUploadManager shareInstance] addUploadTask:uploadTask];
    
    [self reloadTransactionWithId:transaction.transactionId];
}

/** 提交保单至VCS */
- (void)commitTransaction:(YcoreTransactionBean *)transaction {
    YcLogInfo(@"%@ %@, transactionId == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), transaction.transactionId);
    transaction.uploadState = YcoreUploadStateCommiting;
    [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
    [self reloadTransactionWithId:transaction.transactionId];
    
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] commitTransactionToVCSWithTransactionId:transaction.transactionId
                                                                     success:^(NSDictionary * _Nonnull responseObject) {
        YcLogInfo(@"提交保单至VCS成功后删除保单, transactionId == %@", transaction.transactionId);
        [transaction deleteAllRelatedInfo];
        transaction.uploadState = YcoreUploadStateUploaded;
        transaction.updateTime = [NSDate date];
        [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
        [weakself headerRefreshing];
    }
                                                                     failure:^(YCOBaseError * _Nonnull error) {
        
        [weakself.hud warningWithMessaege:error.localizedDescription];
        transaction.uploadState = YcoreUploadStateFailedCommit;
        transaction.updateTime = [NSDate date];
        [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
        [weakself reloadTransactionWithId:transaction.transactionId];
    }];
}

/** 上传保单 */
- (void)uploadTransaction:(YcoreTransactionBean *)transaction {
    if (!Ycore_ValidString([YcoreUserManager sharedInstance].cmsUrl)) {
        [[YcoreUserManager sharedInstance] getConfigWithCompletion:^(NSError *err) {
            if (!err) {
                [self uploadTransaction:transaction];
            }
            else {
                [self.hud warningWithMessaege:@"无法获取上传地址，请稍后重试"];
            }
        }];
        return;
    }
    transaction.uploadState = YcoreUploadStateWaitingUpload;
    transaction.updateTime = [NSDate date];
    [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
    /** 添加到上传管理中 */
    YcoreTransactionUploadTask *uploadTask = [[YcoreTransactionUploadTask alloc] init];
    uploadTask.transaction = transaction;
    uploadTask.taskState = YcoreTransactionTaskStateWaiting;
    [[YcoreTransactionUploadManager shareInstance] addUploadTask:uploadTask];
    //更新未上传列表
    [self reload];
}

/** 编辑保单 */
- (void)editTransaction:(YcoreTransactionBean *)transacttion {
    
    if (self.type == YcoreTransactionViewModelTypeHome) {
        YcoreTransactionViewController *vc = [[YcoreTransactionViewController alloc] init];
        vc.transaction = transacttion;
        vc.isEditing = YES;
        [self.navigationController pushViewController:vc animated:YES];
    }
}

/** 进入媒体管理页面 */
- (void)showTransactionInfoWithTransaction:(YcoreTransactionBean *)transacttion {
    YcoreTransactionInfoViewController *vc = [[YcoreTransactionInfoViewController alloc] init];
    vc.transactionId = transacttion.transactionId;
    [self.navigationController pushViewController:vc animated:YES];
}

/** 查看驳回原因 */
- (void)SeeTheReasonOfRejectionWithTransaction:(YcoreTransactionBean *)transaction {
    YcoreRejectedTransactionViewController *vc = [[YcoreRejectedTransactionViewController alloc] init];
    vc.transaction = transaction;
    [self.navigationController pushViewController:vc animated:YES];
}

/** 删除保单 */
- (void)deleteTTransaction:(YcoreTransactionBean *)transaction {
    Ycore_WeakSelf(self)
    [YcoreMessageAlert alert].title(@"提示").message(@"删除后业务单和相关视频都将无法找回，您确定要删除该业务单么？").confirmAction(@"确认", ^{
        [weakself.hud loadingWithMessage:@"删除中..."];
        if (transaction.uploadState == YcoreUploadStateInUploading) {
            [[YcoreTransactionUploadManager shareInstance] cancelTransactionUploadWithId:transaction.transactionId];
        }
        [[YCOHttpManager sharedInstance] deleteToDoTransactionWithBusinessKey:transaction.businessKey success:^(NSDictionary * _Nonnull responseObject) {
            [weakself.hud successWithMessage:@"删除成功"];
            YcLogInfo(@"首页手动删除保单, transactionId == %@", transaction.transactionId);
            [transaction deleteAllRelatedInfo];
            [YcoreTransactionDAO deleteTransaction:transaction];
            [weakself reload];
        } failure:^(YCOBaseError * _Nonnull error) {
            [weakself.hud warningWithMessaege:error.localizedDescription];
        }];
    }).cancelAction(@"取消", ^{
        
    }).showAction();
}

/** 选中 */
- (void)selectTransaction:(YcoreTransactionBean *)transaction {
    YcLogInfo(@"%@ %@, transaction == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), [transaction yy_modelToJSONString]);
    switch (self.type) {
        case YcoreTransactionViewModelTypeHome:
            [self showTransactionInfoWithTransaction:transaction];
            break;
        case YcoreTransactionViewModelTypeReject:
            [self SeeTheReasonOfRejectionWithTransaction:transaction];
            break;
            
        default:
            break;
    }
}

#pragma mark — Notification handler
/** 有新的业务单来了 */
-(void)newTransactionWillUpload:(NSNotification *)notify {
    [self reload];
}
/** 某个业务单上传的进度改变了 */
-(void)uploadProgressChanged:(NSNotification *)notify {
    NSString *transactionId = [notify.userInfo objectForKey:@"transactionId"];
    
    NSInteger index = [_transactionViewModel getTransactionIndexWithId:transactionId];
    if(Ycore_ValidArrayCountGreaterNum(self.dataSource, index)){{
        [self.collectionView reloadItemsAtIndexPaths:@[[NSIndexPath indexPathForItem:index inSection:0]]];
    }}
}

/** 业务单文件合并中 */
- (void)transactionUploadMerging:(NSNotification *)notify {
    NSString *transactionId = notify.object;
    [self reloadTransactionWithId:transactionId];
}

/** 业务单上传失败 */
-(void)transactionUploadFailed:(NSNotification *)notify {
    
    NSString *msg = [notify.userInfo objectForKey:@"msg"];
    NSString *transactionId = [notify.userInfo objectForKey:@"transactionId"];
    [self reloadTransactionWithId:transactionId];
    if (Ycore_ValidString(msg)) [[[YcoreProgressHUD alloc] init] warningWithMessaege:msg];
}

- (void)allTransactionUploadFailed:(NSNotification *)notify {
    NSString *msg = [notify.userInfo objectForKey:@"msg"];
    [self reload];
    if (Ycore_ValidString(msg)) [[[YcoreProgressHUD alloc] init] warningWithMessaege:msg];
}

/** 业务单上传成功 */
-(void)transactionUploadSucceed:(NSNotification *)notify {
    NSString *transactionId = notify.object;
    YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:transactionId];
    switch (self.type) {
        case YcoreTransactionViewModelTypeHome:
            [self commitTransaction:transaction];
            break;
            
        default:
            break;
    }
}

- (void)deletedVideo:(NSNotification *)notify {
    NSString *transactionId = notify.object;
    [self reloadTransactionWithId:transactionId];
}


#pragma mark — 刷新
- (void)headerRefreshing{
    Ycore_WeakSelf(self)
    [self.request getInsuranceListWithCompletion:^(NSError * _Nullable error) {
        [weakself.collectionView.mj_header endRefreshing];
        if (error) {
            [weakself reload];
            [YcoreProgressHUD warningWithMessaege:error.localizedDescription];
        }
        else {
            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTransactionDidUpdateFromServiceNotification object:nil];
        }
    }];
}

- (void)updateTransactionList {
    [self.collectionView.mj_header beginRefreshing];
}


#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return self.dataSource.count;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    YcoreTransactionListCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreTransactionListCollectionViewCell" forIndexPath:indexPath];
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, indexPath.item)) {
        cell.model = self.dataSource[indexPath.item];
        Ycore_WeakSelf(self)
        cell.block = ^(YcoreTransactionListBtnItemActionType type) {
            [weakself cellBtnClickedWithActionType:type atIndex:indexPath.item];
        };
    }
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat height = 0;
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, indexPath.item)) {
        YcoreTransactionListCellModel *model = self.dataSource[indexPath.item];
        height = model.cellHeight;
    }
    
    return CGSizeMake(Ycore_ScreenWidth, height);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (Ycore_ValidArrayCountGreaterNum(self.dataSource, indexPath.item)) {
        YcoreTransactionListCellModel *model = self.dataSource[indexPath.item];
        [self selectTransaction:model.transaction];
    }
}

- (void)scrollViewDidScroll:(UIScrollView *)scrollView {
    
    if (scrollView.panGestureRecognizer.state != UIGestureRecognizerStateChanged) return;
    CGPoint velocity = [scrollView.panGestureRecognizer velocityInView:scrollView.panGestureRecognizer.view];
    
    NSLog(@"----- y = %lf", velocity.y);
    
    ///是否为上滑
    BOOL isUp = velocity.y <= 0;
    NSLog(@"%@", isUp ? @"up" : @"down");
    if (self.scrollStateDidChangeBlock) {
        self.scrollStateDidChangeBlock(isUp);
    }
}


#pragma mark — 初始化页面
- (void)setupView
{
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
}

#pragma mark - 懒加载
- (UICollectionView *)collectionView {
    if (!_collectionView) {
        UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
        layout.minimumLineSpacing = 9;
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        [self.view addSubview:_collectionView];
        [_collectionView registerClass:[YcoreTransactionListCollectionViewCell class] forCellWithReuseIdentifier:@"YcoreTransactionListCollectionViewCell"];
        
        MJRefreshNormalHeader *header = [MJRefreshNormalHeader headerWithRefreshingTarget:self refreshingAction:@selector(headerRefreshing)];
        header.automaticallyChangeAlpha = YES;
        _collectionView.mj_header = header;
        
        MJRefreshBackNormalFooter *footer = [MJRefreshBackNormalFooter footerWithRefreshingTarget:self refreshingAction:@selector(footerRefreshing)];
        _collectionView.mj_footer = footer;
        _collectionView.mj_footer.hidden = YES;
        
        [_collectionView.defaultPagesView setTitle:@"还没有相关数据"];
        [_collectionView.defaultPagesView setImage:[[YcoreResourcesBundleUtil sharedInstance] imageNamed:@"ycore_default_page"]];
    }
    return _collectionView;
}

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (YcoreTransactionViewModel *)transactionViewModel {
    if (!_transactionViewModel) {
        _transactionViewModel = [[YcoreTransactionViewModel alloc] initWithViewModelType:self.type];
    }
    return _transactionViewModel;
}

- (YcoreGetInsuranceRequest *)request {
    if (!_request) {
        _request = [[YcoreGetInsuranceRequest alloc] init];
    }
    return _request;
}

@end
