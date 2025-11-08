//
//  YcoreMediaManagerViewController.m
//  YcoreRecordSDK
//
//  Created by glw on 2021/1/4.
//

#import "YcoreMediaManagerViewController.h"

#import "YcoreNotificationConfig.h"

#import "YCOHttpManager.h"
#import "YcoreRecordDataManager.h"

///DB
#import "YcoreFileDAO.h"
#import "YcoreTransactionDAO.h"

///view
#import "YcoreMessageAlert.h"
#import "YcoreMediaManagerSectionHeaderView.h"
#import "YcoreVideoCollectionViewCell.h"
#import "YcoreStartRecordCollectionViewCell.h"

///vc
#import "YcoreReadyRecordViewController.h"
#import "YcoreVideoPlayerViewController.h"

#import "YcLogTool.h"

@interface YcoreMediaManagerViewController ()<UICollectionViewDelegate, UICollectionViewDataSource>

@property (nonatomic,strong) UICollectionView *collectionView;
@property (nonatomic,strong) NSMutableArray *videoFiles;

@property (nonatomic,strong) YcoreRecordDataManager *recordManager;
@property (nonatomic,copy) NSString *city;

@end

@implementation YcoreMediaManagerViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    self.title = self.isEditing ? @"编辑业务单" : @"新建业务单";
    
    [self addNotification];
    
    [self setupView];
    
    if ([self.recordManager shouldMerge])
        [self mergeVideo];
    else
        [self reload];
}

- (void)dealloc {
    [self removeNotification];
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self reload];
}

- (void)backBtnClicked {
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)reload {
    self.videoFiles = [NSMutableArray arrayWithArray:[YcoreFileDAO getAllFileWithTransactionId:self.transactionId]];
    
    YcLogInfo(@"%@ %@, video count == %ld, videoFiles == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), self.videoFiles.count, [self.videoFiles yy_modelToJSONString]);
    
    [self.collectionView reloadData];
    
    if (self.videoFiles.count > 0 && [YcoreConfiguration sharedInstance].isDebug)
        [self addNavigationItemWithTitles:@[@"导出视频"] onLeft:NO target:self action:@selector(outputVideo) tags:nil];
    else
        [self addNavigationItemWithTitles:@[@""] onLeft:NO target:nil action:nil tags:nil];
}

- (void)getTips {
    [self.hud loadingWithMessage:@"获取话术中..."];
    Ycore_WeakSelf(self)
    [[YCOHttpManager sharedInstance] getTipsWithTransactionId:self.transactionId success:^(NSDictionary * _Nonnull responseObject) {
        
        [weakself.hud dismiss];
        weakself.recordManager.tip = [responseObject[YcoreResponseContentKey] yy_modelToJSONString];
        [weakself startRecord];
        
    } failure:^(YCOBaseError * _Nonnull error) {
        [weakself.hud dismiss];
        [YcoreMessageAlert alert].title(@"获取话术失败").message(error.localizedDescription).confirmAction(@"重试", ^{
            [weakself getTips];
        }).cancelAction(@"取消", ^{
            
        }).showAction();
    }];
}

/** 录制结束的监听回调 */
- (void)mergeVideo {
    ///如果是续录，需要合并视频、话术
    if ([self.recordManager shouldMerge]) {
        Ycore_WeakSelf(self)
        [YcoreMessageAlert alert].title(@"提示").message(@"检测到当前业务单存在两个视频,且两个视频符合合并条件,将自动合并,请确认").confirmAction(nil, ^{
            [weakself.hud loadingWithMessage:@"合并中..."];
            [weakself.recordManager mergeDataWithCompletion:^(YCOBaseError * _Nullable error) {
                if (error) {
                    [weakself.hud dismiss];
                    [YcoreMessageAlert alert].title(@"合并视频失败").message(error.localizedDescription).confirmAction(@"确定", ^{
                        
                    }).showAction();
                }
                else {
                    [weakself.hud successWithMessage:@"合并成功"];
                    [weakself reload];
                    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreRecordDeleteVideoNotification object:weakself.transactionId];
                }
            }];
        }).showAction();
    }
}

- (void)recordDidFinish {
    if (self.recordManager.isContinue) [self mergeVideo];
}

- (void)addNotification {
    ///录制完成通知
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(mergeVideo) name:YcoreRecordDidFinishNotification object:nil];
}

- (void)removeNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

#pragma mark - UICollectionViewDataSource
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collectionView
{
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section
{
    return  Ycore_ValidArray(self.videoFiles) ? self.videoFiles.count : 1;
}

-(UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath
{
    Ycore_WeakSelf(self)
    if (Ycore_ValidArrayCountGreaterNum(self.videoFiles, indexPath.item)) {
        YcoreVideoCollectionViewCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreVideoCollectionViewCell" forIndexPath:indexPath];
        cell.file = self.videoFiles[indexPath.item];
        cell.shouldContinue = self.recordManager.shouldContinue;
        cell.playerBlock = ^{
            [weakself playerVideo:indexPath.item];
        };
        cell.deleteBlock = ^{
            [weakself willDeletVideo:indexPath.item];
        };
        cell.continueRecordBlock = ^{
            weakself.recordManager.isContinue = YES;
            [weakself startRecord];
        };
        return cell;
    }
    else {
        YcoreStartRecordCollectionViewCell * cell = [collectionView dequeueReusableCellWithReuseIdentifier:@"YcoreStartRecordCollectionViewCell" forIndexPath:indexPath];
        cell.startRecordBlock = ^{
            [weakself startRecordBtnClicked];
        };
        return cell;
    }
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    YcoreMediaManagerSectionHeaderView *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:@"YcoreMediaManagerSectionHeaderView" forIndexPath:indexPath];
    return header;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat height = Ycore_ValidArray(self.videoFiles) ? [YcoreVideoCollectionViewCell cellHeight] : [YcoreStartRecordCollectionViewCell cellHeight];
    return CGSizeMake(Ycore_ScreenWidth, height);
}

#pragma mark — 响应事件
- (void)startRecordBtnClicked {
    
    self.recordManager.isContinue = NO;
    [self getTips];
}

///开始录制
- (void)startRecord {
    YcoreReadyRecordViewController *vc = [[YcoreReadyRecordViewController alloc] init];
    vc.transactionId = self.transactionId;
    vc.tip = self.recordManager.waitRecordTip;
    vc.startDuration = self.recordManager.startDuration;
    [self.navigationController pushViewController:vc animated:YES];
}

///回看视频
- (void)playerVideo:(NSInteger)index {
    YcLogInfo(@"%@ %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd));
    
    if (Ycore_ValidArrayCountGreaterNum(self.videoFiles, index)) {
        YcoreFileBean *file = self.videoFiles[index];
        NSString *videoPath = [file getFullFilePath];
        if ([[NSFileManager defaultManager] fileExistsAtPath:videoPath]) {
            YcoreVideoPlayerViewController *vc = [[YcoreVideoPlayerViewController alloc] init];
            vc.filePath = videoPath;
            vc.videoTitle = [NSString stringWithFormat:@"%@--(请拖动进度条，确认视频能播放且末尾为您正常录制结束点)",file.title];
            vc.modalPresentationStyle = UIModalPresentationFullScreen;
            [self presentViewController:vc animated:YES completion:nil];
        }
        else {
            YcLogInfo(@"视频文件不存在, file == %@", [file yy_modelToJSONString]);
            [self.hud warningWithMessaege:@"视频文件不存在"];
        }
    }
    else {
        YcLogInfo(@"视频文件不存在, videoFiles == %ld, index == %ld", self.videoFiles.count, index);
        [self.hud warningWithMessaege:@"视频文件不存在"];
    }
    
}

- (void)willDeletVideo:(NSInteger)index {
    Ycore_WeakSelf(self)
    [YcoreMessageAlert alert].title(@"提示").message(@"确定删除视频吗？").confirmAction(@"删除", ^{
        [weakself deleteVideo:index];
    }).cancelAction(@"取消", ^{
        
    }).showAction();
}

///删除视频
- (void)deleteVideo:(NSInteger)index {
    if (Ycore_ValidArrayCountGreaterNum(self.videoFiles, index)) {
        YcoreFileBean *file = self.videoFiles[index];
        [file clearFileResource];
        [YcoreFileDAO deleteFile:file];
        [YcoreTipDAO deleteAllTipWithFilesId:file.fileId];
        YcoreTransactionBean *transaction = [YcoreTransactionDAO getTransactionById:self.transactionId];
        transaction.uploadState = YcoreUploadStateNotUpload;
        transaction.isNormalFinishedRecord = NO;
        [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
        
        YcLogInfo(@"%@ %@, file == %@", NSStringFromClass([self class]), NSStringFromSelector(_cmd), [file yy_modelToJSONString]);
        
        [self reload];
        [[NSNotificationCenter defaultCenter] postNotificationName:YcoreRecordDeleteVideoNotification object:self.transactionId];
    }
}

- (void)outputVideo {
    YcoreFileBean *file = self.videoFiles.firstObject;
    NSString *path = [file getFullFilePath];
    UIActivityViewController *share = [[UIActivityViewController alloc] initWithActivityItems:@[[NSURL fileURLWithPath:path]] applicationActivities:nil];
    
    if (UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) {
        share.popoverPresentationController.sourceView = self.view;
        share.popoverPresentationController.sourceRect = CGRectMake([UIScreen mainScreen].bounds.size.width - 50, 0, 50, self.view.frame.size.height);
        share.popoverPresentationController.permittedArrowDirections = UIPopoverArrowDirectionAny;
    }
    
    [self presentViewController:share animated:YES completion:nil];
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
        layout.headerReferenceSize = CGSizeMake(Ycore_ScreenWidth, 50);
        _collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
        _collectionView.backgroundColor = [UIColor clearColor];
        _collectionView.delegate = self;
        _collectionView.dataSource = self;
        
        NSArray *cellClassNames = @[@"YcoreVideoCollectionViewCell", @"YcoreStartRecordCollectionViewCell"];
        [cellClassNames enumerateObjectsUsingBlock:^(NSString *  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            [_collectionView registerClass:NSClassFromString(obj) forCellWithReuseIdentifier:obj];
        }];
        [_collectionView registerClass:[YcoreMediaManagerSectionHeaderView class] forSupplementaryViewOfKind:UICollectionElementKindSectionHeader withReuseIdentifier:@"YcoreMediaManagerSectionHeaderView"];
        
        [self.view addSubview:_collectionView];
    }
    return _collectionView;
}

- (YcoreRecordDataManager *)recordManager {
    if (!_recordManager) {
        _recordManager = [[YcoreRecordDataManager alloc] init];
        _recordManager.transactionId = self.transactionId;
    }
    return _recordManager;
}

@end
