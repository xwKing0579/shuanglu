//
//  YcoreTransactionUploadManager.m
//  YcoreVideoCapture
//
//  Created by 苟欣 on 2018/1/4.
//  Copyright © 2018年 苟欣. All rights reserved.
//

#import "YcoreTransactionUploadManager.h"
#import "YcoreTransactionUploadService.h"
#import "YcoreTransactionDAO.h"
#import "YcoreFileDAO.h"
#import "YcoreNotificationConfig.h"
#import "YcoreUserManager.h"
#import "YcoreReachability.h"
#import "YcoreMonitorFlow.h"
#import "YcoreProgressHUD.h"

@interface YcoreTransactionUploadManager() <YcoreTransactionUploadServiceDelegate>

/** 所有的上传任务 */
@property(nonatomic,strong)NSMutableArray <YcoreTransactionUploadTask *> *allTaskArray;
/** 当前的对某个业务单的上传service */
@property(nonatomic,strong)YcoreTransactionUploadService *currentUploadService;
@property(nonatomic,strong)YcoreReachability *reachability;
@property (nonatomic,strong)YcoreMonitorFlow *networkMonitor;//网速检测

@end


@implementation YcoreTransactionUploadManager


+(instancetype)shareInstance  {
    static  YcoreTransactionUploadManager * share = nil;
    static dispatch_once_t  onceToken;
    dispatch_once(&onceToken, ^{
        if (!share) {
            share = [[YcoreTransactionUploadManager alloc] init];
            share.allTaskArray = [[NSMutableArray alloc] init];
            share.reachability = [YcoreReachability reachabilityWithHostName:kReachilityHostName];
            __weak typeof(share) weakShare = share;
            share.reachability.reachabilityBlock = ^(YcoreReachability *reachability, SCNetworkConnectionFlags flags) {
                BOOL onlyUploadInWifi = [YcoreUserManager sharedInstance].onlyUploadInWifi;
                ///网络不可用
                if ((onlyUploadInWifi && ![reachability isReachableViaWiFi]) || ![reachability isReachable]) {
                    [weakShare checkNetRechable];
                }
                
            };
            [share.reachability startNotifier];
            [share addNotificationn];
        }
    });
    return share;
}

/** 加载上传任务 */
- (void)reloadTask {
    ///清除旧的数据
    [self.allTaskArray removeAllObjects];
    
    NSString *userName = [YcoreUserManager sharedInstance].agentCode;
    
    /** 找出上次退出app时状态为提交中的保单，并把状态改为提交失败 */
    NSArray<YcoreTransactionBean *> *allCommitingTransaction =  [YcoreTransactionDAO getCommitingTransactionsByUserName:userName];
    if (Ycore_ValidArray(allCommitingTransaction)) {
        __block NSMutableArray *arr = [NSMutableArray array];
        [allCommitingTransaction enumerateObjectsUsingBlock:^(YcoreTransactionBean * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            obj.uploadState = YcoreUploadStateFailedCommit;
            [arr addObject:obj];
        }];
        
        [YcoreTransactionDAO insertOrReplaceTransactions:arr];
    }
    
    /** 找到所有上传中的任务进行初始化 */
    NSArray<YcoreTransactionBean *> *allUploadingTransaction =  [YcoreTransactionDAO getUploadingTransactionsByUserName:userName];
    for (YcoreTransactionBean *transaction in allUploadingTransaction) {
        transaction.uploadState = YcoreUploadStateFailedUpload;
    }
    [YcoreTransactionDAO insertOrReplaceTransactions:allUploadingTransaction];
}

/** 检查当前是否有任务在执行*/
-(BOOL)checkHasTaskInUploading {
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if(task.taskState == YcoreTransactionTaskStateUploading){
            return YES;
        }
    }
    return NO;
}
/** 检查某个业务单是否在上传中 */
-(BOOL)checkIsUploadingWithId:(NSString *)transactionId {
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if([task.transaction.transactionId isEqualToString:transactionId]){
            return task.taskState == YcoreTransactionTaskStateUploading;
        }
    }
    return NO;
}
/** 取消某个业务单的上传 */
-(void)cancelTransactionUploadWithId:(NSString *)transactionId {
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if([task.transaction.transactionId isEqualToString:transactionId]){
            if(task.taskState == YcoreTransactionTaskStateUploading){
                [_currentUploadService cancelUpload];
                _currentUploadService = nil;
                task.taskState = YcoreTransactionTaskStateWaiting;
            }
        }
    }
}
/** 移除所有任务(实际是停止所有任务) */
-(void)cancelAllTask {
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if(task.taskState == YcoreTransactionTaskStateUploading){
            [_currentUploadService cancelUpload];
            _currentUploadService = nil;
            task.taskState = YcoreTransactionTaskStateWaiting;
        }
    }
}

/** 回退某个业务单 */
-(void)rollBackTaskWithTransactionId:(NSString *)transactionId {
    YcoreTransactionUploadTask *willRollBackTask = nil;
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if([task.transaction.transactionId isEqualToString:transactionId]){
            if(task.taskState == YcoreTransactionTaskStateUploading){
                [_currentUploadService cancelUpload];
                _currentUploadService = nil;
                task.taskState = YcoreTransactionTaskStateWaiting;
            }
            willRollBackTask = task;
            break;
        }
    }
    
    if(willRollBackTask != nil){
        //清空业务单状态
        /** 更新业务单状态 */
        YcoreTransactionBean *transaction = willRollBackTask.transaction;
        transaction.updateTime = [NSDate date];
        transaction.uploadState = YcoreUploadStateNotUpload;
        [YcoreTransactionDAO insertOrReplaceTransaction:transaction];
        /** 将关联的文件的状态也清空 */
        NSArray *allFiles = [YcoreFileDAO getAllFileWithTransactionId:transaction.transactionId];
        for (YcoreFileBean *file in allFiles) {
            file.uploadedSize = 0;
            file.fileUploadState = YcoreFileUploadStateNotUpload;
            [YcoreFileDAO updateFileWith:file];
            [[NSUserDefaults standardUserDefaults] removeObjectForKey:file.fileId];
        }
        
        /** 将上传任务宠任务列表中移除 */
        [_allTaskArray removeObject:willRollBackTask];
    }
}

/** 添加一个上传任务 */
-(void)addUploadTask:(YcoreTransactionUploadTask *)task {
    /** 如果任务已经存在，那么直接返回 */
    for (YcoreTransactionUploadTask *currentTask in _allTaskArray) {
        if([currentTask.transaction.transactionId isEqualToString:task.transaction.transactionId]){
            if([self checkHasTaskInUploading] == NO){//没有任务再上传，那么开始这个任务
                [self uploadTask:currentTask];
            }
            return;
        }
    }
    /** 没这个任务,添加到末尾 */
    [_allTaskArray addObject:task];
    /** 检查下，如果没任务，那么开始第一个任务 */
    if([self checkHasTaskInUploading] == NO){
        [self uploadTask:_allTaskArray[0]];
    }
}

-(void)uploadTask:(YcoreTransactionUploadTask *)task {
    if([self checkNetRechable] == NO){
        return;
    }
    task.taskState = YcoreTransactionTaskStateUploading;
    
    task.transaction.uploadState = YcoreUploadStateInUploading;
    task.transaction.updateTime = [NSDate date];
    [YcoreTransactionDAO insertOrReplaceTransaction:task.transaction];
    
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreNewTransactionWillUploadNotification object:nil];
    
    __weak typeof(self) weakSelf = self;
    if(_networkMonitor == nil){
        self.networkMonitor = [YcoreMonitorFlow new];
        self.networkMonitor.velocityBlock = ^(NSString *velocity) {
            YcoreTransactionUploadTask *task = [weakSelf getCurrentUploadingTask];
            if(task == nil){ return ; }
            [[NSNotificationCenter defaultCenter] postNotificationName:YcoreNetworkFlowChangedNotification object:nil userInfo:@{@"velocity":velocity,@"transactionId":task.transaction.transactionId}];
        };
        [self.networkMonitor startMonitor];
    }
    _currentUploadService = [[YcoreTransactionUploadService alloc] initWithTransaction:task.transaction];
    _currentUploadService.cmsBaseUrl = [YcoreUserManager sharedInstance].cmsUrl;
    _currentUploadService.imageBucketName = [YcoreUserManager sharedInstance].photoBucket;
    _currentUploadService.videoBucketName = [YcoreUserManager sharedInstance].videoBucket;
    _currentUploadService.encrypt = [YcoreUserManager sharedInstance].encrypt;
    _currentUploadService.delegate = self;
    [_currentUploadService beginUpload];
    float currentProgress = [_currentUploadService getCurrentTransactionUploadProgress];
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreUploadProgressChangedNotification object:nil userInfo:@{@"progress":@(currentProgress),@"transactionId":task.transaction.transactionId}];
}


#pragma mark - delegate相关
/** 业务单进度变化 */
-(void)transactionUploadProgressChangedWithTransactionId:(NSString *)transactionId andCurrentSize:(int64_t)currentSize andTotalSize:(int64_t)totalSize {
    float progress = currentSize * 1.0 / totalSize;
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreUploadProgressChangedNotification object:nil userInfo:@{@"progress":@(progress),@"transactionId":transactionId}];
}

- (void)transactionUploadMergingWithTransactionId:(NSString *)transactionId {
    YcoreTransactionUploadTask *task = [self getUploadTaskWithTransactionId:transactionId];
    if(task == nil || task.transaction.uploadState == YcoreUploadStateInMerging){ return; }
    task.transaction.uploadState = YcoreUploadStateInMerging;
    task.transaction.updateTime = [NSDate date];
    [YcoreTransactionDAO insertOrReplaceTransaction:task.transaction];
    
    if(_networkMonitor != nil){
        [_networkMonitor stopMonitor];
        _networkMonitor = nil;
    }
    
    //刷新一下未上传列表
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTransactionUploadMergingNotification object:transactionId];
}

/** 业务单上传失败 */
-(void)transactionUploadFailedWithTransactionId:(NSString *)transactionId andMsg:(NSString *)msg {
    
    Ycore_WeakSelf(self)
    dispatch_async(dispatch_get_main_queue(), ^{
        YcoreTransactionUploadTask *task = [weakself getUploadTaskWithTransactionId:transactionId];
        if(task == nil){ return; }
        task.taskState = YcoreTransactionTaskStateWaiting;
        task.transaction.uploadState = YcoreUploadStateFailedUpload;
        task.transaction.updateTime = [NSDate date];
        [YcoreTransactionDAO insertOrReplaceTransaction:task.transaction];
        
        if(weakself.currentUploadService != nil){
            [weakself.currentUploadService cancelUpload];
            weakself.currentUploadService = nil;
        }

        if(weakself.networkMonitor != nil){
            [weakself.networkMonitor stopMonitor];
            weakself.networkMonitor = nil;
        }
        
        [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTransactionUploadFailedNotification object:nil userInfo:@{@"transactionId":transactionId,@"msg":msg}];
        
        // 继续上传下一个待上传的单子
        [weakself goToUploadNextWaitingTask];
    });
    
}

/** 业务单上传成功 */
-(void)transactionUploadSuccessWithTransactionId:(NSString *)transactionId {
    YcoreTransactionUploadTask *task = [self getUploadTaskWithTransactionId:transactionId];
    if(task == nil){ return; }
    task.transaction.updateTime = [NSDate date];
    [YcoreTransactionDAO insertOrReplaceTransaction:task.transaction];
    //刷新一下列表
    [[NSNotificationCenter defaultCenter] postNotificationName:YcoreTransactionUploadSucceedNotification object:transactionId];
    
    [_allTaskArray removeObject:task];
    
    if(_allTaskArray.count > 0){
        [self uploadTask:_allTaskArray[0]];
    }else{
        if(_networkMonitor != nil){
            [_networkMonitor stopMonitor];
            _networkMonitor = nil;
        }
    }
}

#pragma mark - notification
- (void)addNotificationn {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(checkNetRechable) name:YcoreOnlyUploadInWifiNotification object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(loginStateDidChange) name:YcoreLoginStateDidChangeNotification object:nil];
}

- (void)loginStateDidChange {
    BOOL isLogin = [YcoreUserManager sharedInstance].isLogin;
    if (isLogin) {
        [self reloadTask];
    }
}

#pragma mark - 其他

///检查是否能够上传
-(BOOL)checkWetherCanUploadWithTask:(YcoreTransactionUploadTask *)task {
    
    ///检查当前网络是否可用
    BOOL uploadable = [self checkNetRechable];
    
    return uploadable;
}

/** 因网络或程序关闭导致无法继续上传，需将未上传成功的标记为上传失败，否则，该单无法操作 */
-(BOOL)checkNetRechable
{
    NSString *string = @"当前网络不可用";
    BOOL rechable = YES;
    BOOL onlyUploadInWifi = [YcoreUserManager sharedInstance].onlyUploadInWifi;
    
    if([_reachability isReachable] == NO){
        string = @"当前网络未连接";
        rechable = NO;
    }
    else if(onlyUploadInWifi == YES){
        if([_reachability isReachableViaWWAN]){
            string = @"设置了仅WIFI上传,已取消任务";
            rechable = NO;
        }
    }
    
    if (rechable == NO) {
        
        if (self.allTaskArray.count > 1) {
            
            if(_currentUploadService != nil){
                [_currentUploadService cancelUpload];
                _currentUploadService = nil;
            }

            if(_networkMonitor != nil){
                [_networkMonitor stopMonitor];
                _networkMonitor = nil;
            }
            
            NSMutableArray *list = [NSMutableArray array];
            ///更新上传任务和保单的状态
            [self.allTaskArray enumerateObjectsUsingBlock:^(YcoreTransactionUploadTask * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
                obj.taskState = YcoreTransactionTaskStateWaiting;
                obj.transaction.uploadState = YcoreUploadStateFailedUpload;
                obj.transaction.updateTime = [NSDate date];
                [list addObject:obj.transaction];
            }];
            
            ///更新保单数据库
            [YcoreTransactionDAO insertOrReplaceTransactions:list];
            
            ///发送刷新UI的通知
            dispatch_async(dispatch_get_main_queue(), ^{
                [[NSNotificationCenter defaultCenter] postNotificationName:YcoreAllTransactionUploadFailedNotification object:nil userInfo:@{@"msg":string}];
            });
        }
        else {
            YcoreTransactionUploadTask *task = self.allTaskArray.firstObject;
            if (task) {
                [self transactionUploadFailedWithTransactionId:task.transaction.transactionId andMsg:string];
            }
        }
    }
    return rechable;
}


/** 获取当前正在上传的task */
-(YcoreTransactionUploadTask *)getCurrentUploadingTask {
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if(task.taskState == YcoreTransactionTaskStateUploading){
            return task;
        }
    }
    return nil;
}

/** 获取最靠前的待上传的task */
-(YcoreTransactionUploadTask *)getFirstWaitingTask {
    for (NSInteger i = 0; i < _allTaskArray.count; i++) {
        YcoreTransactionUploadTask *task = _allTaskArray[i];
        if (task.taskState == YcoreTransactionTaskStateWaiting && task.transaction.uploadState == YcoreUploadStateWaitingUpload)
            return task;
    };
    return nil;
}

-(YcoreTransactionUploadTask *)getUploadTaskWithTransactionId:(NSString *)transactionId {
    for (YcoreTransactionUploadTask *task in _allTaskArray) {
        if([task.transaction.transactionId isEqualToString:transactionId]){
            return task;
        }
    }
    return nil;
}

/** 继续上传下一个待上传的单子 */
- (void)goToUploadNextWaitingTask {
    
    YcoreTransactionUploadTask *waitTask = [self getFirstWaitingTask];
    if (waitTask) [self uploadTask:waitTask];
    
}

@end
